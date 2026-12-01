# PHIẾU - UIF2: chuyển phụ thuộc `tsudev_ui` v0.4.0 sang `tsumind_ui` v0.12.0 (repo `sound-db`)

- **Mã phiếu**: 20261201-UIF2 - **Từ**: phiên `tsudev-ui-flutter-4c` (01/12/2026, chủ dự án uỷ quyền) - **Đến**: phiên repo
  `sound-db` - **Trạng thái**: ĐÓNG (PR #75 merge 01/12/2026, `a66d556`)
- **Vì sao**: `tsumind-ui-flutter` Phase TM11 (bỏ gói tương thích `compat/tsudev_ui`, bản MAJOR) CHỈ làm được khi mọi app
  Flutter đã dùng `tsumind_ui`. Đo 01/12/2026 trên nhánh mặc định: chỉ còn `qulythuchi` và `sound-db` phụ thuộc, cả hai ở
  `tsudev_ui` `ref: v0.4.0` (tsuscan, app-la-ban, lotus-share không phụ thuộc).

## 1. Việc cần làm

1. `apps/app/pubspec.yaml`: đổi khối phụ thuộc sang
   ```yaml
   tsumind_ui:
     git:
       url: https://github.com/tsumind-org/tsumind-ui-flutter.git
       ref: v0.12.0
   ```
   và `import 'package:tsudev_ui/...'` ⇒ `package:tsumind_ui/...`.
2. Xử lý thay đổi phá vỡ từ 0.4.0 (đọc `CHANGELOG.md` của thư viện, mục 0.5.0 → 0.12.0), đáng chú ý:
   - 0.9.0: bỏ Q3 + `ProNotice` (nguyên văn PRODUCT_POLICY 7.5/7.6 v2.0.0).
   - 0.10.0: tên gói `tsumind_ui`, `TsuMindEndpoints` (URL máy chủ gom một chỗ; `--dart-define=TSU_DOMAIN`).
   - 0.11.0: `TsuAccountTile` (mục Tài khoản thụ động) thay nhắc đăng nhập tự hiện `TsuSignInReminder`/`SignInReminderPolicy`
     (ngừng dùng); gọi `removeLegacyLocalKeys` một lần để xoá khoá `tsu.signin_reminder.*`.
   - 0.12.0: chữ hợp đồng TsuMIND, `TsuXdLink.hosts` (QR nhận hai tiền tố).
3. Cổng: `flutter analyze --fatal-infos`, `flutter test` (golden nếu có), CI xanh; ghi CHANGELOG + STATE của repo.
4. Xong ⇒ ghi mục 2 và báo phiên `tsumind-ui-flutter` (ghi vào `tsumind-ui-flutter/logs/handover/20261201-BG1_*` mục 5
   hoặc nhắn phiên đang giữ repo đó).

## 2. Kết quả (phiên repo `sound-db` điền)

- 01/12/2026 - phiên sound-db (UIF2): `apps/app/pubspec.yaml` ⇒ `tsumind_ui` `ref: v0.12.0`
  (`tsumind-org/tsumind-ui-flutter`), mọi import ⇒ `package:tsumind_ui/tsumind_ui.dart`; không còn `tsudev_ui`.
- Thay đổi phá vỡ đã xử lý:
  - 0.9.0: gỡ `ProNoticeController`/`maybeShowProNotice` (lời mời Pro tự hiện, cũng trái PRODUCT_POLICY 3.8); giữ nhắc
    gia hạn 7.6. `proWebUrl` đã gỡ ⇒ `proBuyUrl`/`donateUrl` dựng từ `TsuMindEndpoints.domain` (mặc định vẫn tsudev.com).
  - 0.11.0 (LG4 phần app): bỏ `SignInPage`/`TsuSignInScreen` (màn chọn lối vào); Cài đặt › Tài khoản khi chưa đăng nhập
    dùng `TsuAccountTile` (Đăng nhập trên trình duyệt / Mở trang tài khoản / Vì sao nên đăng nhập?) + ô "Quét để đăng
    nhập" (điện thoại, chỉ khi bấm). Hành động ở `lib/features/account/account_actions.dart`. `ProService.load()` gọi
    `removeLegacyLocalKeys` mỗi lần khởi động (test mới trong `test/pro_test.dart`). Phần đã đăng nhập giữ nguyên
    (huy hiệu Pro, đồng bộ, đăng xuất).
  - 0.12.0: chữ QR theo hợp đồng mới ("Mã QR này không phải của TsuMIND.", vi + en); lời báo camera trỏ nút "Đăng nhập
    trên trình duyệt". Bộ quét vẫn dùng `TsuXdLink.parse` (nhận hai tiền tố).
- Cổng: `flutter analyze --fatal-infos` sạch; `flutter test` 80/80 đạt (Flutter 3.47.9). Không có golden trong app.
- Chưa làm (ngoài phạm vi UIF2): đổi chữ/URL `tsudev.com` còn lại trong app (TM7/TMD1), dòng "Xoá tài khoản" cho người
  đã đăng nhập theo AUTH 2.1 (xét ở phiếu LG4 khi làm phần đã đăng nhập).
- PR #75 tự merge theo ADR-0002 (mọi check xanh, `CLEAN`), main `a66d556`; đã nhắn phiên `tsudev-ui-flutter-4c` (bước 4).
