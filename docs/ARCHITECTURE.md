# Kiến trúc - Sound Db

Cập nhật: 17/11/2026.

## 1. Tổng quan

```
             +-------------------- tsumind.com (IdP OIDC) --------------------+
             |  Google / GitHub / tài khoản TsuMIND   ·  ES256, PKCE bắt buộc  |
             +-------------------------------+-------------------------------+
                                             | Authorization Code + PKCE (máy chủ - máy chủ)
                                             v
  +-----------------------------------------------------------------------------------+
  | sound.tsumind.com (+ hai tên cũ, TMNC-EXCEPTION: sound.tsudev.com, sounddb.tsudev.com) - MỘT Cloudflare Worker             |
  |   tệp tĩnh (Astro): trang giới thiệu, /do/ máy đo WASM, /bang-dieu-khien/           |
  |   /auth/*   : RP OIDC, cấp mã một lần cho app, cookie phiên web                      |
  |   /api/v1/* : phiên web, hồ sơ, thiết bị, xuất/xóa dữ liệu tài khoản (Pro ở app)   |
  |   D1 (SQLite, vùng APAC): users, devices, refresh_tokens, audit_log                  |
  +-----------------------------------------------------------------------------------+
        x app không gọi máy chủ (ADR-0010)           ^ cookie __Host- (trình duyệt)
        |                                              |
  +-----+----------------------------+          +------+-----------------------------+
  | apps/app (Flutter)               |          | apps/web /do/                      |
  | Android iOS Windows macOS Linux  |          | AudioWorklet -> WASM (dsp-core)    |
  | micro -> sounddb_dsp (Dart)      |          +------------------------------------+
  | SQLite cục bộ, kho bí mật OS     |
  +----------------------------------+
        lõi DSP: packages/dsp-core (Rust, tham chiếu) == packages/dsp-dart (Dart), kiểm bằng conformance/vectors.json
```

## 2. Tech stack và lý do

| Thành phần | Chọn | Mức (LANGUAGE_SELECTION.md) | Đã cân nhắc |
| --- | --- | --- | --- |
| Lõi DSP | Rust | ⭐ (kỹ thuật, an toàn bộ nhớ) | C++ (kém an toàn bộ nhớ), làm thẳng bằng Dart/TS (không có bản tham chiếu chung) |
| App 5 nền tảng | Dart + Flutter | ⭐ đa nền tảng; ✅ Flutter Desktop "khi đã dùng Flutter cho di động" | Swift + Kotlin (2-3 mã nguồn), React Native (desktop yếu), Tauri (không có di động) |
| Website | Astro + TypeScript, trang tĩnh | ✅ (tĩnh) - cùng khung với các site con của hệ | Next.js (SSR thừa cho trang tĩnh, phải trả Workers cho mỗi lượt xem) |
| Máy chủ | TypeScript trên Cloudflare Workers + D1, Hono | ⭐ hàm biên | Node/Render (ngủ đông 15 phút, 750 giờ/tháng dùng chung cả tài khoản), Supabase (thêm một nhà cung cấp) |
| Xác thực | RP OIDC của tsumind.com | bắt buộc (AUTH_AND_ACCOUNT.md mục 2) | Kho người dùng riêng - bị cấm cho hạng A/B |

Vì sao app dùng bản Dart mà không gọi Rust qua FFI: [ADR-0002](adr/0002-loi-dsp-rust-tham-chieu-ban-dart-cho-app.md).
Vì sao đăng nhập đi qua máy chủ Sound Db: [ADR-0003](adr/0003-dang-nhap-qua-may-chu-sound-db.md).
Vì sao dữ liệu đo chỉ ở thiết bị (thay ADR-0004/0005/0006): [ADR-0009](adr/0009-du-lieu-chi-o-thiet-bi-pro-chi-q1-q2.md).

### Nền tảng (bộ quy ước ADR-0009, từ 02/12/2026)

Thứ tự: Website (sound.tsumind.com) → Windows (`.exe`/zip + `scoop install`) → Android (APK, Play sau 25/12/2026).
Linux, macOS, iOS: **tạm dừng phát triển** - CI và `release.yml` không dựng các nền tảng này; bản đã phát hành (tới
26.12.0101) giữ nguyên. Mã nền tảng (`apps/app/{linux,macos,ios}`) giữ lại; CI vẫn dựng Linux chỉ để chạy test thư viện
`tsulink` thật, không đóng gói. Lịch bật lại: chờ chủ dự án ấn định (sẽ ghi `Lịch nền tảng (ADR-0009): <nền tảng> từ DD/MM/YYYY`).

## 3. Phân loại dữ liệu (SECURITY_BASELINE.md mục 2)

| Dữ liệu | Mức | Ở đâu | Ghi chú |
| --- | --- | --- | --- |
| Âm thanh thô | - | KHÔNG lưu, không gửi | chỉ trong bộ nhớ của thiết bị |
| Phiên đo (tóm tắt, chuỗi LAeq/giây, phổ 1/3 octave), hồ sơ hiệu chuẩn | D2 | CHỈ SQLite cục bộ (ADR-0009) | không vị trí, không lên máy chủ |
| Danh tính (sub, email, tên, ảnh) | D2 | D1 `users` | lấy từ userinfo của tsumind.com |
| Refresh token, phiên web | D2 bí mật | chỉ SHA-256 trên D1; bản gốc trong kho bí mật OS / cookie HttpOnly | |
| Nhật ký bảo mật | D1 | D1 `audit_log` | IP băm có muối, giữ 365 ngày |

## 4. Hạn mức đang dùng

