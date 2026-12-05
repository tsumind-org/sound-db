# THREAT_MODEL - Sound Db

Mô hình mối đe doạ rút gọn (SECURITY_BASELINE). Dữ liệu cao nhất D2: tài khoản (máy chủ) + số đo cá nhân (chỉ trên thiết bị, ADR-0009); không âm thanh, không
vị trí. Chi tiết từng quyết định ở `docs/adr/`.

| Tài sản / luồng | Đe doạ | Chặn | Nơi |
| --- | --- | --- | --- |
| Đăng nhập OIDC qua máy chủ (RP) - chỉ còn ở web (app gỡ ở S8) | Đánh cắp mã/token, CSRF đăng nhập | PKCE S256 hai chặng, state + binder cookie, redirect cố định, refresh token xoay vòng + phát hiện dùng lại | ADR-0003, ADR-0010 |
| API ghi bằng cookie (web) | CSRF | `Origin` đúng gốc + header `X-Sdb-Csrf` | `auth/middleware.ts` |
| Quyền lợi TsuMIND Pro (huy hiệu + chủ đề) | Giả `.tsulic`, ghim nhầm khoá mẫu, tệp/QR độc hại, giả biên nhận cửa hàng, app bị sửa | Ed25519 kiểm ngoại tuyến mỗi lần đọc (`tsumind_ui`, chặn khoá bậc nhỏ + `S` ≥ bậc nhóm), test cấm khoá mẫu `vectors.json`, chuỗi ≤ 4 KB, không tự đọc clipboard; Play Billing chỉ đọc trạng thái. Pro không mở chức năng nên giả Pro/app bị sửa chỉ đổi huy hiệu. Không còn máy chủ quyền lợi, không khoá RP | ADR-0010 |
| Dữ liệu đo | Rò lên mạng | App không còn mã đẩy dữ liệu, máy chủ không còn API/bảng nhận (test `account.test.ts`: route cũ 404, bảng `records` không còn); chế độ ngoại tuyến chặn mọi kết nối | ADR-0009 |
| Đồng bộ Lịch sử qua Tsu Link (mạng nội bộ) | Máy lạ/MITM đọc hoặc chèn phiên đo, nghe lén Wi-Fi, bản ghi độc hại từ máy đã ghép, kho đồng bộ bị đọc trên máy, cổng mở thường trực, kho chung giữ bản cũ đè bản mới | Toàn bộ giao thức/mật mã là `tsulink` (L7): ghép đôi QR/so 6 số, mTLS 1.3 ghim vân tay, chỉ địa chỉ nội bộ (L1), từ chối máy chưa ghép (L2); kho `openEncrypted` (khoá 32 byte + danh tính ECDSA trong kho bí mật hệ điều hành); cổng chỉ mở khi màn hiện, 10 phút không thao tác thì đóng (L4), `MulticastLock` chỉ giữ khi màn mở; bản nhận được kiểm khuôn/kiểu/độ dài, sai thì bỏ qua; quyền GHI theo thiết bị (chỉ đọc); vòng sửa theo `updated_at`; xoá dữ liệu cục bộ xoá luôn kho + danh tính | ADR-0011 |
| Trang máy đo `/do/` | XSS, WASM bị chặn | CSP riêng do Worker đặt, không script nội tuyến | AGENTS.md B.5 |
