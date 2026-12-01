# Phiếu MH1 - Mã hoá dữ liệu bí mật lúc lưu trữ (sound-db)

- **Từ**: phiên điều phối tsumind-standards, 01/12/2026 (chủ dự án ủy quyền phát phiếu)
- **Phiếu gốc**: `~/projects/tsudev-standards/tsudev-standards/logs/handover/20261201-MH1_ma-hoa-du-lieu-bi-mat-luc-luu-tru-toan-he.md` (nhóm A-D, quy trình 6 bước, điều cấm). Mẫu đã làm: tsufiles PR #165 / XK1.
- **Nhóm áp dụng**: A, B
- **Trạng thái**: ĐÓNG (01/12/2026) - còn việc 👤 ở mục 4

## 1. Tài sản phát hiện (khảo sát CHỈ siêu dữ liệu 01/12/2026)

- A: `~/.config/tsudev/android/upload.jks` + `sound-db-upload.env` cùng thư mục.
- B: `apps/app/android/key.properties`, `services/sync-api/.dev.vars`, `~/.config/tsudev/sounddb/rp-private.jwk`.

## 2. Việc cần làm

1. Kiểm kê lại bằng `python3 ~/.claude/hooks/noleak-inspect.py <tệp>` (bản đã sửa #135) - KHÔNG đọc nội dung tệp bí mật.
2. Khoá ký phát hành (nhóm A): mã hoá lại bằng `age` với CÙNG khoá - **KHÔNG BAO GIỜ xoay khoá ký/updater**. Ký thử một tệp mẫu
   và kiểm chữ ký bằng khoá công khai TRƯỚC khi `shred -u` bản rõ. Mật khẩu không nằm cùng thư mục với khoá.
3. Tệp `.env`/token (nhóm B): đúng `KEY=VALUE`, quyền 600, thư mục 700, chỉ trên ổ Linux.
4. Sao lưu (nhóm C): chỉ `.age`; bản rõ đã có `.age` tương ứng (kiểm giải mã được) thì `shred -u`.
5. Dữ liệu người dùng (nhóm D): quyền 600, không bản rõ ngoài máy.
6. Cần `age`/`minisign`: máy chưa cài - chủ dự án chạy `sudo apt install age minisign` (đã ghi STATE điều phối).

## 3. Tiêu chí xong

- Không còn khoá/bí mật bản rõ ngoài chuẩn 12.2; mọi tệp RAW_TOKEN đã KEY=VALUE; ký thử đạt; ghi kết quả + ngày giờ vào mục 4.
- Phát hiện nguy cơ lộ mới: phiếu XK theo `.standards/docs/templates/XOAY_KHOA.md`, báo chủ dự án.

## 4. Kết quả (agent repo điền)

- 01/12/2026 (phiên sound-db, chủ dự án uỷ quyền cài age + làm MH1):
  - Cài `age` 1.2.1 + `minisign` 0.12 vào `~/.local/bin` không cần sudo: `apt-get download` (SHA-256 gói khớp chỉ mục apt
    đã ký: age `b6994be6…8fb9`, minisign `0184187b…29a4`) rồi `dpkg-deb -x`.
  - Kiểm kê (noleak-inspect): `upload.jks` PKCS12 có mật khẩu 43 ký tự (đã mã hoá, không cần đổi); `sound-db-upload.env`,
    `key.properties`, `.dev.vars` KEY=VALUE 600; `rp-private.jwk` json 600; thư mục 700; tất cả trên ổ Linux. Không RAW_TOKEN.
  - Nhóm A: ký thử `jarsigner` bằng keystore TRƯỚC khi chuyển ⇒ chứng chỉ SHA-256 `FE:18:…:62:CE` khớp phiếu 05. Chuyển
    mật khẩu sang `~/.config/tsumind/sound-db-upload.env` (khác thư mục khoá), ký thử LẠI đạt, cùng chứng chỉ. Không xoay
    khoá, không đổi mật khẩu (Environment `release` giữ nguyên).
  - Nhóm C: `/mnt/e/tsudev-sao-luu` chỉ có AKB của sound-db, không có bản sao bí mật; `/mnt/c/Users` (sâu 6) không thấy
    `upload.jks`/`sound-db-upload*`/`rp-private.jwk`. Phiếu 05 mục 50 từng hướng dẫn sao lưu cả thư mục `android/` (khoá +
    mật khẩu) ⇒ 👤 nếu đã chép lên đám mây/ổ ngoài: xoá bản đó, sao lưu lại theo `docs/DEPLOYMENT.md` 4.1 (hai nơi).
  - Nhóm D: dữ liệu đo chỉ trên thiết bị (ADR-0009), không có bản xuất trên máy chủ.
  - Tệp `~/.config/tsudev/cloudflare.env` (token Cloudflare cũ, báo lỗi xác thực 10000) dùng chung nhiều repo - không xoá
    hộ; 👤 thu hồi token cũ trên dashboard nếu còn.