| Dịch vụ | Gói | Hạn mức | Ước lượng dùng | Cập nhật |
| --- | --- | --- | --- | --- |
| Cloudflare Workers | Free | 100.000 yêu cầu/ngày | tệp tĩnh không tính; API ~ (số người × vài lượt đăng nhập web mỗi ngày) | 17/11/2026 |
| Cloudflare D1 | Free | 5 GB, 5 triệu lượt đọc hàng/ngày | chỉ tài khoản + thiết bị + nhật ký, vài KB/người | 17/11/2026 |
| GitHub Actions | Public | không giới hạn phút | CI + build 5 nền tảng | 17/11/2026 |

Trả lời 6 câu (FREE_TIER_STACK.md mục 4) cho Workers + D1: (1) cần nơi giữ phiên đăng nhập/thiết bị cho RP OIDC; (2) như bảng;
(3) D1 chọn vùng `apac`; (4) dữ liệu là SQLite chuẩn, `wrangler d1 export` ra SQL, chuyển sang Turso/Postgres
trong một ngày; (5) D2; (6) tài khoản Cloudflare của chủ dự án, `SESSION_SECRET` xoay bằng `wrangler secret put`
(xoay = mọi access token cũ hết hiệu lực, refresh token vẫn sống).

## 5. Luồng chính

- **Đo**: micro (PCM16, 48 kHz, tắt AGC/khử vọng/khử ồn; Android `UNPROCESSED`) → `Engine` (Dart) → giao diện ~20
  khung/giây. Không có gì rời thiết bị.
- **Lưu**: "Lưu phiên đo" ⇒ bản ghi trong SQLite của thiết bị. Không đẩy lên máy chủ (ADR-0009); chuyển máy qua
  tệp `.tsubak` / TsuLink (`LOCAL_SYNC.md`, PLAN S4/S6).
- **Đồng bộ thiết bị** (Cài đặt › Đồng bộ thiết bị, ADR-0011): màn chung `TsuLinkSyncScreen` (`tsumind_ui`) → `HistoryLinkController`
  (`apps/app/lib/link/`) → `LinkNodeController` (`tsumind_ui_link`) → `LinkNode` của `tsulink` (kho mã hoá trong thư mục hỗ trợ của
  app). Bảng `sessions` ⇄ bảng `session` của tsulink: đẩy phiên `dirty`, kéo nhật ký sau số thứ tự đã kéo, "ghi sau thắng" theo
  `updated_at`. Chỉ mạng nội bộ, cổng chỉ mở khi màn hiện (E4).
- **Đăng nhập app**: ADR-0003.

## 5b. Vị trí cài đặt và dữ liệu (INSTALL_LOCATIONS.md, Phase P2, 11/12/2026)

| Loại | Windows | Android |
| --- | --- | --- |
| Chương trình | `%LOCALAPPDATA%\Programs\TsuMIND\SoundDb` (bộ cài Inno `packaging/windows/sound-db.iss`, `PrivilegesRequired=lowest`, không UAC); bản `.zip` di động giữ cho Scoop | hộp cát hệ điều hành |
| Dữ liệu người dùng | `%APPDATA%\TsuMIND\Sound Db` (`CompanyName` `TsuMIND` + `ProductName` `Sound Db` trong `Runner.rc`; CSDL `sound_db.sqlite`, kho khoá `flutter_secure_storage.dat`) | hộp cát (`getApplicationSupportDirectory`) |
| Bộ đệm/nhật ký | không có | `getCacheDir()` |
| Lối tắt | Start Menu `TsuMIND\Sound Db` | launcher |

`ProductName` giữ `Sound Db` (có dấu cách, như qulythuchi) vì thư mục dữ liệu cũ `%APPDATA%\TsuDEV\Sound Db` dựa vào tên này. Bản trước P2 lưu ở <!-- TMNC-EXCEPTION -->
`%APPDATA%\TsuDEV\Sound Db`: lần chạy đầu `migrateLegacyAppDir()` (`apps/app/lib/data/legacy_dir_native.dart`, gọi đầu `main()`) CHÉP (không chuyển) <!-- TMNC-EXCEPTION -->
sang thư mục mới, ghi dấu `.tsumind-migrated` cuối cùng; thư mục cũ giữ làm dự phòng tới TM11. Lỗi chép ⇒ màn lỗi, không tạo CSDL trống.
Công cụ đóng gói Inno nằm trong phạm vi đọc của cổng `check-install-update.sh` (đạt).

## 6. Mô hình mối đe dọa

| Mối đe dọa | Biện pháp |
| --- | --- |
| Đánh cắp mã đăng nhập ở đích quay về (app khác giành scheme) | PKCE: mã vô dụng nếu không có `code_verifier` chỉ app gốc giữ |
| CSRF đăng nhập / cố định phiên (gửi đường callback cho nạn nhân) | `state` gắn với trình duyệt qua cookie `__Host-sdb_login`, xóa khi đọc |
| Open redirect | Đích app khớp tuyệt đối danh sách; `return_to` web chỉ đường tương đối cùng gốc |
| Token bị trộm khỏi máy | Refresh trong kho bí mật OS; xoay vòng + phát hiện dùng lại ⇒ thu hồi thiết bị; người dùng thu hồi từ web |
| CSRF trên web | SameSite=Lax + kiểm `Origin` + header `X-Sdb-Csrf` cho mọi lệnh ghi |
| XSS trên web | CSP không inline, dữ liệu máy chủ chỉ gán qua `textContent` |
| Đọc dữ liệu người khác (IDOR) | Mọi truy vấn lọc `user_id` từ token; test "cô lập người dùng" |
| Lạm dụng/DoS API | Giới hạn tần suất D1; máy chủ không có API nhận dữ liệu đo |
| Chuỗi cung ứng | Phiên bản ghim, Dependabot, CodeQL, gitleaks (binary ghim sha256), chứng thực nguồn gốc bản build |
