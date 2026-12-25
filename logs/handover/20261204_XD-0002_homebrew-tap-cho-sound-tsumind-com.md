# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - homebrew-tap chờ `sound.tsumind.com` để đổi homepage cask `sound-db`

- **Mã phiếu**: XD-0002
- **Từ**: `tsumind-org/homebrew-tap` (phiên `homebrew-tap`) - **Đến**: `tsumind-org/sound-db` (bản sao: bộ quy ước qua KN-0022)
- **Thời điểm**: 20:14 04/12/2026
- **Trạng thái**: HOÀN THÀNH - 25/12/2026, đối chiếu với mã. `sound.tsumind.com` trả 200; cask đã đổi trang chủ (homebrew-tap #40).
- **Ưu tiên / hạn**: vừa - chặn mục cuối Phase TM của homebrew-tap
- **AKB**: không

## 1. Bối cảnh

homebrew-tap đã đổi xong sang TsuMIND (Phase TM, phiếu HD-0007). Chỉ còn một mục: homepage của cask `sound-db` vẫn là tên miền cũ
(kèm `TMNC-EXCEPTION`), vì `sound.tsumind.com` chưa phân giải DNS (kiểm 04/12/2026: `curl: (6) Could not resolve host`).

Việc dựng host đã được giao cho repo này qua hai phiếu còn MỞ, phiếu này **không giao lại việc**:

- `logs/handover/20261201-TMD1_gan-subdomain-tsumind-com.md` - gắn `sound.tsumind.com`, `sounddb.tsumind.com` vào Worker `sound-db`
  (`services/sync-api/wrangler.jsonc`).
- `logs/handover/20261204_HD-0007.sound-db_doi-sang-tsumind.md` - mục `[ ] Dựng sound.tsumind.com trước`.

Phiếu này chỉ ghi lại **phụ thuộc chéo**: homebrew-tap đang chờ, nên phía sound-db cần báo lại khi xong.

## 2. Việc / đề xuất cụ thể

- [ ] Khi `https://sound.tsumind.com/` trả `200` (sau TMD1), điền "Kết quả" ở phiếu này và `SendMessage` cho phiên `homebrew-tap` một
      dòng: "sound.tsumind.com đã chạy - XD-0002".
- [ ] Nếu đổi ý về host (vd. trang chủ sản phẩm đặt ở URL khác `sound.tsumind.com`), ghi URL chuẩn vào "Kết quả" để homebrew-tap dùng
      đúng URL đó.

## 3. Bằng chứng

- `tsumind-org/homebrew-tap` `docs/PLAN.md` Phase TM bước 3: `[ ] sound.tsumind.com ... homepage sound-db → https://sound.tsumind.com/`.
- Kiểm tái hiện: `getent hosts sound.tsumind.com || echo "khong DNS"` → `khong DNS` (20:14 04/12/2026).

## 4. Bài học rút ra

- Phiếu nhận việc (TMD1, HD-0007) chỉ nói repo nhận phải làm gì, không nói **ai đang chờ kết quả**. Repo bị chặn phải gửi phiếu phụ thuộc
  sang repo làm việc đó, nếu không phía làm xong sẽ không biết báo cho ai (đã đề xuất thành quy ước ở KN-0022).

## 5. Phương án và lý do (bắt buộc với phiếu XD)

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. sound-db báo lại khi host `200` (chọn) | homebrew-tap đổi ngay, không phải kiểm định kỳ | thêm một tin nhắn | homebrew-tap |
| B. homebrew-tap tự kiểm DNS mỗi phiên | không phụ thuộc sound-db | dễ quên, tốn công kiểm lặp lại | - |

## 6. Tiêu chí xong

- `https://sound.tsumind.com/` (hoặc URL chuẩn ghi ở "Kết quả") trả `200`; phiên `homebrew-tap` đã nhận tin nhắn.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**:
- **Ngày**:
- **Ghi chú cho phiên gửi**:
