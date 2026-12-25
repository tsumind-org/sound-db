# PLAN.md - sound-db

> Nguồn sự thật cho các Phase. Một ngữ cảnh làm MỘT Phase; xong Phase ⇒ đánh `[x]`, cập nhật `logs/STATE.md`, commit,
> dừng. Quy trình: `~/.claude/CLAUDE.md` mục "Chu trình Phase", `.standards/docs/AGENT_PROTOCOL.md`.

## Đợt PRO3 + SYN1 - Dữ liệu chỉ ở thiết bị, TsuMIND Pro tự nguyện (Q1 + Q2)

Quyết định: [ADR-0009](adr/0009-du-lieu-chi-o-thiet-bi-pro-chi-q1-q2.md). Phiếu: `logs/handover/20261125-PRO3_*`,
`logs/handover/20261125-SYN1_*`. Chuẩn: tsumind-standards `PRODUCT_POLICY.md` 3.7, 3.8, 7; `LOCAL_SYNC.md`.

## Phase S0 - Lập kế hoạch + ADR

- [x] Rà mã: đồng bộ ở `apps/app/lib/sync/sync_service.dart`, máy chủ `src/sync`, `src/me`, `src/pro/purge.ts`, web
  `BangDieuKhien` (Lịch sử đám mây, xuất, xoá phiên).
- [x] ADR-0009; ADR-0004/0005/0006 ghi "thay bằng ADR-0009".
- [x] PLAN này + hàng đợi STATE + dòng kết quả ở phiếu PRO3/SYN1.

Nghiệm thu: PR tài liệu merge, CI xanh.

## Phase S1 - App: gỡ đồng bộ đám mây + màn mua Pro mới

- [x] Gỡ `SyncService` (`lib/sync/sync_service.dart`), cài đặt `autoSync`, mục/nút "Đồng bộ ngay" và chuỗi `sync*` ở
  `app_{vi,en}.arb`; gỡ đánh dấu `dirty`/con trỏ `sync.cursor` khỏi luồng ghi (giữ cột CSDL nếu bỏ cần migration cục
  bộ - xét lúc làm, không mất dữ liệu đo).
- [x] `AuthService` giữ: đăng nhập chỉ để định danh + huy hiệu (7.7). Kiểm không lệnh nào gửi bản ghi đo/hiệu chuẩn.
- [x] Màn Pro: dùng `ProPurchaseSheet` (`tsumind_ui` 0.12.0) với `benefits: {ProBenefit.badge}`; giá `490.000 ₫`;
  liên kết `TsuMindEndpoints.paymentPolicy`/`terms`; mua ⇒ `proBuyUrl`; bản Play ⇒ không dẫn ra web. Giữ trạng thái
  Pro/hạn + nút Ủng hộ. Bỏ `proTerms` tự viết (điều khoản cũ nói đồng bộ đám mây).
- [x] Lối vào Pro chỉ ở Cài đặt › Tài khoản, Giới thiệu, hộp thoại 7.6 (rà `_openPro`, không chỗ nào khác).
- [x] Chữ trong app: bỏ mọi "đồng bộ/sao lưu đám mây"; tên gói "TsuMIND Pro" trên màn Pro (khớp màn mua dùng chung).
- [x] Test: màn mua (câu định vị, ô xác nhận không chọn sẵn, nút vô hiệu tới khi đánh dấu), không còn `SyncService`,
  3.8 (5 lần mở, chưa đăng nhập/chưa Pro ⇒ 0 lời mời). `flutter analyze --fatal-infos`, `flutter test`.

Kết quả 01/12: `dirty`/cột CSDL giữ nguyên (không migration cục bộ), `applyRemote` giữ cho nhập `.tsubak`/Tsu Link;
màn Pro không lồng cuộn (trạng thái ≤ 40 % + `ProPurchaseSheet`). analyze sạch, test 81/81.

Nghiệm thu: analyze sạch, test xanh, grep `lib/` không còn `sync/push|sync/pull|SyncService`.

## Phase S2 - Máy chủ: bỏ API bản ghi, migration xoá bảng

- [x] Bỏ `src/sync/*`, `/api/v1/sessions*`, `/api/v1/me/export` bản ghi, `src/pro/purge.ts`, đếm phiên trong `/api/v1/me`.
- [x] Giữ: `/api/v1/auth/*`, `/api/v1/me` (người dùng + huy hiệu), thiết bị (90 ngày), nhật ký an ninh, `DELETE /api/v1/me`.
- [x] Migration mới `0004_*`: DROP bảng bản ghi + chỉ mục tìm kiếm (0001-0003 giữ nguyên).
- [x] Test vitest-pool-workers: route đã bỏ trả 404; xoá tài khoản xoá sạch; không route nào nhận dữ liệu đo.
- [x] 👤 Xác nhận rồi mới áp migration lên D1 production (dữ liệu thử nghiệm của chủ dự án) - chủ dự án uỷ quyền, áp 01/12/2026 (Deploy 46636041289).

Nghiệm thu: `npm test` xanh, `wrangler d1 migrations list` production sạch sau khi 👤 duyệt.

## Phase S3 - Web + tài liệu công khai

- [x] Bảng điều khiển ⇒ trang Tài khoản: huy hiệu Q1, thiết bị, hoạt động, đăng xuất, xoá tài khoản, liên kết
  `tsudev.com/pro?app=sounddb` (lối vào thụ động). Bỏ Lịch sử đám mây/xuất/xoá phiên. vi + `/en/`.
- [x] Trang bảo mật/quyền riêng tư: bảng dữ liệu 7.7, quyền chủ thể (Luật 91/2025/QH15), dữ liệu đo không rời thiết bị.
- [x] Rà toàn web + README + `docs/`: không "đồng bộ đám mây", không "phi lợi nhuận/non-profit", không logo BCT, không
  tự nhận tiền; README câu "Miễn phí, mã nguồn mở; TsuMIND Pro là tuỳ chọn để ủng hộ tác giả" (nhãn OPEN theo
  `visibility` thật của repo, 3.7.7).
