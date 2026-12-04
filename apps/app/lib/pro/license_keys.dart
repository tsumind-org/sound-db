/// Khoá CÔNG KHAI Ed25519 kiểm `.tsulic` (PRODUCT_POLICY 7.4, ADR-0008 2.4): `kid` (`tsu-lic-<năm>`) → 32 byte.
///
/// Chủ dự án cấp khoá thật (khoá riêng không bao giờ vào repo). `MUST NOT` ghim khoá mẫu của
/// `templates/tsulic/vectors.json` - ai cũng ký được bằng khoá đó. Bảng rỗng ⇒ mọi `.tsulic` bị từ chối (`unknown_key`)
/// và app ở bản miễn phí; bản Play vẫn nhận Pro từ cửa hàng.
///
/// Thêm khoá năm mới: giữ khoá cũ (giấy phép đã cấp vẫn kiểm được), thêm dòng mới.
const Map<String, List<int>> tsuLicensePublicKeys = {
  // 👤 STATE: chờ chủ dự án cấp khoá công khai `tsu-lic-2026` cho `sounddb` (phiếu HD-0013).
};
