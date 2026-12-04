# ADR-0010: Quyền lợi TsuMIND Pro trên thiết bị (`.tsulic` + cửa hàng); gỡ đăng nhập app và kênh RP

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 04/12/2026
- **Người quyết định**: chủ dự án (ADR-0008 của bộ quy ước - không tài khoản trong sản phẩm, PRODUCT_POLICY v5.x mục 3.6, 7.4);
  agent-sound áp dụng theo phiếu `HD-0013` (tsumind-ui-flutter) và Phase S8 của `docs/PLAN.md`.
- **Thay thế**: ADR-0003 (đăng nhập qua máy chủ Sound Db) phần APP, ADR-0008 (đăng nhập QR chéo thiết bị), phần "JWS quyền lợi qua
  máy chủ" của ADR-0009. Web vẫn còn đăng nhập (Bảng điều khiển: thiết bị, nhật ký, xuất/xoá tài khoản) tới phiếu NB1R.

## 1. Bối cảnh

ADR-0009 giữ quyền lợi Pro theo tài khoản: app đăng nhập tsudev.com qua máy chủ (OIDC + PKCE), máy chủ hỏi JWS quyền lợi qua kênh RP
(`private_key_jwt`, secret `RP_PRIVATE_JWK`), app kiểm JWS bằng JWKS. Bộ quy ước bỏ tài khoản/máy chủ quyền lợi (ADR-0008): Pro đọc
từ thư viện cửa hàng hoặc giấy phép ngoại tuyến `.tsulic` ký Ed25519. `tsumind_ui` v0.14.0 có `TsuLicenseStore` + `TsuProStatus` và sẽ
gỡ JWS/JWKS/DPoP/`InstallationId`/màn đăng nhập ở bản MAJOR kế tiếp. Khoá RP còn bị coi là đã lộ (phiếu XK-0003).

## 2. Quyết định

1. App: `ProService` = `TsuLicenseStore` (khoá `tsu.licenses`, kiểm lại chữ ký mỗi lần đọc) gộp Play Billing (bản `SOUNDDB_STORE=play`:
   `queryPurchasesAsync(SUBS)` có `tsudev_pro` ⇒ `TsuProStatus.activeNow()`, không lưu, không nhắc gia hạn). Khoá công khai ghim ở
   `lib/pro/license_keys.dart` (chủ dự án cấp; rỗng ⇒ mọi `.tsulic` bị từ chối). `revokedIds` rỗng tới khi app đọc bản kê phiên bản.
2. Nhập `.tsulic`: chọn tệp (≤ 4 KB), dán chuỗi (không tự đọc clipboard), quét QR (camera xin khi bấm). Lựa chọn hiện/ẩn huy hiệu
   lưu cục bộ (`sounddb.badge_display`).
3. Gỡ khỏi app: `AuthService`, nút đăng nhập, quét QR đăng nhập, `/me/entitlements`, mã cài đặt, scheme `com.tsudev.sounddb:/auth/callback`
   (Android/iOS), quyền `network.server` của macOS Release, phụ thuộc `app_links`/`http`/`crypto`. Lần chạy đầu xoá khoá cục bộ
   `tsu.entitlements.jws|jwks`, `tsu.installation_id`, `tsu.dpop.key` (+ `removeLegacyLocalKeys`) và refresh token trong kho bí mật.
4. Máy chủ: gỡ `src/pro/entitlements.ts`, `GET /api/v1/me/entitlements`, trường `pro` của `/api/v1/me`, `RP_PRIVATE_JWK`; migration
   0005 xoá bảng `entitlements` (tối thiểu hoá dữ liệu). Khoá RP: xoá secret Worker + tệp cục bộ, báo tsumind gỡ `rpPublicJwk`.

## 3. Hệ quả

- (+) App không gọi máy chủ nào cho Pro/đăng nhập; quyền lợi chạy ngoại tuyến hoàn toàn. Bề mặt tấn công máy chủ nhỏ hơn, hết khoá RP
  phải xoay.
- (−) Người đã mua Pro theo tài khoản phải được chủ dự án cấp `.tsulic` (NB1R mục 3). Bản app cũ đã cài gọi `/me/entitlements` nhận 404
  ⇒ rơi về JWS đệm còn hạn rồi miễn phí (Pro chỉ là huy hiệu/chủ đề, không mất chức năng hay dữ liệu).
- (−) Thu hồi giấy phép chưa có hiệu lực tới khi app đọc bản kê phiên bản đã ký (AGENTS.md B.4).
