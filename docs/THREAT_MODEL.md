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

## Cảnh báo Scorecard đã dismiss có lý do (11/12/2026, Phase P1)

Scorecard là chỉ báo quy trình, không phải lỗ hổng mã. Ba mục dưới đây không sửa được bằng mã và KHÔNG nới ruleset; xét lại ngày **11/03/2027**
hoặc khi đổi mô hình duyệt.

| Kiểm tra | Vì sao còn thấp | Biện pháp bù |
| --- | --- | --- |
| `Maintained` | Điểm tính theo tuổi repo (chưa đủ 90 ngày kể từ lần tạo/chuyển org) và số lần commit; tự tăng theo thời gian | Commit hằng ngày, Dependabot + `gh-ra-quet.sh` định kỳ |
| `CodeReview` | Chủ dự án là người duy nhất ghi; Scorecard không đếm Approve của tài khoản người duyệt trên máy (ADR-0005) | Mọi thay đổi vào `main` qua PR + check bắt buộc; PR duyệt bằng `duyet-pr.py` (đọc toàn diff, làn C có rà độc lập của subagent opus cho tệp nhạy cảm) |
| `BranchProtection` | Scorecard dùng token không có quyền admin nên không đọc được ruleset; ruleset thật bắt buộc PR, check, chặn force-push và xoá `main` | Ruleset ADR-0011 (đối chiếu bằng `.standards/scripts/gh-ra-quet.sh`) |

`Vulnerabilities` tự hết khi `npm audit` và `cargo audit` về 0 (đã đạt ở P1). `Fuzzing` (mức trung bình) theo kế hoạch Phase huy hiệu C2.

## Phụ thuộc có cảnh báo cargo/npm (11/12/2026, Phase P1)

Không còn lỗ hổng mở: `serde_json` 1.0.157, `serde*` 1.0.230 (bản cũ bị yanked), `ws` 8.23.2 và `css-what` 8.1.0 qua `overrides` ở
`package.json` (phụ thuộc gián tiếp của miniflare/svgo, chỉ chạy lúc dựng/thử, không vào Worker). Gỡ override khi chuỗi cha tự nâng.
