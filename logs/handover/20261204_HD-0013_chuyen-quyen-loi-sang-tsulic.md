# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Chuyển quyền lợi Pro sang `.tsulic`/cửa hàng (`tsumind_ui` v0.14.0)

- **Mã phiếu**: HD-0013
- **Từ**: tsumind-ui-flutter (Phase NB1) - **Đến**: sound-db
- **Thời điểm**: 20:29 04/12/2026
- **Trạng thái**: ĐÓNG (04/12/2026, PR sound-db #89) - còn chờ khoá công khai `tsu-lic` của chủ dự án
- **Ưu tiên / hạn**: cao - trước bản phát hành kế tiếp của app (phiếu `20261202-NB1R`, ADR-0008)
- **AKB**: không

## 1. Bối cảnh

ADR-0008 bỏ tài khoản và máy chủ quyền lợi. `tsumind_ui` v0.14.0 có đường thay thế không dùng mạng. JWS quyền lợi, JWKS,
`TsuMindEntitlementsApi`, DPoP, `InstallationId`, đăng nhập (`TsuSignInScreen`, `TsuXdApprover`, `TsuAccountTile`) sẽ bị **gỡ ở bản MAJOR
kế tiếp** của `tsumind_ui`. Bản MAJOR chỉ phát hành khi app này đã chuyển xong và báo lại trong phiếu này.

## 2. Việc / đề xuất cụ thể

- [x] Nâng `ref: v0.14.0` trong `apps/app/pubspec.yaml` (gồm cả HD-0010/HD-0011 v0.13.0), chạy test.
- [x] Thay `EntitlementsRepository`/`EntitlementState` bằng `TsuLicenseStore` + `TsuProStatus` (README `tsumind_ui`, mục "Quyền lợi trên
      thiết bị"). `TsuLicenseVerifier(product: 'sounddb', publicKeys: {'tsu-lic-<năm>': <khoá công khai THẬT>})`. Khoá công khai do chủ dự án cấp
      (chưa có ⇒ ghi việc 👤 vào STATE). KHÔNG ghim khoá mẫu của `templates/tsulic/vectors.json`.
- [ ] `revokedIds` = `revoked_lic` (CHƯA: app chưa đọc bản kê phiên bản - rỗng, ghi AGENTS.md B.4 sound-db) của bản kê phiên bản đã kiểm chữ ký, app lưu gần nhất.
- [x] Nhập `.tsulic` từ chọn tệp, dán chuỗi hoặc quét QR (PRODUCT_POLICY 7.4).
- [x] Bản Play: Play Billing `queryPurchasesAsync` có `tsudev_pro` đang hiệu lực ⇒ `status.merge(const TsuProStatus.activeNow())`.
      Play không trả ngày hết hạn phía app, nên bản Play không có nhắc 7 ngày cuối (đúng 7.6: không có thời hạn ⇒ không hiện).
- [x] Huy hiệu: `status.badge(now, display: <lựa chọn hiện/ẩn lưu cục bộ>)`. Chủ đề Pro: `hasPro: status.isPro(now)`.
      Nhắc gia hạn: `maybeShowProRenewal(state: status, ...)`.
- [x] Gỡ đăng nhập, gọi `/me/entitlements`, mã cài đặt khỏi app. Xoá các khoá cục bộ `tsu.entitlements.jws`, `tsu.entitlements.jwks`,
      `tsu.installation_id` ở lần chạy đầu của bản mới. Người đã mua Pro theo tài khoản ⇒ báo chủ dự án cấp `.tsulic` (NB1R mục 3).
- [x] Điền mục 7, báo phiên tsumind-ui-flutter.

## 3. Bằng chứng

- PR #50 (`TsuProStatus`, `TsuLicenseStore`), PR #51 (v0.14.0): https://github.com/tsumind-org/tsumind-ui-flutter/releases/tag/v0.14.0
- Tài liệu `com.android.billingclient.api.Purchase`: chỉ có `getPurchaseTime()` (lần mua đầu), `isAutoRenewing()`, không có ngày hết hạn.

## 4. Bài học rút ra

- Thư viện cửa hàng phía app không phải lúc nào cũng trả ngày hết hạn. Mô hình quyền lợi phải có trạng thái "có Pro, không rõ hạn", và
  trạng thái đó không được tự bật lời nhắc gia hạn.

## 5. Phương án và lý do

Không phải phiếu XD.

## 6. Tiêu chí xong

- App không còn gọi máy chủ quyền lợi/đăng nhập; huy hiệu, chủ đề Pro, nhắc gia hạn chạy từ `.tsulic`/cửa hàng; test đạt.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: PR sound-db #89 (Phase S8, ADR-0010 của sound-db). `ref: v0.14.0`; `ProService` = `TsuLicenseStore` + `TsuProStatus`
  (`TsuLicenseVerifier(product: 'sounddb', publicKeys: tsuLicensePublicKeys)` - bảng RỖNG tới khi chủ dự án cấp khoá, đã ghi 👤 STATE;
  test chặn ghim khoá mẫu `vectors.json`). Nhập `.tsulic` bằng chọn tệp (≤ 4 KB) / dán / quét QR. Bản Play: `in_app_purchase_android`
  `queryPurchases(SUBS)` có `tsudev_pro` (đã mua) ⇒ `merge(TsuProStatus.activeNow())`, không lưu. Huy hiệu `status.badge(now, display:)`
  + công tắc hiện/ẩn lưu cục bộ (`sounddb.badge_display`); `tsuResolveProTheme(hasPro: status.isPro(now))`; `maybeShowProRenewal(state:
  status)`. Gỡ `AuthService`, `TsuAccountTile`, `TsuXdLink`, `EntitlementsRepository`, `EntitlementVerifier`, `DiscoveryJwks`,
  `InstallationId`, scheme callback. Lần mở đầu: `removeLegacyLocalKeys` + xoá `tsu.entitlements.jws|jwks`, `tsu.installation_id`,
  `tsu.dpop.key` + refresh token trong kho bí mật. Máy chủ: gỡ kênh RP + `/me/entitlements` + bảng `entitlements`.
  ⇒ sound-db KHÔNG còn dùng API sẽ gỡ ở bản MAJOR: JWS, JWKS, DPoP, `InstallationId`, `TsuMindEntitlementsApi`, màn đăng nhập.
- **Ngày**: 04/12/2026
- **Ghi chú cho phiên gửi**: (1) `removeLegacyLocalKeys` của v0.14.0 chưa xoá `tsu.entitlements.jws|jwks`, `tsu.installation_id`,
  `tsu.dpop.key` - app phải tự xoá; đề xuất bản MAJOR gộp vào hàm này. (2) `TsuProStatus.merge(activeNow)` bỏ `proUntil` của `.tsulic`
  ⇒ người có cả Play + `.tsulic` sắp hết hạn không được nhắc - đúng 7.6, chỉ ghi lại. (3) `revoked_lic` cần một nguồn bản kê phiên bản
  đã ký phía app - app chỉ phát hành qua cửa hàng/winget/scoop chưa có; nếu thư viện có tiện ích đọc bản kê thì sound-db sẽ dùng.
