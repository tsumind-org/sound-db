# PHIẾU XOAY KHOÁ - khoá ký Android Sound Db

- **Mã phiếu**: XK-0007
- **Trạng thái**: ĐÓNG (11/12/2026); khoá cũ đã huỷ
- **Từ**: phiên bộ quy ước (phiếu cha XK3) - **Đến**: phiên `sound-db` - **Thời điểm**: 10/12/2026
- **Mức độ**: Cao - **Hạn**: phát hành trước 26/12/2026 (trước lần nộp Google Play đầu tiên)
- **Căn cứ**: chủ dự án ủy quyền trực tiếp 10/12/2026 "tạo khoá Android mới cho Sound Db trước 26/12". Ủy quyền chỉ cho khoá này.

> **KHÔNG ghi giá trị bí mật, kể cả một phần, vào phiếu này.**

## 1. Vì sao

Khoá cũ `~/.config/tsudev/android/upload.jks` có trên ổ WSL từ thời máy nhiễm (trước 29/11/2026) ⇒ coi như đã lộ. App chưa lên Google Play, mỗi tệp APK
chỉ vài lượt tải ⇒ đổi lúc này ít ảnh hưởng nhất.

## 2. Đã làm (phiên bộ quy ước, 10/12/2026)

- Khoá mới RSA 4096, PKCS12, alias `upload`: `~/.config/tsumind/khoa-ky/sound-db-202612/upload.jks` (700/600).
- Biến và mật khẩu: `~/.config/tsumind/sound-db-upload-202612.env` (600), khác thư mục với keystore.
- Vân tay chứng chỉ SHA-256 (công khai):
  `7D:71:DF:11:FB:D2:CD:A8:54:CA:B6:51:19:40:D6:13:0C:97:3F:5B:A9:CC:13:F5:F1:15:10:71:2E:95:60:7C`
- Ký thử bằng `jarsigner`: vân tay khớp. Sao lưu mã hoá `E:\tsudev-sao-luu\sound-db-khoa-ky-20261210.tar.age`, giải mã thử khớp từng byte.
- 4 secret `ANDROID_*` ở Environment `release` đã thay; `apps/app/android/key.properties` cục bộ đã trỏ khoá mới.
- **Chưa kiểm**: chưa dựng APK thật bằng khoá mới.

## 3. Việc của phiên sound-db

- [x] `docs/DEPLOYMENT.md` mục 4.1: đổi đường dẫn, vân tay; thay câu "KHÔNG BAO GIỜ xoay/tạo khoá mới" bằng: đổi một lần ngày 10/12/2026 vì khoá cũ nghi
      lộ; từ lần nộp Play đầu tiên chỉ đổi theo quyết định của chủ dự án.
- [x] Phát hành bản kế; kiểm `apksigner verify --print-certs` trên CẢ hai APK ra đúng vân tay mục 2 trước khi công bố. Sai ⇒ không công bố.
- [x] Người đã cài APK cũ không cập nhật đè được (Android báo chữ ký không khớp): ghi chú phát hành + trang tải hướng dẫn **gỡ bản cũ rồi cài lại**. Nêu rõ
      gỡ app sẽ xoá dữ liệu trong máy và cách xuất dữ liệu trước, nếu app có chức năng đó.
- [x] Kiểm luồng cập nhật bắt buộc/một chạm trên Android: bản cũ tải APK mới sẽ cài hỏng ⇒ không được khoá người dùng trong vòng lặp. Xử lý TRƯỚC khi
      nâng bản kê phiên bản cho Android.
- [x] Google Play (sau 26/12, theo PLAN): dùng khoá mới làm khoá tải lên.
- [x] Sau khi bản mới công bố và kiểm đạt: đề nghị chủ dự án huỷ khoá cũ + `~/.config/tsumind/sound-db-upload.env`. Agent không tự xoá khoá ký.

## 4. Kết quả

- 11/12/2026 - phát hành `v26.12.1101` (PR #100, thẻ, rà độc lập opus ĐẠT, duyệt Environment `release`): `apksigner verify --print-certs` trên CẢ hai APK (`android-arm64`, `android-x64`) ra SHA-256 `7d71df11...e95607c` = vân tay mục 2, SHA256SUMS khớp; ghi chú phát hành có hướng dẫn gỡ rồi cài lại + xuất `.tsubak`. App không có cơ chế tự cập nhật APK nên không có vòng lặp cập nhật hỏng. Google Play: dùng khoá mới khi nộp lần đầu (sau 26/12, theo PLAN). 👤 còn lại: huỷ khoá cũ `~/.config/tsudev/android/upload.jks` + `~/.config/tsumind/sound-db-upload.env` (agent không tự xoá khoá ký).
- 10/12/2026 - tạo khoá, sao lưu, đặt CI (mục 2) - đã thu hồi cũ: CHƯA (khoá ký Android không thu hồi được; hết tác dụng khi bản mới thay bản cũ).

Xong thì đổi Trạng thái -> ĐÓNG và nhắn phiên bộ quy ước (dòng D2 của XK3).

11/12/2026 - chủ dự án ủy quyền huỷ khoá Android cũ: đã `shred` keystore cũ và tệp biến đi kèm. Bản sao lưu `age` ngày 02/12 trên ổ E: còn (đã mã hoá). Còn tồn: `docs/DEPLOYMENT.md` mục 4.1, dòng lệnh ký thử vẫn trỏ tên tệp biến cũ (thêm hậu tố `-202612`).
