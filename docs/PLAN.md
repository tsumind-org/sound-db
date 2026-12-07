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
