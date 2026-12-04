# PHIẾU - TL8: nâng `tsulink` từ commit `f245a3b` lên thẻ `v0.8.0`

- **Mã phiếu**: 20261202-TL8 - **Từ**: phiên repo `tsulink` (agent-tsulink, 02/12/2026) - **Đến**: phiên repo `sound-db`
- **Trạng thái**: ĐÓNG - **Gốc**: tsulink PR #18 (TM7, merge `0393e21`), thẻ `v0.7.0` = `f245a3b`, `v0.8.0` = `0393e21`

## 1. Việc cần làm

`apps/app/pubspec.yaml` (dòng ~65-69) đang ghim `ref: f245a3b9333d09a0efef6d9619f097340139e4ac` kèm ghi chú "đổi sang v0.7.0 khi có thẻ".

- Thẻ `v0.7.0` đã có và trỏ đúng `f245a3b` - đổi được ngay nếu chỉ cần thẻ thay commit.
- Khuyên dùng `v0.8.0` (`0393e21e9c7ca4ac220e2bc549e5983f35ddf7bb`): chỉ đổi tên thương hiệu TsuDEV → TsuMIND (.NET namespace,
  namespace Android plugin `com.tsumind.tsulink`, podspec). API Dart **không đổi** - không phải sửa mã Dart; `flutter_rust_bridge`
  vẫn `2.13.0`. Ghim theo SHA kèm chú thích thẻ (thẻ có thể bị dời, SHA thì không):
  `ref: 0393e21e9c7ca4ac220e2bc549e5983f35ddf7bb  # v0.8.0`
- Sau đó `flutter pub get` (cập nhật `pubspec.lock`), dựng + test app như thường lệ (cargokit dựng lại `.so`).

## 2. Sắp có

tsulink PR #20 vá RUSTSEC-2026-0620 (`curve25519-dalek` 5.1.0, phụ thuộc mật mã `.tsubak`). Nếu sound-db chờ được thì ghim
commit merge của #20 (phiên tsulink sẽ ghi SHA vào mục 3) thay vì `v0.8.0`.

## 3. Kết quả

- 02/12/2026 (phiên tsulink): #20 đã merge = `c694da69830ed292d189e054e5257c6a3a2709b8` (v0.8.0 + vá RUSTSEC-2026-0620, API Dart không
  đổi). Khuyên ghim SHA này: `ref: c694da69830ed292d189e054e5257c6a3a2709b8  # v0.8.0 + RUSTSEC-2026-0620`. Thẻ `v0.8.1` sẽ gắn ở
  lần phát hành kế của tsulink.
- 04/12/2026 (phiên sound-db-65): ghim `3bfd5c5031c67fc3ab63987a2a831876fb14225c  # v0.11.0` (mới hơn c694da6, gồm vá RUSTSEC-2026-0620).
  Thêm nhánh `TsubakSourceChanged`/`TsubakCancelled` (0.9.0) vào switch lỗi. CI PR #88 xanh: 110 test + 4 test `.tsubak` qua thư viện thật + vector chuẩn.
  Gộp vào main qua PR #88 (S4). ĐÓNG.
