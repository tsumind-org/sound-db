# THREAT_MODEL - Sound Db

Mô hình mối đe doạ rút gọn (SECURITY_BASELINE). Dữ liệu cao nhất D2: tài khoản (máy chủ) + số đo cá nhân (chỉ trên thiết bị, ADR-0009); không âm thanh, không
vị trí. Chi tiết từng quyết định ở `docs/adr/`.

| Tài sản / luồng | Đe doạ | Chặn | Nơi |
| --- | --- | --- | --- |
| Đăng nhập OIDC qua máy chủ (RP) | Đánh cắp mã/token, CSRF đăng nhập | PKCE S256 hai chặng, state + binder cookie, redirect cố định, refresh token xoay vòng + phát hiện dùng lại | ADR-0003 |
| API ghi bằng cookie (web) | CSRF | `Origin` đúng gốc + header `X-Sdb-Csrf` | `auth/middleware.ts` |
| Quyền lợi TsuMIND Pro (chỉ huy hiệu) | Giả Pro, lộ khoá RP, dội tsudev.com | JWS kiểm đủ ở app, đệm + giới hạn tần suất; Pro không mở chức năng nên giả Pro chỉ đổi huy hiệu | ADR-0009 |
| Dữ liệu đo | Rò lên mạng | App không còn mã đẩy dữ liệu, máy chủ không còn API/bảng nhận (test `account.test.ts`: route cũ 404, bảng `records` không còn); chế độ ngoại tuyến chặn mọi kết nối | ADR-0009 |
| Trang máy đo `/do/` | XSS, WASM bị chặn | CSP riêng do Worker đặt, không script nội tuyến | AGENTS.md B.5 |
