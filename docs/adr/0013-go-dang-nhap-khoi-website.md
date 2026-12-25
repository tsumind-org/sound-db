# ADR-0013: Gỡ đăng nhập khỏi website và máy chủ

- **Trạng thái**: ĐÃ CHẤP NHẬN (25/12/2026) - thay ADR-0003
- **Căn cứ**: ADR-0008 bộ quy ước (dữ liệu tuyệt đối ở thiết bị), phiếu NB1R, Phase P4

## Bối cảnh

App bỏ đăng nhập từ ADR-0010 và không gọi máy chủ Sound Db. Website vẫn còn trang Đăng nhập và Tài khoản, máy chủ vẫn còn luồng OIDC, dù
không chức năng nào cần tài khoản.

## Quyết định

- Gỡ trang `/dang-nhap/`, `/bang-dieu-khien/` (vi, en), mọi route `/auth/*`, `/api/v1/me*`, `/api/v1/auth/*`. Hai trang cũ chuyển 301 về trang chủ.
- Worker chỉ còn tệp tĩnh, CSP riêng cho `/do/` và `/api/v1/health`.
- Dữ liệu tài khoản cũ trong D1 không route nào đọc hay ghi. Chủ dự án đồng ý xoá hẳn ngày 25/12/2026: migration `0006` bỏ mọi bảng, gỡ luôn mã
  `cleanup`. Số dòng đo trước khi xoá: 1 tài khoản, 2 thiết bị, 13 token làm mới, 32 yêu cầu đăng nhập, 39 bộ đếm giới hạn, 6 dòng nhật ký.

## Hệ quả

- App bản 26.12.0101 trở về trước còn nút đăng nhập: bấm vào sẽ báo lỗi, đo và Lịch sử vẫn chạy, đăng xuất vẫn xoá phiên trên máy. Bản
  26.12.1101 trở đi không gọi đường nào vừa gỡ.
- Hết bề mặt tấn công đăng nhập: không cookie, không token, không bí mật phiên.
- Sau khi triển khai: gỡ secret `SESSION_SECRET`, `IP_HASH_SALT` của Worker và client OIDC `sounddb` ở website chính.
