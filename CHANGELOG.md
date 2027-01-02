# Nhật ký thay đổi

Theo `.standards/docs/VERSIONING.md` mục 3. Ngày dạng DD/MM/YYYY.

## [Chưa phát hành]

### Thay đổi
- Đổi cách viết tên từ "Sound Db" thành "Sound dB" ở app, website và bộ cài, đúng ký hiệu đơn vị đề-xi-ben. Mã gói, tên tệp cài và dữ liệu
  trên máy không đổi.
- Bộ cài Windows gọn hơn: bấm tối đa 3 lần, có ảnh TsuMIND, điều khoản dẫn bằng địa chỉ thay cho một màn riêng.
- Hộp thoại, menu, nút nổi và thông báo phẳng hoàn toàn: bỏ bóng đổ, tách khỏi nền bằng đường viền mảnh.

## [26.12.3102] - 31/12/2026

### Thay đổi
- Không đổi gì ở app. Sửa quy trình phát hành: bộ cài Windows của 26.12.3101 không dựng được vì Git Bash đổi sai đối số của Inno Setup, nên phát hành lại với số bản này.

## [26.12.3101] - 31/12/2026

### Thay đổi
- App khoá chức năng khi có bản mới, chỉ còn hai nút "Cập nhật ngay" và "Xuất dữ liệu" (HD-0261). Không có mạng thì dùng bình thường.
  Đang đo, đang phát âm hay đang đồng bộ mà app khoá thì dừng ngay, nhả micro.
- Liên kết ra website hỏi xác nhận trước khi mở. Nâng `tsumind_ui` lên v2.1.1, `tsulink` lên v0.13.1.
- Website: bỏ trang Đăng nhập và Tài khoản; Sound Db không còn tài khoản ở bất kỳ đâu (ADR-0013). Dữ liệu của tài khoản cũ đã xoá khỏi máy chủ.
- Website: nút Tải về tải thẳng tệp cài từ sound.tsumind.com; góp ý và báo lỗ hổng qua email. Trang không còn dẫn tới GitHub.

### Bỏ
- App: bỏ công tắc "Chế độ ngoại tuyến hoàn toàn" vì nó không chặn kết nối nào. App chỉ ra internet để kiểm có bản mới; không có mạng vẫn
  đo bình thường.
- App và website: bỏ hẳn gói TsuMIND Pro (giấy phép, thanh toán cửa hàng, huy hiệu, chủ đề màu Pro, nhắc gia hạn) và nút góp tiền. Mọi chức
  năng vẫn miễn phí như trước; dữ liệu đo không đổi (ADR-0012).

## [26.12.1101] - 11/12/2026

### Bảo mật
- Android: đổi khoá ký APK sang khoá mới (RSA 4096, vân tay SHA-256 `7D:71:DF:11:...:60:7C`) vì khoá cũ nằm trên máy trước 29/11/2026 nên coi như đã lộ
  (phiếu XK-0007). Android KHÔNG cài đè được lên bản ký bằng khoá cũ: **gỡ bản cũ rồi cài lại**. Gỡ app xoá dữ liệu trong máy -
  trước khi gỡ, dùng **Cài đặt › Sao lưu và chuyển máy › Xuất** ra tệp `.tsubak`, sau khi cài lại chọn **Nhập**. Windows không đổi.

### Thêm
- App: **Cài đặt › Sao lưu và chuyển máy** - Xuất dữ liệu ra tệp `.tsubak` (Lịch sử đo + hồ sơ hiệu chuẩn, kèm JSON và
  CSV mở được bằng bảng tính) và Nhập từ tệp `.tsubak` (gộp theo bản mới hơn). Mã hoá bằng mật khẩu bật sẵn (ít nhất
  10 ký tự); miễn phí, không cần đăng nhập, không qua mạng. Mật mã dùng thư viện `tsulink` 0.7.0 (LOCAL_SYNC.md mục 9).
- App: **TsuMIND Pro không cần tài khoản** - nhập giấy phép `.tsulic` (chọn tệp, dán mã, quét QR), kiểm chữ ký ngay trên
  máy; bản Google Play đọc gói Pro từ cửa hàng. Công tắc hiện/ẩn huy hiệu ở Cài đặt › TsuMIND Pro.