- [x] AGENTS.md B.4: bỏ dòng "bản ghi đồng bộ chưa mã hoá đầu cuối"; ARCHITECTURE/THREAT_MODEL cập nhật.

Nghiệm thu: `npm test && npm run build`, `astro check` sạch, grep công khai sạch.

## Phase S4 - Xuất/nhập `.tsubak`

- [x] Đọc `LOCAL_SYNC.md` mục 9 + vector của `tsulink`; xuất/nhập Lịch sử + hiệu chuẩn ra `.tsubak` (mã hoá tuỳ chọn),
  miễn phí; test bằng vector chuẩn.

Tiến độ 01/12 (nhánh `feat/s4-tsubak`): tsulink 0.7.0 (phiếu TB1) có `tsubakWrite/Read/Inspect` qua Dart. App:
`lib/data/backup.dart` (`records.json` + `sessions.csv` + `calibrations.csv`, kiểm cả tệp trước khi áp, gộp "ghi sau
thắng" trong MỘT giao dịch - `applyRemoteAll`; bỏ điều kiện `dirty` vì không còn máy chủ), `tsubak_archive.dart` (bọc
tsulink, nạp thư viện khi dùng lần đầu), Cài đặt › Sao lưu và chuyển máy (mã hoá mặc định BẬT, ≥ 10 ký tự). Bia mộ đi
theo tệp không kèm nội dung đã xoá. Offset hiệu chuẩn đang dùng KHÔNG đổi khi nhập (mỗi micro một offset).
Ngân sách APK: `.so` tsulink arm64 = 4,4 MB; minSdk 24 ⇒ AGP lưu `.so` không nén ⇒ APK arm64 24,1 → ~28,7 MB vượt cổng
25 MB ⇒ bật `jniLibs.useLegacyPackaging = true` (nén; đánh đổi: giải nén lúc cài). Đo bằng đóng gói lại APK
26.12.0101 + `.so` tsulink arm64, nén thư viện: 13,0 MB (dựng gradle tại máy bị OOM - WSL 7,8 GB; cổng thật ở release.yml). Test: `backup_test.dart` (bản giả),
`backup_dialog_test.dart`, `tsubak_native_test.dart` (thư viện thật + vector `tsubak-vectors-v1.json`, CI chạy sau
`flutter build linux`). **Từng chặn (phiếu tsulink TB2, ĐÃ SỬA ở `f245a3b`)**: cargokit không đóng gói `libtsulink_dart` vào app (tên gói Rust
`tsulink-dart` có gạch ngang ⇒ tìm `libtsulink-dart.*`) - CI #88 đỏ Linux + iOS; sửa (đổi `package.name` thành
`tsulink_dart`) đã kiểm chứng tại máy, chờ repo tsulink sửa + gắn thẻ. XONG 04/12: ghim tsulink `v0.11.0` (SHA `3bfd5c5`, phiếu TL8), CI PR #88 xanh (110 + 4 test thư viện thật); gộp squash ⇒ commit `441d09d` (chuỗi giả GitGuardian) không vào lịch sử main.

## Phase S5 - Q2 giao diện Pro

- [x] `TsuProThemePicker` ở Cài đặt › Giao diện, áp `tsuApplyProTheme` khi JWS có Pro; hết Pro giữ lựa chọn, tắt áp.
- [x] Thêm `ProBenefit.proTheme` vào màn mua (chỉ sau khi chạy thật). Test tương phản WCAG theo token.

## Phase S6 - Tsu Link

- [x] Khi `tsulink` có ràng buộc Flutter + màn chung trong `tsumind_ui`: đồng bộ Lịch sử giữa hai thiết bị qua mạng nội bộ.
  - XONG 05/12/2026 (nhánh `feat/s6-tsu-link`, ADR-0011): `tsumind_ui`/`tsumind_ui_link` v0.17.0 (ghim commit `024666b`, tsulink v0.12.0
    khớp app - không cần `dependency_overrides`, phiếu HD-0028). Cài đặt › Đồng bộ thiết bị → `TsuLinkSyncScreen` +
    `HistoryLinkController` (`apps/app/lib/link/`); kho `openEncrypted`, danh tính + khoá kho trong kho bí mật; chỉ phiên đo (không
    hiệu chuẩn); "ghi sau thắng" theo `updated_at` + vòng sửa (kho tsulink chọn theo HLC); `MulticastLock` Android khi màn mở; xoá dữ
    liệu cục bộ xoá kho + danh tính. Quét QR ghép đôi dùng chung `QrScanPage` (Android).
  - Nghiệm thu: `flutter analyze` sạch, `flutter test` 113 đạt (`history_link_test.dart` 9 ca), `history_link_native_test.dart` với
    tsulink thật (ghép QR, hai chiều, xung đột, xoá lan, không nhân đôi) - thêm vào CI. Hai máy thật (Android + Windows): Phase S7.

## Phase S7 - Phát hành + đóng phiếu

- [x] Bản phát hành 26.12.0101 (01/12/2026; ghi chú: bỏ đồng bộ đám mây, Pro tự nguyện + chủ đề màu); cập nhật hàng
  sound-db ở phiếu gốc PRO3/SYN1.
- [x] Máy thật: 0 byte dữ liệu đo ra internet - ĐẠT 08/12/2026 (bộ đếm byte theo UID thay proxy vì Dart không theo proxy hệ thống):
  đo/lưu/Lịch sử/Cài đặt chênh 0 byte; màn Đồng bộ thiết bị chỉ multicast LAN `224.0.0.168:53420` (E4), dừng khi rời màn. Báo cáo
  `logs/qa/20261208/s7-do-mang-may-that.md`. Đóng bản sao phiếu PRO3/SYN1.
- [ ] Hai máy thật Tsu Link (Android + Windows cùng Wi-Fi; từ S6): ghép QR, đồng bộ hai chiều, xung đột. Cần bản Windows có S6 - dựng
  ở lần phát hành kế (CI `release.yml`) hoặc máy Windows có Flutter; tường lửa Windows hỏi lần đầu.

