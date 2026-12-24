# ADR-0012: Bỏ gói Pro và mọi lối góp tiền

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 24/12/2026
- **Người quyết định**: chủ dự án (ADR-0030 và ADR-0047 của bộ quy ước); áp dụng theo Phase P5 của `docs/PLAN.md`.
- **Thay thế**: phần Pro của ADR-0009 và toàn bộ mục 2.1, 2.2 của ADR-0010.

## 1. Bối cảnh

Bộ quy ước không cho sản phẩm bán gì hay kêu gọi góp tiền. Bảng khoá công khai giấy phép luôn rỗng và cửa hàng chưa có gói nào, nên chưa ai
từng có Pro.

## 2. Quyết định

1. App: gỡ `lib/pro/`, thư viện thanh toán của cửa hàng, nhập giấy phép, huy hiệu, chủ đề màu Pro và nhắc gia hạn. Camera vẫn dùng để ghép đôi.
2. Lần chạy đầu của bản mới xoá khoá cục bộ cũ (`legacyProKeys` trong `lib/legacy_cleanup.dart`).
3. Web: bỏ khối gói Pro, nút mua và nút góp tiền ở trang Tài khoản; máy chủ không đổi hành vi.

## 3. Hệ quả

- Mọi chức năng miễn phí như trước. Ai từng chọn chủ đề màu Pro sẽ về bảng màu mặc định.
- `git grep -iE "tsulic|pro_until|TsuBadge|ProPurchase|billing"` chỉ còn khớp ở `.standards/`, CHANGELOG, ADR cũ, phiếu và nhật ký.
