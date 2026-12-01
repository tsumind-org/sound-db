# ADR-0009: Dữ liệu đo chỉ ở thiết bị, bỏ đồng bộ đám mây; TsuMIND Pro là gói tự nguyện chỉ gồm Q1 + Q2

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 01/12/2026
- **Người quyết định**: chủ dự án (25/11/2026, phiếu điều phối `20261125-SYN1` + `20261125-PRO3`; nhắc lại 01/12/2026 trong
  phiên sound-db: "Pro không bắt buộc, chọn để tài khoản có chữ Pro và giao diện chuyên nghiệp hơn, 490.000 ₫/năm, màn
  mua nói rõ là tự nguyện đóng góp cho dự án và tác giả"). Agent-sound ghi lại phần áp dụng cho repo này.
- **Thay thế**: ADR-0004 (đồng bộ ghi sau thắng theo `rev`), ADR-0005 (đồng bộ là Pro, xoá có xác minh), ADR-0006 (đề
  xuất chuyển sang tsusync - không bao giờ được duyệt; tsusync đã lưu trữ 26/11/2026).
- **Chuẩn**: tsumind-standards `PRODUCT_POLICY.md` mục 3.7, 3.8, 7 (v2.0.0+), `LOCAL_SYNC.md`.

## 1. Bối cảnh

Sound Db bán TsuDEV Pro với quyền lợi chính là đẩy bản ghi đo lên `sync-api` (D1) và xem lại ở Bảng điều khiển web
(ADR-0005). Chuẩn v7.0.0 đổi hướng toàn hệ: dữ liệu người dùng **không bao giờ** lên internet (N2), đồng bộ giữa thiết bị
chỉ bằng Tsu Link trong mạng nội bộ (N3), sao lưu bằng tệp `.tsubak` (N5); Pro chỉ còn **Q1 huy hiệu** và **Q2 giao diện
Pro** (3.7.1), mua là tự nguyện (3.7.3), không lời mời tự hiện (3.8). `tsumind_ui` v0.9.0+ đã bỏ `ProBenefit.cloudSync`.
Giữ mô hình cũ thì màn mua dùng chung sẽ khai sai quyền lợi, và app tiếp tục gửi dữ liệu đo ra ngoài trái N2.

## 2. Quyết định

1. **Gỡ đồng bộ đám mây ở mọi tầng**: app bỏ `SyncService` + mọi lệnh gửi bản ghi; máy chủ bỏ `/api/v1/sync/*`,
   `/api/v1/sessions*`, xuất bản ghi từ máy chủ, `pro/purge.ts`; web bỏ phần Lịch sử đám mây của Bảng điều khiển.
   Migration MỚI xoá bảng bản ghi (migration đã áp dụng giữ nguyên, bất biến). Dữ liệu trên D1 production chỉ là thử
   nghiệm (đo 20/11: 1 tài khoản của chủ dự án) ⇒ không cần ân hạn; **xoá trên production chỉ khi chủ dự án xác nhận**
   ở Phase thực hiện.
2. **Đăng nhập giữ lại, chỉ cho 7.7**: định danh, quyền lợi Pro/Ủng hộ (Q1), sản phẩm đã dùng (thiết bị, 90 ngày),
   nhật ký an ninh (≤ 12 tháng), xoá tài khoản tự phục vụ. ADR-0003 (máy chủ Sound Db là RP) và ADR-0008 (QR) không đổi.
3. **TsuMIND Pro trong Sound Db**: lối vào chỉ ở Cài đặt › Tài khoản và Giới thiệu (3.7.2); màn mua là
   `ProPurchaseSheet` của `tsumind_ui` (câu định vị → quyền lợi đang chạy thật → điều khoản 7.5 + liên kết → ô xác nhận
   không chọn sẵn). Quyền lợi truyền vào = chỉ cái **đang chạy thật**: Q1 ngay; Q2 chỉ thêm sau khi bộ chọn chủ đề Pro
   chạy được trong app. Ngoài cửa hàng ⇒ mở `tsudev.com/pro?app=sounddb`; bản Play ⇒ Play Billing (chưa có, giữ thông báo
   "sắp có"), KHÔNG dẫn ra thanh toán web. Ủng hộ ⇒ `tsudev.com/ung-ho?app=sounddb`.
4. **Miễn phí mãi**: mọi tính năng đo/phân tích/chỉnh âm/Lịch sử, Sáng/Tối/Hệ thống, tiếp cận, ngôn ngữ, xuất/nhập ra tệp.
   Mang dữ liệu sang máy khác: `.tsubak` (Phase S4), rồi Tsu Link khi `tsulink` có ràng buộc Flutter (Phase S6).
5. **Website sản phẩm** không tự nhận tiền, không logo Bộ Công Thương (logo chỉ ở tên miền đã được duyệt - tsudev.com,
   việc của repo tsudev, phiếu DK2), không chữ "phi lợi nhuận/non-profit/từ thiện"; README: "Miễn phí, mã nguồn mở;
   TsuMIND Pro là tuỳ chọn để ủng hộ tác giả".

## 3. Hệ quả

- (+) App không gửi một byte dữ liệu đo nào ra ngoài ở mọi gói; bề mặt tấn công máy chủ nhỏ lại (không còn bảng bản ghi,
  không còn API ghi dữ liệu người dùng); bỏ được điểm lệch "bản ghi đồng bộ chưa mã hoá đầu cuối" (AGENTS.md B.4).
- (+) D1 chỉ còn tài khoản/thiết bị/nhật ký ⇒ chi phí không tăng theo số phiên đo.
- (−) Người dùng mất Bảng điều khiển web xem lại phiên đo và đồng bộ tự động hai thiết bị cho tới khi có Tsu Link;
  `.tsubak` là đường thay thế thủ công.
- (−) Pro của Sound Db chỉ còn Q1 (và Q2 sau Phase S5) - đúng ý chủ dự án: Pro là cách ủng hộ, không mở khoá tính năng.
- Kế hoạch thực hiện: `docs/PLAN.md` (Phase S1-S7).