## Phase S8 - Quyền lợi Pro trên thiết bị (`.tsulic`, phiếu HD-0013, ADR-0008)

- [x] Nâng `tsumind_ui` lên `v0.14.0` (gồm HD-0010/HD-0011 v0.13.0); test.
- [x] Thay `EntitlementsRepository`/`EntitlementState` bằng `TsuLicenseStore` + `TsuProStatus` (`lib/pro/pro_service.dart`);
  `TsuLicenseVerifier(product: 'sounddb', publicKeys: tsuLicensePublicKeys)` - khoá công khai THẬT chưa có ⇒ bảng rỗng + việc 👤 STATE.
  `revokedIds`: app chưa đọc bản kê phiên bản ⇒ rỗng (lệch chuẩn ghi AGENTS.md B.4, làm khi có bước kiểm bản kê).
- [x] Nhập `.tsulic`: chọn tệp, dán chuỗi, quét QR (`lib/pro/license_import.dart`). Bản Play: `queryPurchasesAsync(SUBS)` có
  `tsudev_pro` ⇒ `TsuProStatus.activeNow()` (`lib/pro/store_pro.dart`, `in_app_purchase_android`).
- [x] Huy hiệu `status.badge(now, display:)` + công tắc hiện/ẩn, chủ đề Pro `isPro`, nhắc gia hạn `maybeShowProRenewal(state: status)`.
- [x] Gỡ đăng nhập/QR/`/me/entitlements`/mã cài đặt khỏi app; xoá khoá cục bộ cũ + refresh token ở lần chạy đầu
  (`removeLegacyLocalKeys` + `legacyEntitlementKeys` + `removeLegacySecureKeys`). Máy chủ: gỡ kênh RP, `/me/entitlements`, bảng
  `entitlements` (migration 0005). ADR-0010.
- [x] Xoá secret Worker `RP_PRIVATE_JWK` + tệp khoá cục bộ (04/12), phiếu tsumind XD-0005 gỡ `rpPublicJwk` ⇒ XK-0003 ĐÓNG "đã gỡ".
  Deploy máy chủ (migration 0005) XONG 08/12/2026 (run 47364898179 success).
- Tiêu chí: app không gọi máy chủ quyền lợi/đăng nhập; huy hiệu, chủ đề, nhắc gia hạn chạy từ `.tsulic`/cửa hàng; test đạt; điền
  HD-0013 mục 7 + báo `tsudev-ui-flutter`.

## Phase ⏰ Play Console (sau 25/12/2026, phiếu DP-0010, GP1)

Chủ dự án chốt (DP-0008, `STORE_SUBMISSION.md` mục 4.1.1): KHÔNG gửi bản/sửa hồ sơ Play Console trước 26/12/2026; bản Android
sẵn sàng sớm ⇒ GitHub Releases. Đây là lần nộp đầu của Sound Db.

- [ ] Lập `docs/store/google-play.md` khớp hành vi thật của bản sẽ gửi (ADR-0008/0010: không tài khoản trong app, dữ liệu đo chỉ ở
  thiết bị; mục An toàn dữ liệu: micro xử lý tại máy, không thu thập; URL chính sách quyền riêng tư; không cần URL xoá tài khoản vì app
  không tạo tài khoản; quyền truy cập cho người duyệt: không cần đăng nhập).
- [ ] Từ 26/12/2026: báo trước chủ dự án, mở trình duyệt cho chủ dự án tự đăng nhập, agent điền theo hồ sơ trong repo (GP1 bước 1-7).
- Tiêu chí: hồ sơ trong repo là nguồn sự thật, khớp bản AAB gửi; không thao tác Play Console trước 26/12/2026.

## Đợt Q13 - Bảo mật, cổng cài đặt, gỡ tài khoản/Pro, chỉ tiếng Việt, logo, một lần phát hành (lập 11/12/2026)

Đầu vào: bộ quy ước v13.87.0 (nhánh `chore/dong-bo-quy-uoc-13-87`, chưa commit), `logs/RA_QUET.md` 21:35 11/12, phiếu MỞ trong
`logs/handover/`. Số đo xuất phát: `check-standards.sh` không TRƯỢT (LƯU Ý: thiếu `app-integrity.json`, `network-egress.json`, mục
`## Kế hoạch huy hiệu`); `check-install-update.sh` TRƯỢT (chặn merge từ **23/12/2026**); `check-logo-nen.py` 5 vi phạm + AVIF/WebP cần
Pillow; `check-nen-tang-dung.py` 0 vi phạm; `.standards/tokens` đổi. Nền tảng: chỉ Windows + Android (ADR-0009); sản phẩm chỉ tiếng
Việt (ADR-0021); Play Console chỉ từ 26/12/2026.

Thứ tự theo phụ thuộc + rủi ro: bảo mật trước ⇒ cổng có hạn 23/12 ⇒ dọn phiếu ⇒ GỠ mã (tài khoản máy chủ, Pro, tiếng Anh) ⇒ mới
làm luồng cập nhật, UI, logo, web ⇒ hồ sơ ⇒ MỘT lần phát hành ở cuối (P11). Các Phase app (P5-P8) chỉ chạy `flutter test` tại máy +
CI PR; không dựng release giữa chừng. Việc 👤 ghi STATE, không chặn Phase khác.

Kết luận kiểm phiếu cũ (đo 11/12): **NB1R làm HD-0027 thành thừa** - app đã gỡ đăng nhập ở S8 (không còn OIDC trong `apps/app`);
còn đăng nhập chỉ ở web (`dang-nhap.astro`, `bang-dieu-khien.astro`) + Worker (`src/auth/*`, `src/me/*`, `OIDC_ISSUER` trong
`wrangler.jsonc`). P4 gỡ hẳn ⇒ không còn issuer để đổi ⇒ HD-0027 đóng "không áp dụng - đã gỡ OIDC" (chỉ đổi host bản kê nếu P7
gọi bản kê, dùng thẳng `tsumind.com`). Tương tự phiếu 01 (client OIDC), QR1/QR3, LG4, PRO1, PRO2 nghiệm thu, E2E1 trở thành thừa.
HD-0194 (gộp kênh RP/entitlements Pro) đã làm thực tế ở S8 (PR #89, migration 0005, XK-0003) ⇒ chỉ điền Kết quả + đóng.
HD-0011 (`tsumind_ui` >= v0.13.0) đã thực tế: app ghim v0.17.0 (`024666b`) ⇒ điền + đóng. FM1 (Chivo Mono web) đã có
`apps/web/src/styles/fonts-mono.css` + `public/fonts/OFL-ChivoMono.txt` ⇒ kiểm mục 4 rồi đóng. HD-0174: cổng 0 vi phạm ⇒ chỉ thêm bước CI
+ đóng (P9). UT1: CI/release đã gỡ macOS/iOS/Linux (PR #96) ⇒ còn khối nền tảng website + PLAN (P9).

## Phase P1 - Bảo mật + commit đồng bộ quy ước v13.87.0 (RQ1, SEC3, GH1, HD-0050 phần còn lại)

Mô hình: **Opus** (bảo mật, quyết định dismiss/ghi THREAT_MODEL). Làm ĐẦU TIÊN, gộp luôn việc đồng bộ đang treo.

- [x] Sinh lại token theo `.standards/tokens` mới: `node scripts/build-tokens.mjs`; test token/tương phản app + web xanh (bộ sinh có danh
  sách vai trò cố định ⇒ thêm `primary-from`, `primary-to`, `primary-shadow`, `highlight` - HD-0147 mục 2 ý 1).
- [x] tsuguard 2 phát hiện lịch sử `apps/app/test/backup_test.dart`: xác minh là chuỗi giả (`test-...-not-real`). Giả ⇒ đổi sang giá trị rõ
  là giả + khai ngoại lệ đúng chuẩn tsuguard; **nghi thật ⇒ HARD STOP 12.1 điểm 4(c)**, báo chủ dự án, phiếu `XK`, không xoá lịch sử.
- [x] `npm audit` 8 (4 cao có bản vá) ⇒ nâng/`overrides` tới 0 cao; Dependabot alert `css-what` (medium) đóng bằng bản vá.
- [x] `cargo audit` 3 ⇒ nâng crate hoặc ghi lý do (không có bản vá) vào `docs/THREAT_MODEL.md` + `audit.toml` có hạn xét lại.
- [x] PR Dependabot #81, #82: gom vào PR của máy (`git cherry-pick -x`) hoặc đóng kèm lý do (MAJOR ⇒ PR nâng cấp riêng, ADR-0004/0024);
  workflow `Dependabot Updates` đỏ trên `main`: đọc log, sửa cấu hình `.github/dependabot.yml`.
- [x] Code scanning Scorecard 4 cao quá 7 ngày (Vulnerabilities, Maintained, CodeReview, BranchProtection): Vulnerabilities tự hết
  sau 2 ý trên; 3 cảnh báo quy trình ⇒ dismiss có lý do + mục `THREAT_MODEL.md` (không nới ruleset).
- [x] HD-0050 còn: rà STATE dòng "lệnh gộp bị chặn" (KN-0028) ⇒ sửa/gỡ; điền Kết quả + đóng HD-0050.
- [x] Chạy lại `.standards/scripts/gh-ra-quet.sh --sau --cong --ghi-nhat-ky`, `check-standards.sh`; PR `chore(standards): đồng bộ
  v13.87.0 + vá bảo mật`; gộp qua `duyet-pr.py` (làn C nếu chạm workflow: `--ra-doc-lap` của subagent opus).

Nghiệm thu: dòng mới `logs/RA_QUET.md` có `audit` 0 mức cao, `db=0`, `prbot=0`, `wf=0`, `tsuguard=0` (hoặc ngoại lệ có lý do),
`cs` chỉ còn cảnh báo đã dismiss có lý do; CI xanh; RQ1 mục 7 điền số trước/sau ⇒ RQ1, SEC3, GH1 (dòng sound-db) ĐÓNG.

## Phase P2 - Cổng cài đặt + cập nhật một chạm: khai báo và bộ cài Windows theo người dùng (HD-0075, DP-0003, INT1; HẠN 22/12/2026)

Mô hình: **Opus** (đường cài/dữ liệu đã phát hành - bẫy DL1 mất dữ liệu). PHẢI gộp trước 23/12/2026.

- [x] Đọc `APP_INTEGRITY.md` 0.1, 2.1, 2.6, 2.7, 8.1 và `INSTALL_LOCATIONS.md` 1-3, 6-7; chạy
  `.standards/scripts/check-install-update.sh --root .` ghi từng dòng TRƯỢT vào PR.
- [x] Kiểm kê thật (bảng vào DP-0003 Kết quả): Windows hiện phát hành `.zip` (`release.yml` dòng 81, chưa có `.exe`); thư mục dữ liệu hiện tại
  (`CompanyName` `TsuDEV` ⇒ `%APPDATA%\TsuDEV\...`), Android sandbox.
- [x] Bộ cài Windows `.exe` theo người dùng (Inno: `PrivilegesRequired=lowest`, KHÔNG `PrivilegesRequiredOverridesAllowed`, đích
  `%LOCALAPPDATA%\Programs\TsuMIND\SoundDb`), chỉ x64 (KN5R); bước `release.yml` dựng + ký như gói hiện tại; giữ `.zip` cho scoop tới khi
  manifest đổi.
- [x] Dữ liệu sang `%APPDATA%\TsuMIND\SoundDb`: bước chép lần chạy đầu (mẫu qulythuchi #111, `INSTALL_LOCATIONS.md` 6) + test nâng cấp
  (CSDL + kho bí mật còn nguyên). Không đổi `CompanyName`/định danh trước khi có bước chép (DL1) ⇒ đóng DL1 khi test đạt.
- [x] `app-integrity.json` ở gốc từ mẫu: `channels`, `install_scope` (`per-user` Windows, `sandbox` Android), `silent_update` +
  `update_gate.silent_test` (trỏ test 6 ca của P7) hoặc `na` có lý do đúng chuẩn, `update_gate.badge` (P7), `version_raise` tạm `na`
  tới P11 nếu cổng cho phép (HD-0087 hạn 01/01/2027).
- [x] `release.yml`: gọi `.standards/scripts/check-install-update.sh` TRƯỚC bước tạo Release.
- [ ] Nếu cổng đòi tệp test `silent_test` tồn tại và chạy ⇒ làm P7 NGAY sau P2, vẫn trước 23/12 (đẩy P3-P6 lùi).
  → 11/12: cổng CHẤP NHẬN `silent_update: {"na": ...}` tạm, nên P7 không bắt buộc ngay sau P2; vẫn PHẢI xong trước 01/01/2027 và nên trước 23/12 (kênh winget/scoop cần một chạm).

Nghiệm thu: `check-install-update.sh` thoát 0 trên nhánh và trên `main` trước 23/12; `check-standards.sh` 5e không còn LƯU Ý cổng cài
đặt; test nâng cấp thư mục dữ liệu xanh. Đóng HD-0075, DP-0003, INT1 (phần khai báo), DL1.

## Phase P3 - Dọn phiếu cũ, nhánh, STATE (DP-0001, CT0 và phiếu thừa)

Mô hình: **Sonnet** (việc giấy tờ). Có thể làm song song với P2 (chỉ chạm `logs/`).

- [x] `tsu-phieu kiem`; `tsu-phieu don --kiem` rồi `--xoa` (phiếu đủ điều kiện); xoá 11 nhánh xa đã gộp (`git push origin --delete`,
  chỉ nhánh đã gộp vào `main`).
- [x] Điền Kết quả + ĐÓNG (11/12: 27 phiếu đóng; DM1 còn việc ngoài repo, bàn giao 06 đóng; PRO2/LG1/QR3 đã đóng từ trước) (đã làm thực tế hoặc thừa sau ADR-0008/0009/0010/0024/0030): HD-0194 (S8 #89), HD-0011 (v0.17.0), PRO1, PRO2
  (nghiệm thu bằng tài khoản thừa), E2E1 (đồng bộ đám mây đã bỏ), QR1 + QR3, LG4 (không còn đăng nhập app), 03 glibc Linux + AP2 + AP3
  (nền tảng dừng, ADR-0009), V1 (khuôn tên tệp đã áp ở release.yml - kiểm), DM1 (còn việc ngoài repo ⇒ chuyển phiếu cho repo giữ), TM7XR,
  TMP1, CT0, HD3 + KN9R (thay bằng ADR-0024), LG1/LG2 (chuyển phần còn lại sang P8), bàn giao 05/06/07/08/09/11 (mục còn dở chép vào STATE
  rồi đóng), UI2, SEC2 (kiểm trang security), 04 logo riêng (đã có logo riêng LG1).
- [x] KN5R: kiểm 5j đạt, thêm `docs/vi/PHAT-TRIEN.md` theo mẫu, mục 5 "không áp dụng" ⇒ đóng. TK1-ADR3: xếp tầng token trong `AGENTS.md`
  B.1 (deploy đã qua CI `deploy.yml` - tầng 0), sổ hạn ⇒ đóng hoặc ghi 👤 thiếu token.
- [x] Gọn `logs/STATE.md` hàng đợi: bỏ dòng đã thừa (Pro tài khoản, QR3, đăng nhập tsudev, macOS `InfoPlist`, linux-packages, homebrew),
  dòng 👤 khoá công khai `.tsulic` ⇒ thay bằng "thừa sau HD-0095" khi P5 xong; `AGENTS.md` B.4 bỏ dòng macOS/`.tsulic` khi tương ứng.

Ghi chú 11/12: `tsu-phieu don --kiem` chưa có phiếu đủ điều kiện xoá (phải đóng + commit cuối > 30 ngày) ⇒ xoá sau 11/01/2027; nhánh xa đã gộp = 0 (đã dọn từ trước). 12/12: KN5R, TK1-ADR3 đóng, STATE gọn; DM1 còn mở (việc ngoài repo, chờ bản phát hành kế).

Nghiệm thu: `gh-ra-quet.sh` báo `phieu_cu` <= số phiếu còn việc thật (dự kiến <= 15), `nhanh_gop=0`; `tsu-phieu kiem` đạt; mọi phiếu đóng
có Kết quả.

## Phase P4 - Gỡ tài khoản/đăng nhập web + máy chủ, khai đường mạng (NB1R; HD-0027 và phiếu 01 thành thừa)

Mô hình: **Opus** (xác thực, migration D1 production, dữ liệu cá nhân).

- [x] Kiểm kê đường mạng (bảng vào NB1R Kết quả): app (`url_launcher`, tsulink LAN E4, `in_app_purchase_android` E3 - gỡ ở P5), web,
  Worker. `allowBackup`, quyền mạng Android.
- [x] Web: gỡ `dang-nhap.astro`, `bang-dieu-khien.astro` (+ bản `/en/`), `src/scripts/dang-nhap.ts`, chữ "Tài khoản" ở header; trang
  quyền riêng tư ghi "không thu thập, không gửi dữ liệu; mạng chỉ để kiểm phiên bản/tải cập nhật"; 301 hai đường cũ về trang chủ.
- [x] Worker: gỡ mã (25/12/2026, ADR-0013); việc xoá bảng tách ra mục dưới. Gỡ `src/auth/*`, `src/me/*`, `OIDC_ISSUER`, secret phiên; giữ phục vụ tĩnh, `/do/` CSP, `/api/v1/health`. Migration mới
  `0006_*` DROP bảng người dùng/thiết bị/nhật ký (0001-0005 bất biến) - 👤 xác nhận xoá (D1 chỉ có tài khoản thử của chủ dự án; ghi nhật ký
  xoá theo ADR-0008 mục 3, Luật 91/2025/QH15).
- [x] `network-egress.json` từ mẫu (E1 bản kê `tsumind.com`, E2 GitHub Releases, E3 Play, E4 LAN tsulink, `neutral_hosts`/`scan_exclude` có
  lý do); `.standards/scripts/check-network-egress.sh` đạt; thêm vào CI.
- [x] 👤 Xác nhận xoá dữ liệu tài khoản cũ trong D1 (chủ dự án đồng ý 25/12/2026) ⇒ migration `0006` DROP bảng.
- [ ] 👤 Duyệt lượt deploy chạy migration `0006`; sau đó gỡ secret Worker `SESSION_SECRET`, `IP_HASH_SALT`, ghi nhật ký xoá vào STATE.
- [ ] Phiếu `XD`/`HD` tới `tsumind-org/tsumind`: gỡ client OIDC `sounddb` (hai redirect) khỏi `OAuthClient`; `AGENTS.md` B.1/B.5 bỏ mục
  đăng nhập. HD-0027 + phiếu 01 ⇒ Kết quả "không áp dụng - đã gỡ OIDC" + ĐÓNG.
- [x] Test máy chủ (vitest-pool-workers): `/auth/*`, `/api/v1/me*` 404; `npm test && npm run build`, `astro check`.

Nghiệm thu: `git grep -iE "oidc|OIDC_ISSUER|/auth/|dang-nhap"` (trừ `.standards/`, migrations cũ, CHANGELOG, ADR) rỗng;
`check-network-egress.sh` + `check-standards.sh` 5f ĐẠT; deploy (👤 hoặc `duyet-moi-truong.py`) + đo `/api/v1/health` 200. NB1R ĐÓNG
(phần chế độ máy bay + đo proxy chạy lại ở P11).

## Phase P5 - App + web: gỡ TsuMIND Pro, nút Ủng hộ, modal trước khi ra ngoài app (HD-0095)

Mô hình: **Sonnet** (kế hoạch rõ trong phiếu); lên Opus nếu danh sách trắng URL/scheme có ca mơ hồ.

- [x] (24/12/2026, ADR-0012) Gỡ `apps/app/lib/pro/*` (`.tsulic`, `license_keys.dart`, `store_pro.dart`, `pro_page.dart`), `in_app_purchase_android` +
  quyền `com.android.vending.BILLING`, chủ đề/huy hiệu Pro, nhắc gia hạn, chuỗi Pro trong `app_vi.arb`; lần chạy đầu xoá khoá `tsu.pro_*`
  (mở rộng `legacy_cleanup.dart`). Biến thể dựng `SOUNDDB_STORE=play` không có nút Ủng hộ (bỏ khi dựng).
- [x] Nút góp tiền: KHÔNG làm, ADR-0047 của bộ quy ước (23/12/2026) cấm mọi lối góp tiền.
- [ ] Mọi lời gọi `url_launcher` qua MỘT hàm mở-ngoài có modal (focus "Huỷ", Esc/quay lại = Huỷ) + danh sách trắng ghim trong mã; test đủ
  bảng ca mục 3 điểm 9 (scheme cửa hàng, URL tuần tự hoá lại). Dùng `tsumind_ui` nếu đã có bản có modal, chưa có thì tự viết.
- [x] (24/12/2026, còn dòng "URL ngoài danh sách trắng" làm cùng mục modal) Web: bỏ khối/liên kết Pro, `tsumind.com/pro`; `THREAT_MODEL.md` bỏ giả mạo `.tsulic`, thêm "URL ngoài danh sách trắng"; AGENTS.md B.4/B.5
  bỏ dòng Pro; ADR repo mới ghi thay ADR-0009/0010 phần Pro (theo ADR-0030 bộ quy ước).
- [ ] `flutter analyze --fatal-infos`, `flutter test`; `npm test && npm run build`.

Nghiệm thu: `git grep -iE "tsulic|pro_until|TsuBadge|ProPurchase|billing|tsumind\.com/pro"` (trừ `.standards/`, CHANGELOG, ADR cũ) rỗng; test
modal + danh sách trắng xanh trong CI. HD-0095 ĐÓNG ở P11 (sau phát hành); việc 👤 khoá công khai `.tsulic` (HD-0013) bỏ khỏi STATE.

## Phase P6 - Chỉ tiếng Việt: app + web (HD-0018)

Mô hình: **Sonnet**. PR riêng `refactor(i18n): chỉ giữ tiếng Việt (ADR-0021)`.

- [ ] App: xoá `app_en.arb` + `app_localizations_en.dart`, `flutter gen-l10n`; `supportedLocales` chỉ `vi`; bỏ mục chọn Ngôn ngữ; lựa chọn đã
  lưu `en` ⇒ vi; test khởi động: hệ thống `en` ⇒ giao diện tiếng Việt; `core/format.dart` cố định `vi`.
- [ ] Web: xoá `src/i18n/en.ts`, `src/pages/en/`, `public/lang.js`, `hreflang`, bộ chuyển ngôn ngữ; `lang="vi"`; Worker 301 `/en/*` ⇒
  đường tương ứng (bỏ bản `/en/do/` khỏi `run_worker_first` + route `/en/do/*`); sitemap chỉ vi.
- [ ] README, ghi chú phát hành, manifest winget/scoop (`packaging/package.json`): chỉ tiếng Việt. AGENTS.md B.5 mục i18n + B.4 dòng
  `NSMicrophoneUsageDescription` (iOS dừng) cập nhật.

Nghiệm thu: không còn tệp chuỗi EN do repo viết (`git ls-files | grep -iE "(_en\.|/en/|en\.ts)"` rỗng ngoài `.standards/`); analyze/test/
build/`astro check` xanh. HD-0018 ĐÓNG ở P11.

## Phase P7 - Luồng cập nhật một chạm + huy hiệu bản cũ trong app (HD-0075 phần app, HD9R, INT1 phần cổng phiên bản)

Mô hình: **Opus** (kiểm chữ ký bản kê, tải + cài gói). Nếu P2 phát hiện cổng đòi test này ⇒ làm ngay sau P2, trước 23/12.

- [x] Đọc bản kê đã ký, khoá app bằng `TsuUpdateGateView` của `tsumind_update_gate` (`tsumind_ui` v2.1.1): có bản mới là khoá, đúng hai nút,
  không có nút bỏ qua; mất mạng thì dùng bình thường. Test ở `apps/app/test/update_gate_test.dart`. `Cập nhật ngay` mở trang tải.
- [x] `version_raise`, `kenh-phat-hanh.yml`, job `nang-latest` và bước `--kiem-da-noi` (HD-0087). Chờ website chính cấp bí mật riêng rồi bật
  biến repo `PHAT_HANH_SAN_SANG=true`.
- [ ] Windows: tải `.exe` đúng x64, kiểm SHA-256/chữ ký, chạy cài im lặng theo người dùng, khởi động lại. Android (bản GitHub): tải APK đúng
  ABI, kiểm, giao `PackageInstaller` (hệ thống vẫn hỏi - ghi giới hạn vào `app-integrity.json`); bản Play ⇒ API cập nhật của cửa hàng.
- [ ] Test 6 ca cập nhật một chạm (`APP_INTEGRITY.md` 2.7) + huy hiệu: `k`=0 không, 1 vàng, >=2 đỏ, thiếu `recent` ⇒ vàng; ghép icon
  `ghep-huy-hieu.mjs --hc`, hiện ở khay/overlay Windows + trong app.
- [ ] `app-integrity.json`: `update_gate.silent_test`, `update_gate.badge`; `revokedIds` thừa (Pro đã gỡ) ⇒ bỏ dòng AGENTS.md B.4.

Nghiệm thu: test 6 ca + huy hiệu xanh; `check-install-update.sh` + `check-standards.sh` 5e ĐẠT không LƯU Ý; HD9R, INT1 ĐÓNG.

## Phase P8 - Logo, icon, giao diện kính nhẹ (HD-0116, HD-0153, HD-0147, LG2 phần còn lại)

Mô hình: **Sonnet**; bố cục/giao diện mới ⇒ hỏi chủ dự án trước khi chốt (mục 6.5).

- [ ] Sửa 5 vi phạm `check-logo-nen.py`: logo nguồn SVG/PNG trong suốt >= 512 px, không chữ, không ô nền; đối chiếu SHA-256 `/eco/sounddb*.svg`
  (B.4 dòng logo) rồi chạy lại `apps/web/scripts/brand-assets.mjs`; icon OS/maskable/adaptive giữ nền đặc, thu vừa vùng an toàn (40%,
  66/108dp); đủ mật độ `.ico` 16-256, favicon 16/32/96, apple-touch 180, PWA 192/512.
- [ ] CSS: bỏ `border-radius`/`clip-path`/`mask`/`object-fit: cover` trên logo trong suốt (web + `apps/app/lib/widgets/common.dart`).
- [ ] CI: bước `pip install Pillow==<ghim>` + `python3 -I .standards/scripts/check-logo-nen.py assets/brand apps/web/public --css apps/web/src`.
- [ ] App theo `DESIGN_SYSTEM.md` 5.1: nút chính gradient, kính mờ chỉ thanh đầu/menu/hộp thoại, tương phản cao ⇒ nền đặc (dùng `tsumind_ui`
  bản mới nếu có - HD-0138); test tương phản + ảnh vàng cập nhật.
- [ ] Ảnh chụp thật: đầu trang web 390/1280 px Sáng/Tối, favicon tab, icon app Windows + Android (lưu `logs/qa/<ngày>/`).
- [ ] Phiếu `WEB` tới `tsumind-org/tsumind` kèm đường logo trong suốt.

Nghiệm thu: `check-logo-nen.py --css` 0 vi phạm trong CI; ảnh chụp thật trọn hình; test app xanh. HD-0116, HD-0153, HD-0147, LG2 ĐÓNG.

## Phase P9 - Website: tên miền TsuMIND, khối nền tảng, khai báo kiến trúc (HD-0007, TMD1, XD-0002, UT1, NN1, HD-0174, FM1, HD4R web)

Mô hình: **Sonnet**.

- [x] (11/12, PR #106, Deploy 48813103682: host mới 200, tên cũ 307) Kiểm `curl -sI https://sound.tsumind.com` (chế độ 6b); chưa gắn ⇒ thêm custom domain vào `wrangler.jsonc` rồi deploy; canonical,
  `og:url`, `sitemap.xml`, `robots.txt` (`Sitemap:` tuyệt đối), link README/app/`packaging` sang `sound.tsumind.com`; tên cũ giữ 301.
- [x] `NAMING_LEGACY=full NAMING_STRICT=1 .standards/scripts/check-naming.sh` đạt (ngoại lệ `allowlist-legacy.txt`), bật trong CI;
  `apps/app/test/tsudev_mark_test.dart`, `DauTsuDev.astro` đổi tên.
- [x] Trang tải về: chỉ Windows (`.exe` + `winget install --id <id> -e` / `scoop install tsumind/sound-db`, nút sao chép) + Android; danh
  sách nền tảng là MỘT mảng; CI `check-nen-tang-dung.py apps/web/src apps/app/lib/l10n/app_vi.arb README.md`.
- [ ] `docs/ARCHITECTURE.md`: "Nền tảng theo giai đoạn" + "Website sản phẩm" (hero, thứ tự khối); `AGENTS.md` B.1 hai dòng (NN1);
  đối chiếu 6 quy tắc `LANGUAGE_SELECTION.md` 5.2 ⇒ khoảng trống ghi Phase mới.
- [ ] FM1 mục 4 (số 0 trơn, chữ có dấu trong khối mã) kiểm.
- [ ] Phiếu `WEB` cho website chính (URL mới, danh sách nền tảng); nhắn phiên `homebrew-tap` (XD-0002 - dù macOS dừng, homepage cask cũ).

Nghiệm thu: `sound.tsumind.com` 200 + header bảo mật; `check-naming.sh` strict + `check-nen-tang-dung.py` đạt trong CI. HD-0007, TMD1,
XD-0002, UT1, NN1, HD-0174, FM1 ĐÓNG.

## Phase P10 - Hồ sơ: huy hiệu, cửa hàng, liên tục khoá ký (HH1, HD4R, DP-0010, DP-0005)

Mô hình: **Sonnet** (tài liệu). Xong TRƯỚC 26/12/2026 (DP-0010).

- [ ] `docs/certification/openssf-best-practices.md` (BP 16974: `repo_url`/`homepage_url` tên mới, chạy thử `bp-wsl.cjs fill` trước),
  `microsoft-store.md`, `google-play.md` (C8).
- [ ] `docs/store/google-play.md` khớp bản P11: không tài khoản, không mua hàng trong app (Pro đã gỡ), micro xử lý tại máy, An toàn dữ
  liệu "không thu thập", URL `/privacy`, không cần URL xoá tài khoản, người duyệt không cần đăng nhập.
- [ ] DP-0005: kiểm kê khoá ký tự quản (APK đã đổi khoá XK-0007, `.exe` chưa ký) ⇒ `docs/key-continuity/` hoặc "không áp dụng" + lý do.

Nghiệm thu: `check-standards.sh` 5i ĐẠT; HH1, HD4R ĐÓNG; DP-0010 còn mở chỉ cho Phase ⏰ Play Console.

## Phase P11 - Phát hành duy nhất + nghiệm thu máy thật + đóng phiếu (HD-0087, S7 Tsu Link, NB1R/HD-0095/HD-0018 đóng)

Mô hình: **Sonnet**; rà soát trước phát hành ⇒ subagent **Opus**.

- [ ] HD-0087: `app-integrity.json` `version_raise`, chép `kenh-phat-hanh.yml`, job `nang-latest` sau job xuất bản trong `release.yml`;
  `nang-ban-ke.py --dry-run`; ruleset thẻ `v*`; phiếu `XD` về bộ quy ước để đặt Environment `versions` (👤/điều phối), `--kiem` ĐẠT.
- [ ] CHANGELOG + thẻ `v26.12.DDNN` (versionCode arm64 = số dựng + 2000, > 26.12.1101); 👤/agent duyệt Environment `release`.
- [ ] Máy thật Android: chế độ máy bay đủ tính năng trừ kiểm cập nhật; đo byte theo UID = 0 ngoài E1-E5 (NB1R); cài đè bản cũ ⇒ dữ liệu còn.
- [ ] Windows: cài `.exe` theo người dùng, dữ liệu chép từ thư mục cũ (P2), cập nhật một chạm từ bản trước; S7 hai máy Tsu Link (ghép QR,
  hai chiều, xung đột, tường lửa).
- [ ] `versions.json` công khai thấy `latest` = bản vừa phát hành; điền Kết quả + ĐÓNG HD-0095, HD-0018, HD-0087, NB1R; S7 `[x]`.

Nghiệm thu: Release có `.exe` + APK + SHA256SUMS ký; `check-install-update.sh` thoát 0 trong `release.yml`; mọi phiếu trong đợt Q13 ĐÓNG
hoặc ghi lý do còn mở; STATE + AKB cập nhật.

## Kế hoạch huy hiệu

| Mã | Huy hiệu | Trạng thái | Hồ sơ | Hạn | Người làm |
| --- | --- | --- | --- | --- | --- |
| C1 | OpenSSF Best Practices | passing (id 16974) ⇒ silver; sửa `homepage_url` sang `sound.tsumind.com` | `docs/certification/openssf-best-practices.md` | 31/01/2027 | agent (👤 đăng nhập) |
| C2 | OpenSSF Scorecard | `scorecard.yml` có; 4 cảnh báo cao xử lý ở P1 | `docs/THREAT_MODEL.md` | 18/12/2026 | agent |
| C3 | Chữ ký + chứng thực bản phát hành | APK ký; thêm attestation/SBOM ở P11 | `.github/workflows/release.yml` | P11 | agent |
| C4 | Microsoft Store | chưa (chỉ đường miễn phí) | `docs/certification/microsoft-store.md` | sau P11 | 👤 + agent |
| C5 | winget / Scoop | Scoop có; winget chờ (bộ phân loại từng chặn) | `packaging/package.json` | sau P11 | agent (👤 nếu bị chặn) |
| C6 | Ký mã Windows (SignPath) | chưa: đo 0/6 điều kiện (25/11) | - | xét lại 03/2027 | 👤 |
| C7 | WDSI báo nhầm | khi có tệp bị gắn cờ | `docs/store/antivirus.md` | theo sự cố | agent + 👤 |
| C8 | Google Play Console | chưa: lần nộp đầu từ 26/12/2026 | `docs/store/google-play.md` | 26/12/2026 | 👤 + agent |
| C9 | Search Console + Bing (Domain `tsumind.com`) | website đạt mục 2.2 sau P9 | `apps/web/public/robots.txt` | P9 | phiên điều phối + agent |
| C10 | Nhãn hiệu | không áp dụng: có phí (nguyên tắc chi phí 0) | - | - | - |
| C11 | Quyền tác giả | không áp dụng: có phí (nguyên tắc chi phí 0) | - | - | - |

## Việc 👤 của đợt Q13 (không chặn Phase khác)

- P4: duyệt deploy chạy migration 0006 (đã đồng ý xoá 25/12/2026).
- P8/P9: duyệt giao diện kính nhẹ + trang tải về mới trước khi gộp (mục 6.5 - giao diện).
- P10: đăng nhập bestpractices.dev; P11: cầm máy Android + Windows cùng Wi-Fi cho Tsu Link, TalkBack nghe thật.
- P11: phiên điều phối đặt Environment `versions` (`dat-versions-env.sh`); Play Console chỉ từ 26/12/2026 (Phase ⏰).