### Thay đổi
- App: bỏ đăng nhập (nút đăng nhập, quét QR đăng nhập, đăng xuất); token cũ trong kho bí mật được xoá ở lần mở đầu. Mục
  "Xóa dữ liệu trên máy này" chuyển xuống phần Sao lưu.
- Máy chủ: bỏ kiểm quyền lợi Pro qua tsumind.com (`/api/v1/me/entitlements`, trường `pro` của `/api/v1/me`) và bảng đệm
  quyền lợi; trang Tài khoản trên web không còn hiện trạng thái Pro.
- Android: thư viện gốc trong APK được nén (APK arm64 nhỏ đi khoảng 10 MB; máy giải nén lúc cài).

### Added (en)
- App: **Settings › Backup and transfer** - export to a `.tsubak` file (measurement history + calibration profiles,
  with JSON and spreadsheet-ready CSV) and import from a `.tsubak` file (newer copy of each record wins). Password
  encryption is on by default (at least 10 characters); free, no sign-in, no network.
- App: **TsuMIND Pro without an account** - import a `.tsulic` license (file, paste, QR), verified on the device; the
  Google Play build reads Pro from the store. Badge show/hide switch in Settings › TsuMIND Pro.

### Changed (en)
- App: sign-in removed; old tokens in the system keychain are deleted on first launch.

- iOS chờ tài khoản Apple Developer.

## 26.12.0101 - 01/12/2026

### Thay đổi
- App: mục Tài khoản trong Cài đặt thành mục thụ động "Chưa đăng nhập" với nút **Đăng nhập trên trình duyệt**, **Mở
  trang tài khoản** và "Vì sao nên đăng nhập?"; bỏ màn chọn lối vào riêng; "Quét để đăng nhập" nằm ngay trong mục này
  (điện thoại). Không còn thông báo Pro tự hiện; khởi động xoá khoá nhắc cũ. Thư viện giao diện `tsudev_ui` 0.4.0 ⇒
  `tsumind_ui` 0.12.0 (phiếu UIF2, LG4).
- App: lịch sử đo và hiệu chuẩn **chỉ lưu trên thiết bị**, không còn đồng bộ lên đám mây (bỏ "Đồng bộ ngay", "Tự đồng
  bộ"). Màn **TsuMIND Pro** viết lại: Pro là gói tự nguyện để ủng hộ tác giả, quyền lợi là huy hiệu Pro; câu định vị,
  điều khoản và ô xác nhận phải tự đánh dấu trước khi mua (ADR-0009, phiếu PRO3 + SYN1).
- Máy chủ + website (ADR-0009): dữ liệu đo chỉ ở trên thiết bị. Bỏ API nhận/đọc phiên đo (`/api/v1/sessions*`,
  `/api/v1/sync`) và bảng `records` (migration 0004 xoá dữ liệu thử nghiệm); trang Tài khoản chỉ còn hồ sơ, huy hiệu
  TsuMIND Pro, thiết bị, hoạt động, tải dữ liệu tài khoản, xoá tài khoản. Trang Bảo mật liệt kê đúng dữ liệu máy
  chủ giữ và quyền của chủ thể dữ liệu (Luật 91/2025/QH15).
- App: **Chủ đề màu** ở Cài đặt › Giao diện - 5 chủ đề của TsuMIND Pro (quyền lợi Q2, chỉ đổi nền và màu nhấn; màu
  ngưỡng mức đo giữ nguyên). Chưa có Pro vẫn xem được mẫu màu, "Mặc định" luôn miễn phí; bật tương phản cao của hệ
  điều hành thì dùng bảng mặc định.

### Changed (en)
- App: the Account entry in Settings is now passive ("Not signed in") with **Sign in with browser**, **Open account
  page** and "Why sign in?"; the separate sign-in chooser screen is gone; "Scan to sign in" sits in this entry (phones).
  No more self-shown Pro notice; old reminder keys are cleared at startup. UI library `tsudev_ui` 0.4.0 ⇒ `tsumind_ui`
  0.12.0.
- App: measurement history and calibration now **stay on the device**; cloud sync is removed ("Sync now", "Sync
  automatically" are gone). The **TsuMIND Pro** screen is rewritten: Pro is an optional plan to support the author,
  its benefit is the Pro badge; the positioning text, terms and an unticked confirmation box come before buying.
- Server + website (ADR-0009): measurement data stays on the device only. The upload/read API for sessions and the
  `records` table are removed (migration 0004 drops test data); the Account page now shows profile, TsuMIND Pro
  badge, devices, activity, account-data download and account deletion. The Privacy page lists exactly what the server
  keeps and your rights as a data subject.
- App: **Colour theme** in Settings › Appearance - 5 TsuMIND Pro themes (benefit Q2; only backgrounds and accent
  change, level-threshold colours stay). Without Pro you can still preview them and "Default" is always free; the OS
  high-contrast setting uses the default palette.

## 26.11.2501 - 25/11/2026

### Thay đổi
- Đo ở màn Đo mức tốn ít CPU và pin hơn khoảng một nửa (điện thoại thật: ~0,8 lõi ⇒ ~0,35 lõi): phổ tần số chỉ tính đủ
  nhịp khi trang Phân tích đang mở, màn Đo mức chỉ vẽ lại phần có số đổi, số đo cập nhật 10 lần/giây (QA-11).
- Website: trang Bảo mật và bằng chứng tin cậy `/security/` - báo lỗ hổng qua security@tsudev.com, kết quả SSL Labs,
  Mozilla Observatory, OpenSSF kèm liên kết kiểm chứng và ngày đo.

### Changed (en)
- Measuring on the Meter screen uses about half the CPU and battery (real phone: ~0.8 core ⇒ ~0.35 core): the frequency
  spectrum is computed at full rate only while Analysis is open, the Meter screen redraws only what changed, readings
  refresh 10 times per second (QA-11).
- Website: new Security and trust evidence page `/en/security/` - report vulnerabilities to security@tsudev.com, SSL Labs,
  Mozilla Observatory and OpenSSF results with verification links and dates.

## 26.11.2401 - 24/11/2026

### Mới
- Lịch sử (app + web): tìm theo nhãn/ghi chú không cần gõ dấu ("duong giai" khớp "đường giai") và lọc theo khoảng
  thời gian (7 ngày qua, 1 tháng qua, 1 năm qua, tuỳ chọn).
- Đăng nhập bằng mã QR: ở màn Đăng nhập chọn "Quét để đăng nhập", quét mã hiện ở tsudev.com trên máy tính đã đăng nhập
  (Android cần Google Play Services; luôn có nút đăng nhập thường). Màn đăng nhập thống nhất với hệ TsuDEV.

### Sửa
- Lịch sử tự cập nhật ngay sau khi lưu phiên đo, không cần bấm Tải lại (QA-07).
- Chữ cỡ lớn (200 %) + bàn phím mở: kết quả tìm Lịch sử vẫn hiện và cuộn được, chân bảng không tràn (QA-08).
- Máy phát tín hiệu dừng hẳn khi app ra nền (an toàn thính giác) và nút hiển thị đúng trạng thái khi quay lại (QA-09).
- Khi quyền micro bị từ chối vĩnh viễn, thông báo lỗi có nút "Mở cài đặt" tới trang quyền của app (Android) (QA-10).
- Biểu tượng thanh điều hướng đủ tương phản (4,45:1 giao diện Sáng, 6,21:1 Tối; trước đó ~1,2:1).

### Thay đổi
- Logo vector mới (xoá nền), biểu tượng app dựng lại từ vector - nét hơn ở mọi cỡ; dấu hiệu TsuDEV trước liên kết
  tsudev.com.

## 26.11.2302 - 23/11/2026

### Sửa
- Bấm "Tiếp tục" sau "Tạm dừng" không còn xoá phiên đang đo (đồ thị 2 phút, LAeq, Max/Min, giờ bắt đầu) (QA-03).
- Màn Đo mức và Phân tích chỉ vẽ lại khi có số liệu mới (20 lần/giây thay vì ~80): mượt hơn, đỡ tốn pin; phân tích
  phổ không còn chạy chen trong lúc vẽ khung hình (QA-04).
- Trình đọc màn hình (TalkBack/VoiceOver) không còn đọc dồn từng con số khi đang đo; chỉ thông báo khi mức âm chuyển
  vùng an toàn / cần lưu ý / nguy hại, chạm mặt đồng hồ để nghe số hiện tại (QA-05).

## 26.11.2301 - 23/11/2026

### Sửa
- Lịch sử trống trên một số điện thoại Android (SQLite của máy không có JSON1) dù đã báo "Đã lưu"; nay xếp theo cột
  thời gian riêng, nâng cấp dữ liệu cũ tự động, và báo lỗi rõ ràng thay vì màn trống (QA-01).
- Dải 1/3 octave bắt đầu đúng ở 10 Hz: hết nhãn trục "10 10 10 10" và cảnh báo "phủ 0,0 bin FFT" (QA-02).

### Thay đổi
- Bản sắc riêng của Sound Db (tsudev-standards v5.0.0): màu nhấn xanh vàng chanh, font tiêu đề Space Grotesk trên
  web, mặt đồng hồ mức âm ở màn Đo mức và trang chủ, hoạ tiết sóng âm.
- Tệp phát hành có thêm tên chuẩn `{os}-{arch}` (`sound-db_26.11.2301_windows-x64.zip`, `_android-arm64.apk`...) và
  `SHA256SUMS.txt`; tên cũ vẫn phát hành song song trong giai đoạn chuyển tiếp.

### Thêm
- `CONTRIBUTING.md` (tiếng Anh), tóm tắt tiếng Anh ở README/SECURITY, hồ sơ OpenSSF Best Practices
  (`docs/best-practices.*`) và fuzz test cho lõi DSP (`packages/dsp-core/tests/fuzz.rs`).

## 26.11.1705 - 17/11/2026

### Thêm
- Android: APK ký số cho arm64 và x86_64 (Android 7.0 trở lên), kèm SHA-256 và chứng thực nguồn gốc.

## 26.11.1704 - 17/11/2026

(26.11.1703 không phát hành: bản dựng Linux hỏng ở bước cài công cụ.)

### Sửa
- Bản Linux chạy được trên Debian 12 và Ubuntu 22.04 (trước đây báo thiếu `GLIBC_2.38` vì dựng trên Ubuntu 24.04).

## 26.11.1702 - 17/11/2026

### Sửa
- Trang Lịch sử không hiện phiên đo nào trên máy dùng SQLite mới (truy vấn sắp xếp sai cú pháp).
- Nhãn tần số dưới phổ đồ và chân bảng phân trang bị tràn trên màn hình điện thoại.
- Đăng nhập không còn dùng khung web nhúng: điện thoại mở trình duyệt hệ thống, máy tính dùng vòng lặp 127.0.0.1.

### Thêm
- iOS: phiên âm thanh chế độ đo lường (tắt tự động tăng âm, khử ồn của hệ thống).
- Biểu tượng ứng dụng trong gói Linux; cài bằng lệnh qua Scoop (`scoop install tsudev/tsudev-sound-db`) và
  Homebrew (`brew install tsudev-org/tap/tsudev-sound-db`).

## 26.11.1701 - 17/11/2026

Bản phát hành đầu: Windows, macOS, Linux trên GitHub Releases; website và máy đo trên trình duyệt tại
sounddb.tsudev.com.

### Thêm
- Lõi DSP Rust `sounddb-dsp`: trọng số A/C/Z (IEC 61672-1, lệch < 0,05 dB tới 12,5 kHz), F/S/I, Leq, Lmax/Lmin,
  Lpeak, LAFn, SEL, liều NIOSH/OSHA, FFT 5 cửa sổ, tần số trội trọng tâm công suất, dải 1/1 và 1/3 octave
  (IEC 61260-1), cao độ McLeod, bộ phát tín hiệu, lớp vỏ WebAssembly.
- Bản Dart của lõi DSP, khớp vector đối chiếu do bản Rust sinh ra.
- App Flutter (Android, iOS, Windows, macOS, Linux): đo mức, phổ, phổ đồ, octave, cao độ, phát tín hiệu,
  hiệu chuẩn, lịch sử phân trang, xuất CSV/JSON, đăng nhập tsudev, đồng bộ, chế độ ngoại tuyến hoàn toàn.
- Máy chủ Cloudflare Workers + D1: đăng nhập qua tsudev.com, token app xoay vòng, đồng bộ, xuất/xóa dữ liệu.
- Website sounddb.tsudev.com: giới thiệu, máy đo trên trình duyệt, bảng điều khiển tài khoản.
