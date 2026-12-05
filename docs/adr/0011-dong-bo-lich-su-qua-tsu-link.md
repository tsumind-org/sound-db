# ADR-0011: Đồng bộ Lịch sử giữa thiết bị qua Tsu Link (mạng nội bộ)

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 05/12/2026
- **Người quyết định**: agent-sound theo PLAN Phase S6 (ADR-0009: dữ liệu đo chỉ ở thiết bị, chuyển máy bằng `.tsubak` / Tsu Link);
  chuẩn `LOCAL_SYNC.md` mục 4 ("mỗi repo ghi ADR chọn mô hình và quy tắc xung đột").
- **Liên quan**: ADR-0009, ADR-0010; tsulink ADR-0007 (kho mã hoá), ADR-0008 (quyền GHI theo thiết bị); tsumind_ui ADR-0003 (màn chung);
  phiếu HD-0028 (tsumind_ui v0.16.0/v0.17.0 ghim tsulink v0.12.0).

## 1. Bối cảnh

Sound Db bỏ đồng bộ đám mây (ADR-0009). Người dùng có điện thoại + máy tính cần cùng Lịch sử đo. `tsulink` cung cấp kho bản ghi LWW
theo HLC (bảng/khoá/JSON), ghép đôi, mTLS, khám phá; `tsumind_ui` cung cấp màn "Đồng bộ thiết bị" và `LinkNodeController`. App đã có
SQLite riêng (`sessions`, `calibrations`) với `updated_at` (ms UTC), `deleted`, `dirty`, và luật "ghi sau thắng" của nhập `.tsubak`.

## 2. Quyết định

1. **Kho**: một `LinkNode.openEncrypted` (app `sounddb`, `schemaVersion` = khuôn bản ghi trên dây = 1) ở
   `<thư mục hỗ trợ app>/tsulink`. Danh tính (chứng thư + khoá riêng PKCS#8) và khoá kho 32 byte trong kho bí mật hệ điều hành
   (`flutter_secure_storage`: AndroidKeyStore/DPAPI), khoá `sounddb.link.identity`, `sounddb.link.storage_key`. Kho mở lần đầu khi
   người dùng vào màn (khởi động app không nạp thư viện gốc).
2. **Phạm vi**: chỉ phiên đo (bảng `session` của tsulink, khoá = id phiên). Hồ sơ hiệu chuẩn KHÔNG đồng bộ: offset gắn micro của từng
   máy, chép sang máy khác cho số đo sai. (`.tsubak` vẫn mang hồ sơ hiệu chuẩn nhưng không áp offset - ADR-0009.)
3. **Bản ghi trên dây**: `{"v":1,"updated_at":<ms>,"deleted":<bool>,"data":{...}}`; xoá là bia mộ `deleted: true`, `data` rỗng (nội
   dung đã xoá không đi theo). Không dùng `LinkNode.delete` để mốc `updated_at` của lần xoá vẫn đi theo.
4. **Xung đột**: "ghi sau thắng" theo `updated_at` của app (như nhập `.tsubak`); bằng mốc ⇒ giữ bản đang có. Xoá và sửa đồng thời xét
   cùng mốc. Kho tsulink lại chọn theo HLC (thứ tự GHI vào kho), nên bản cũ hơn ghi sau có thể đè bản mới trong kho chung ⇒ **vòng sửa**:
   khi kéo thấy bản ở máy này mới hơn, đánh dấu `dirty`; bộ điều khiển đẩy lại và chạy thêm tối đa một vòng (`maxRounds = 2`); máy
   phục vụ đẩy lại ngay sau khi kéo. Mọi máy hội tụ về cùng bản theo `updated_at`.
5. **Đẩy**: phiên `dirty = 1` (lần đầu: mọi phiên - phiên nhập trước bản này có `dirty = 0`); bỏ qua nếu kho đã có bản cùng/mới hơn;
   sau khi ghi xoá `dirty` chỉ khi `updated_at` không đổi. Nhập `.tsubak` đặt `dirty = 1` để phiên nhập cũng sang máy kia. **Kéo**:
   `changesAfter(số thứ tự đã kéo)` theo trang 500, lưu số thứ tự sau mỗi trang (`kv` `link.pulled_seq`); bản sai khuôn/kiểu, id > 64 ký
   tự, chuỗi > 7200 điểm bị bỏ qua.
6. **Vòng đời** (L4): `open()` giữ `MulticastLock` (Android, quyền `CHANGE_WIFI_MULTICAST_STATE`) + mở cổng + đẩy; `close()` đóng cổng và
   nhả khoá. Quyền GHI theo thiết bị (tsulink ADR-0008) chuyển tiếp từ màn chung; không khai mục "Giới hạn" (một bảng).
7. **Xoá dữ liệu cục bộ** xoá cả kho tsulink và danh tính ⇒ lần đồng bộ sau không kéo lại phiên đã xoá; thiết bị phải ghép đôi lại.

## 3. Hệ quả

- Không thêm máy chủ, không qua internet (E4 - mạng nội bộ). `network-egress.json` khai `local_network: true` ở phiếu NB1R.
- Đồng hồ máy lệch lớn có thể làm bản sửa trên máy chạy chậm thua bản cũ hơn trên máy chạy nhanh; tsulink từ chối phiên khi lệch giờ
  quá ngưỡng (`clockSkew`). Chấp nhận cho dữ liệu đo cá nhân.
- Kiểm thử: `test/history_link_test.dart` (kho giả: lần đẩy đầu, không đẩy ngược, xung đột, xoá + sửa, bản hỏng, phân trang, bộ điều
  khiển) + `test/history_link_native_test.dart` (tsulink thật trong CI: ghép QR, hai chiều, xung đột, xoá lan, không nhân đôi). Thử trên
  hai máy thật (Android + Windows) là việc của Phase S7.
- Chưa có khoá app (PIN) nên màn không đòi mở khoá (LOCAL_SYNC mục 6). iOS/macOS/Linux tạm dừng (ADR-0009 bộ quy ước).
