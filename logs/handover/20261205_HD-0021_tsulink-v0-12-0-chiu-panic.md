# PHIẾU HD-0021 - tsulink `v0.12.0`: lỗi nội bộ không còn làm sập app

- **Mã phiếu**: HD-0021 (`HD` hợp đồng dùng chung) - **Từ**: tsulink - **Đến**: sound-db
- **Thời điểm**: 05/12/2026 - **Trạng thái**: ĐÓNG (05/12/2026) - **Ưu tiên**: thấp (nâng ở lần phát hành kế)

## 1. Bối cảnh

tsulink phát hành `v0.12.0` (commit `808c630bda4b9e030b822ba57f94add5b0f0168a`, thẻ có chú thích; Release https://github.com/tsumind-org/tsulink/releases/tag/v0.12.0). sound-db đang ghim SHA `v0.11.0` trong
`apps/app/pubspec.yaml`, chỉ dùng `.tsubak`.

## 2. Việc cho sound-db

- [x] Nâng ghim `ref:` lên SHA của `v0.12.0` (ghi chú `# v0.12.0`); `flutter_rust_bridge` vẫn `2.13.0`. API `.tsubak` Dart không đổi.
- [x] Lợi ích: bản phát hành trước dựng `panic = "abort"` nên lỗi nội bộ Rust làm sập app; từ `v0.12.0` Dart nhận ngoại lệ thay vì sập.
  Sự kiện tiến độ `.tsubak` (`onProgress`) tới Dart đúng thứ tự (trước đây có thể đảo, thanh tiến độ giật lùi).
- [x] Không bắt buộc: kho mã hoá/quyền thiết bị (`LinkNode.openEncrypted`, `setDeviceAccess`) chỉ cần nếu sound-db dùng đồng bộ.

## 3. Bằng chứng

- tsulink `CHANGELOG.md` mục `[0.12.0]`; PR #42, #43, #46. Fuzz dài 6 đích × 1800 giây sạch; CI 13/13 xanh.

## 4. Bài học rút ra

- Ghim SHA (không thẻ) như sound-db đang làm là đúng: thẻ có thể dời, SHA thì không.

## 7. Kết quả (phiên nhận điền)

- 05/12/2026: `apps/app/pubspec.yaml` ghim `ref: 808c630bda4b9e030b822ba57f94add5b0f0168a  # v0.12.0` (đối chiếu `git ls-remote`:
  `refs/tags/v0.12.0^{}` = đúng SHA); `flutter_rust_bridge` giữ `2.13.0` (khớp `bindings/dart/pubspec.yaml` của thẻ).
- Kiểm chứng: `flutter analyze` sạch; `flutter test` 104 đạt; `tsubak_native_test.dart` 4/4 đạt với `libtsulink_dart.so` dựng
  từ đúng SHA v0.12.0. Không đổi mã Dart.
- Chưa dùng `openEncrypted`/`setDeviceAccess`: đồng bộ (Phase S6) vẫn chờ màn chung trong `tsumind_ui`.
