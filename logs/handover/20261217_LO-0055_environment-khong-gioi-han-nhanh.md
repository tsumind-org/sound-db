# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - environment khong gioi han nhanh

- **Mã phiếu**: LO-0055
- **Từ**: tsumind-standards (phiên kiểm kê CL4) - **Đến**: tsumind-org/sound-db
- **Thời điểm**: 21:36 17/12/2026
- **Trạng thái**: HOÀN THÀNH - 25/12/2026, đối chiếu với mã. `ruleset-mau.py --kiem`: khớp mẫu, không còn tài khoản vượt cổng; phần Environment xong 24/12/2026.
- **Ưu tiên / hạn**: cao
- **AKB**: không

## 1. Bối cảnh

Kiểm kê chỉ đọc Phase CL4 (ADR-0034). Environment `production` (token Cloudflare) và `release` (keystore Android) có `deployment_branch_policy: null`: nhánh nào cũng xin triển khai được, chỉ còn người duyệt chặn (trái ADR-0003). `required_status_checks` chỉ nằm trong ruleset "main-bao-ve", ruleset này cho OrganizationAdmin bỏ qua. Ruleset bắt buộc PR + 1 người duyệt không có bypass nên vẫn giữ, nhưng CI đỏ thì bên có bypass vượt được (trái ADR-0011 mục 2.1).

## 2. Việc / đề xuất cụ thể

- [x] `production`: chỉ cho `main`. `release`: chỉ cho `main` và/hoặc mẫu thẻ phát hành mà workflow đang dùng. Giữ người duyệt.
- [ ] Gỡ `bypass_actors` (OrganizationAdmin) khỏi ruleset "main-bao-ve", hoặc chuyển `required_status_checks` sang ruleset "Bao ve main - bat buoc PR" (0 bypass).
- [ ] Kiểm tên check bắt buộc còn đúng tên job hiện tại trước khi đổi, để không khoá mọi PR.

## 3. Bằng chứng

Đọc `gh api repos/tsumind-org/sound-db/rulesets/<id>` (và branch protection cổ điển) ngày 17/12/2026.

## 4. Bài học rút ra

- Kiểm từng ruleset và từng Environment, không chỉ kiểm "đã có": một ruleset đạt không bù được luật nằm ở ruleset khác có bypass.

## 6. Tiêu chí xong

- Đọc lại bằng đúng API ở mục 3 cho kết quả đã sửa; CI và lượt phát hành/deploy kế tiếp đạt.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `production` chỉ nhận nhánh `main`, `release` chỉ nhận mẫu đã khai; người duyệt giữ nguyên (đọc lại bằng API).
- **Ngày**: 24/12/2026
- **Ghi chú cho phiên gửi**:
