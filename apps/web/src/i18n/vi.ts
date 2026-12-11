// Chuỗi giao diện tiếng Việt của sound.tsumind.com (PRODUCT_POLICY mục 1: không viết cứng trong mã).
// Bản gốc: mọi khoá phải có trong en.ts (kiểu `Dict` bắt buộc). Chuỗi có HTML chỉ là nội dung tĩnh của dự án,
// KHÔNG bao giờ chèn dữ liệu người dùng/máy chủ vào chúng.
import { REPO_URL } from '../lib/site';

export const vi = {
  meta: { ogLocale: 'vi_VN', ten: 'Tiếng Việt' },
  khung: {
    boQua: 'Bỏ qua tới nội dung',
    trangChu: 'Sound Db - Trang chủ',
    menuChinh: 'Chính',
    menu: { do: 'Đo trên web', huongDan: 'Hướng dẫn', baoMat: 'Bảo mật', taiKhoan: 'Tài khoản' },
    maNguon: 'Mã nguồn',
    taiVe: 'Tải về',
    gioiThieu: `Sound Db là máy đo âm thanh của hệ sinh thái TsuDEV, mã nguồn mở theo
      <a href="${REPO_URL}/blob/main/LICENSE" target="_blank" rel="noopener noreferrer">giấy phép Apache 2.0</a>.`,
    heSinhThai: 'Hệ sinh thái TsuDEV',
    dieuKhoan: 'Điều khoản sử dụng',
    riengTu: 'Chính sách riêng tư',
    sanPhamKhac: 'Sản phẩm khác',
    duAn: 'Dự án',
    baoMatRiengTu: 'Bảo mật và quyền riêng tư',
    baoMatTinCay: 'Báo lỗ hổng, bằng chứng tin cậy',
    baoLoi: 'Báo lỗi, góp ý',
    giaoDien: 'Giao diện',
    cheDo: { light: 'Sáng', dark: 'Tối', system: 'Hệ thống' },
    ngonNgu: 'Ngôn ngữ',
  },
  p404: {
    tieuDe: 'Không tìm thấy trang',
    moTa: 'Trang bạn tìm không tồn tại trên Sound Db. Quay về trang chủ hoặc mở máy đo âm thanh trên trình duyệt để bắt đầu đo ngay.',
    veTrangChu: 'Về trang chủ',
  },
  chu: {
    moTa: 'Sound Db: máy đo âm thanh chính xác cho Android, iOS, Windows, macOS, Linux và web. Đo dB, phổ tần số, octave, cao độ, liều tiếng ồn.',
    nhan: 'Một sản phẩm của TsuDEV',
    tieuDe: 'Đo âm thanh <span class="nhan-mau">chính xác</span>, trên mọi thiết bị',
    dan: `Sound Db đo mức âm, phổ tần số, dải octave và cao độ ngay trên thiết bị của bạn. Âm thanh không bao giờ rời
      máy, lịch sử đo chỉ lưu trên thiết bị của bạn. Miễn phí, mã nguồn mở, không quảng cáo.`,
    doNgay: 'Đo ngay trên trình duyệt',
    taiApp: 'Tải ứng dụng',
    tanSoTroi: 'Tần số trội',
    minhHoa: 'Minh hoạ mặt đồng hồ với số đo mẫu - bấm "Đo ngay trên trình duyệt" để đo thật bằng micro của bạn.',
    mau: { laf: 62.4, leq: 58.1, lmax: 71.3, lpeak: 84.0, tanSo: 1.0 },
    boCongCu: 'Bộ công cụ đo đầy đủ',
    boCongCuDan: `Một lõi xử lý tín hiệu viết bằng Rust, chạy giống hệt nhau trên web (WebAssembly) và được kiểm
        khớp từng con số với bản trong ứng dụng.`,
    tinhNang: [
      ['Máy đo mức âm', 'Trọng số A, C, Z và thời gian Nhanh/Chậm/Xung cùng lúc. Leq, Lmax, Lmin, Lpeak, LAF10/50/90, SEL.'],
      ['Phổ tần số FFT', 'FFT tới 32768 điểm trong ứng dụng (8192 trên web), 5 loại cửa sổ, giữ đỉnh, con trỏ đọc tần số. Tần số trội sai số dưới 1% bin.'],
      ['Phổ đồ', 'Thác nước theo thời gian trên trục tần số log, nhận ra tiếng vo ve, tiếng rít, tần số lạ.'],
      ['Dải octave 1/1 và 1/3', 'Dải cơ số 10 theo IEC 61260-1, tên dải danh định từ 16 Hz tới 20 kHz.'],
      ['Cao độ và nốt nhạc', 'Thuật toán McLeod: sai số dưới 1 cent, hiện nốt, lệch cent, chỉnh được A4.'],
      ['Liều tiếp xúc tiếng ồn', 'Tính theo NIOSH (85 dBA, 3 dB) và OSHA (90 dBA, 5 dB), kèm mức trung bình 8 giờ.'],
      ['Bộ phát tín hiệu', 'Sin, vuông, răng cưa, tam giác, ồn trắng, ồn hồng, quét tần số log 20 Hz - 20 kHz.'],
      ['Hiệu chuẩn', 'Theo máy hiệu chuẩn 94/114 dB, theo máy đo chuẩn, hoặc nhập offset; hồ sơ lưu trên thiết bị.'],
      ['Dữ liệu ở lại với bạn', 'Lịch sử đo và hồ sơ hiệu chuẩn chỉ nằm trên thiết bị, không gửi lên máy chủ nào. Mọi tính năng miễn phí.'],
    ] as [string, string][],
    chinhXac: 'Độ chính xác có kiểm chứng',
    chinhXacDan: `Bộ lọc trọng số bám đường chuẩn IEC 61672-1 với sai lệch dưới 0,05 dB tới 12,5 kHz (dung sai
        cấp 1 của chuẩn là ±1 dB trở lên). Trọng số thời gian, phân vị và liều tiếp xúc có bộ test tự động riêng.
        Micro điện thoại không phải micro đo lường: hãy hiệu chuẩn để sai số tổng còn vài phần mười dB.`,
    diemManh: [
      ['Không xử lý ngầm', 'Tắt tự động tăng âm, khử vọng, khử ồn của hệ điều hành; Android dùng nguồn thu chưa xử lý.'],
      ['Mã nguồn mở', 'Ai cũng xem và chạy lại được bộ test độ chính xác. Giấy phép Apache 2.0.'],
      ['Bảo mật mặc định', 'Đăng nhập qua trình duyệt hệ thống với PKCE, token trong kho bí mật của hệ điều hành.'],
    ] as [string, string][],
  },
  do: {
    tieuDe: 'Đo trên trình duyệt',
    moTa: 'Máy đo âm thanh chạy ngay trong trình duyệt: mức dB trọng số A, C, Z, Leq, Lmax, phổ tần số và tần số trội. Âm thanh không rời máy.',
    h1: 'Máy đo âm thanh trên trình duyệt',
    canhBao: `Micro của máy tính và tai nghe khác nhau rất nhiều: kết quả chỉ chính xác sau khi
      <a href="/huong-dan/">hiệu chuẩn</a>. Âm thanh được xử lý ngay trên trình duyệt, không gửi đi đâu.`,
    batDau: 'Bắt đầu đo',
    dung: 'Dừng đo',
    datLai: 'Đặt lại phiên',
    trongSoTanSo: 'Trọng số tần số',
    trongSoThoiGian: 'Trọng số thời gian',
    thoiGian: ['Nhanh', 'Chậm', 'Xung'],
    tanSoTroi: 'Tần số trội',
    thoiLuong: 'Thời lượng',
    pho: 'Phổ tần số trên trục log từ 20 Hz',
    hieuChuan: 'Hiệu chuẩn cho trình duyệt này',
    offsetHien: 'Offset hiện tại: <strong id="offset-hien">-</strong> dB. Mức = 10·log10(trung bình bình phương) + offset.',
    offsetMoi: 'Offset mới (dB)',
    apDung: 'Áp dụng',
    loiQuyen: 'Trình duyệt chưa cho phép dùng micro. Hãy cấp quyền micro cho trang này rồi thử lại.',
    loiKhongMicro: 'Không tìm thấy micro nào.',
    loiKhoiDong: 'Không khởi động được máy đo trên trình duyệt này.',
    loiOffset: 'Offset phải là số trong khoảng 0-200 dB.',
    loiKhongHoTro: 'Trình duyệt này không hỗ trợ đo bằng micro (cần HTTPS và trình duyệt mới).',
  },
  huongDan: {
    tieuDe: 'Hướng dẫn đo',
    moTa: 'Hướng dẫn đo mức âm đúng cách với Sound Db: chọn trọng số A, C, Z, trọng số thời gian, hiệu chuẩn micro và đọc phổ tần số.',
    noiDung: `
    <h2>1. Chọn trọng số</h2>
    <ul>
      <li><strong>A</strong> (dBA): mô phỏng độ nhạy tai người, dùng cho tiếng ồn môi trường và nghề nghiệp.</li>
      <li><strong>C</strong> (dBC): giữ gần như nguyên tần số thấp, dùng cho âm nhạc, máy móc và đỉnh LCpeak.</li>
      <li><strong>Z</strong> (dBZ): không trọng số, để đo kỹ thuật và phân tích phổ.</li>
    </ul>
    <h2>2. Chọn trọng số thời gian</h2>
    <ul>
      <li><strong>Nhanh (F, 125 ms)</strong>: tiếng ồn thay đổi nhanh, mặc định cho phần lớn phép đo.</li>
      <li><strong>Chậm (S, 1 s)</strong>: tiếng ồn ổn định; liều tiếp xúc tính trên mức này.</li>
      <li><strong>Xung (I)</strong>: tiếng đập, tiếng nổ ngắn.</li>
    </ul>
    <h2>3. Hiệu chuẩn</h2>
    <p>Micro mỗi máy khác nhau tới 10 dB. Trước khi dùng số đo cho việc quan trọng:</p>
    <ol>
      <li>Có máy hiệu chuẩn âm (94 dB hoặc 114 dB tại 1 kHz): chọn cách tương ứng trong Cài đặt, đo 10 giây, áp dụng.</li>
      <li>Có máy đo âm chuẩn: đặt hai máy sát nhau trước một nguồn ồn ổn định, đo cùng lúc 10 giây, nhập LAeq của máy chuẩn.</li>
      <li>Biết sẵn offset của máy: nhập tay.</li>
    </ol>
    <p>Hồ sơ hiệu chuẩn lưu trên thiết bị và chỉ đúng cho đúng thiết bị đó.</p>
    <h2>4. Đọc kết quả</h2>
    <ul>
      <li><strong>Leq</strong>: mức năng lượng trung bình của cả phiên, con số dùng để so với quy chuẩn.</li>
      <li><strong>LAF10 / LAF90</strong>: mức bị vượt 10% / 90% thời gian; LAF90 là ồn nền.</li>
      <li><strong>Liều</strong>: 100% là giới hạn tiếp xúc cho một ngày làm việc 8 giờ.</li>
    </ul>
    <h2>5. Giới hạn cần biết</h2>
    <p>Điện thoại không phải máy đo âm cấp 1/cấp 2 được kiểm định. Micro điện thoại thường bão hòa quanh 100-120 dB
      và kém nhạy dưới 50 Hz. Dùng Sound Db để khảo sát, theo dõi và so sánh; với phép đo có giá trị pháp lý, dùng
      thiết bị đã kiểm định.</p>`,
  },
  security: {
    tieuDe: 'Bảo mật và bằng chứng tin cậy',
    moTa: 'Báo lỗ hổng của Sound Db và bằng chứng tin cậy tự kiểm chứng được: OpenSSF, SSL Labs, Mozilla Observatory, chữ ký bản phát hành, kèm ngày đo.',
    h1: 'Bảo mật và bằng chứng tin cậy',
    baoLoHong: 'Báo lỗ hổng',
    baoLoHongDan: 'Phát hiện lỗ hổng? Gửi báo cáo <strong>riêng tư</strong> qua email hoặc GitHub Security Advisories, đừng mở issue công khai. Chúng tôi phản hồi trong vòng <strong>7 ngày</strong>. Chi tiết quy trình: <a href="https://github.com/tsumind-org/sound-db/blob/main/SECURITY.md" target="_blank" rel="noopener noreferrer">SECURITY.md</a>.',
    bangChung: 'Bằng chứng tự kiểm chứng',
    bangChungDan: 'Mỗi dòng trỏ tới trang kết quả do bên thứ ba lưu trữ, bấm để tự kiểm. Điểm ghi đúng số đo vào ngày đo, kể cả khi chưa cao.',
    cot: ['Bằng chứng', 'Kết quả', 'Kiểm chứng', 'Ngày đo'],
    kiemChung: 'Kiểm chứng ↗',
    ten: {
      E1: 'OpenSSF Best Practices',
      E2: 'OpenSSF Scorecard',
      E3: 'Chữ ký bản phát hành',
      E4: 'security.txt',
      E5: 'Qualys SSL Labs',
      E6: 'Mozilla HTTP Observatory',
      E7: 'HSTS preload',
      E8: 'Ký mã Windows (Authenticode)',
      E9: 'Tín nhiệm mạng (NCA)',
      E10: 'Kênh báo lỗ hổng riêng',
    },
    tuKiem: 'Tự kiểm bản tải về',
    tuKiemDan: 'Tải <code>SHA256SUMS.txt</code> cùng thư mục với tệp cài từ <a href="https://github.com/tsumind-org/sound-db/releases/latest" target="_blank" rel="noopener noreferrer">trang phát hành</a>, rồi chạy lệnh dưới. <code>gh attestation verify</code> xác nhận tệp được dựng bởi GitHub Actions từ mã nguồn công khai của repo.',
    banCuDan: 'Bản phát hành trước 30/11/2026 (khi tổ chức GitHub còn tên <code>tsudev-org</code>) mang danh tính ký cũ: thay <code>tsumind-org/sound-db</code> bằng <code>tsudev-org/sound-db</code>.',
    chuaCo: 'Chưa có / không áp dụng',
    thieu: {
      E8: 'chưa có - bản Windows chưa được ký Authenticode; chưa nộp đơn SignPath Foundation (cần chủ dự án điền đơn và xác nhận email). Hiện dùng SHA-256 và chứng thực nguồn gốc ở trên.',
      E9: 'chưa nộp - Sound Db không bán hàng trên website; việc nộp do tsudev.com làm cho cả hệ.',
    },
  },
  baoMat: {
    tieuDe: 'Bảo mật và quyền riêng tư',
    moTa: 'Cách Sound Db bảo vệ dữ liệu: âm thanh không rời thiết bị, đăng nhập TsuDEV bằng PKCE, token mã hóa, tự xóa dữ liệu và báo lỗ hổng.',
    noiDung: `
    <h2>Dữ liệu nào được thu</h2>
    <ul>
      <li><strong>Âm thanh: không.</strong> Âm thanh chỉ được xử lý trong bộ nhớ của thiết bị, không ghi, không gửi đi.</li>
      <li><strong>Khi chưa đăng nhập:</strong> ứng dụng không gửi bất kỳ yêu cầu mạng nào.</li>
      <li><strong>Dữ liệu đo: không gửi đi.</strong> Lịch sử đo và hồ sơ hiệu chuẩn chỉ nằm trên thiết bị, kể cả khi đã
        đăng nhập hay có TsuMIND Pro. Máy chủ Sound Db không có chỗ nào nhận dữ liệu đo.</li>
      <li><strong>Khi đăng nhập (tuỳ chọn):</strong> máy chủ chỉ giữ tên, email, ảnh đại diện từ cổng tài khoản (tới khi bạn
        xoá tài khoản), gói TsuMIND Pro để hiện huy hiệu, tên/nền tảng/lần cuối thấy của thiết bị đã đăng nhập (xoá sau 90
        ngày không dùng) và nhật ký bảo mật như đăng nhập, thu hồi thiết bị (tối đa 12 tháng).</li>
      <li>Không theo dõi quảng cáo, không vị trí, không bán dữ liệu.</li>
    </ul>
    <h2>Đăng nhập</h2>
    <p>Sound Db không giữ mật khẩu. Đăng nhập qua tài khoản TsuDEV (Google, GitHub hoặc email) bằng OpenID Connect với
      PKCE trong trình duyệt hệ thống, không bao giờ qua khung nhúng. Token làm mới nằm trong kho bí mật của hệ điều
      hành, xoay vòng sau mỗi lần dùng; nếu một token đã dùng bị dùng lại, thiết bị đó bị đăng xuất ngay.</p>
    <h2>Quyền của bạn</h2>
    <ul>
      <li>Xem, tải về (JSON), thu hồi thiết bị và xoá tài khoản ở <a href="/bang-dieu-khien/">trang Tài khoản</a> - quyền xem, sửa, xoá, rút đồng ý theo Luật Bảo vệ dữ liệu cá nhân số 91/2025/QH15.</li>
      <li>Bật <em>Chế độ ngoại tuyến hoàn toàn</em> trong ứng dụng để chặn mọi kết nối.</li>
      <li>Nút <em>Đăng xuất và xóa dữ liệu cục bộ</em> xóa sạch dữ liệu trên máy.</li>
    </ul>
    <h2>Báo lỗ hổng</h2>
    <p>Gửi báo cáo riêng tư qua <a href="${REPO_URL}/security/advisories/new" target="_blank" rel="noopener noreferrer">GitHub Security Advisories</a>.
      Xem thêm <a href="/.well-known/security.txt">security.txt</a> và <a href="/security/">bằng chứng tin cậy</a>.</p>`,
  },
  dangNhap: {
    tieuDe: 'Đăng nhập',
    moTa: 'Đăng nhập Sound Db bằng tài khoản TsuDEV (Google, GitHub hoặc email) để hiện huy hiệu Pro và quản lý thiết bị. Không bắt buộc: đo không cần đăng nhập.',
    loi: 'Đăng nhập không thành công hoặc đã bị hủy. Hãy thử lại.',
    dan: `Đăng nhập là tuỳ chọn: để hiện huy hiệu TsuMIND Pro và quản lý thiết bị. Lịch sử đo vẫn chỉ nằm trên thiết bị. Trang đăng nhập của
      tsudev.com cho chọn <strong>Google</strong>, <strong>GitHub</strong> hoặc <strong>tài khoản TsuDEV</strong>.`,
    tiepTuc: 'Tiếp tục với tài khoản TsuDEV',
    chuaCo: 'Chưa có tài khoản? <a href="https://tsudev.com/register" target="_blank" rel="noopener noreferrer">Đăng ký tại tsudev.com</a>.',
  },
  taiVe: {
    tieuDe: 'Tải về',
    moTa: 'Tải Sound Db cho Android, iOS, Windows, macOS và Linux. Mỗi tệp cài đều công bố SHA-256 để bạn tự kiểm chứng trước khi cài đặt.',
    h1: 'Tải về Sound Db',
    banMoi: 'Bản mới nhất: <strong>{v}</strong>. Mọi bản được dựng tự động trên GitHub Actions từ mã nguồn công khai, kèm SHA-256 và chứng thực nguồn gốc. Không muốn cài đặt? <a href="/do/">Đo ngay trên trình duyệt</a>.',
    cot: ['Nền tảng', 'Yêu cầu', 'Kênh'],
    nenTang: [
      ['Windows', 'Windows 10/11 x64', 'Tệp .zip, giải nén rồi chạy sound_db.exe'],
      ['macOS', 'macOS 12 trở lên (Intel và Apple Silicon)', 'Tệp .zip chứa Sound Db.app (chưa ký Apple: chuột phải > Mở)'],
      ['Linux', 'x64 (Debian 12, Ubuntu 22.04, Fedora trở lên)', 'Gói APT/DNF (mục Cài bằng lệnh) hoặc tệp .tar.gz'],
      ['Android', 'Android 7.0 trở lên (arm64 và x86_64)', 'Tệp .apk ký số trên trang phát hành (cho phép cài từ nguồn ngoài). Đã cài bản trước 26.12.1101: xuất dữ liệu ở Cài đặt › Sao lưu và chuyển máy, gỡ bản cũ rồi cài lại (khoá ký đã đổi)'],
      ['iOS và iPadOS', 'iOS 15 trở lên', 'App Store - đang chuẩn bị'],
    ] as [string, string, string][],
    moPhatHanh: 'Mở trang phát hành',
    caiBangLenh: 'Cài bằng lệnh',
    lenhCai: 'Lệnh cài',
    tuCapNhat: 'Gói tự cập nhật theo bản phát hành mới (mã băm SHA-256 lấy từ chính bản phát hành).',
    kiemChung: 'Kiểm chứng tệp tải về',
    kiemChungDan: 'Mỗi bản phát hành kèm tệp <code>SHA256SUMS</code>. So khớp trước khi cài:',
    banCuDan: 'Bản phát hành trước 30/11/2026 (khi tổ chức GitHub còn tên <code>tsudev-org</code>) mang danh tính ký cũ: thay <code>tsumind-org/sound-db</code> bằng <code>tsudev-org/sound-db</code>.',
    lenhKiem: 'Lệnh kiểm chứng tệp tải về',
    powershell: 'Trên Windows PowerShell:',
    lenhKiemWin: 'Lệnh kiểm SHA-256 trên Windows',
  },
  bang: {
    tieuDe: 'Tài khoản',
    moTa: 'Tài khoản Sound Db: gói TsuMIND Pro, thiết bị đã đăng nhập, hoạt động bảo mật; tải về hoặc xóa dữ liệu tài khoản. Dữ liệu đo chỉ nằm trên thiết bị.',
    h1: 'Tài khoản Sound Db',
    dangTai: 'Đang tải...',
    chuaDangNhap: 'Bạn chưa đăng nhập.',
    dangNhap: 'Đăng nhập',
    goi: 'Gói TsuMIND Pro',
    proTrenThietBi: 'TsuMIND Pro được kiểm ngay trên app (giấy phép .tsulic hoặc cửa hàng ứng dụng), không gắn với tài khoản. Mua trên web xong, bạn nhận tệp .tsulic để nhập vào app.',
    mienPhi: `Sound Db miễn phí, đủ mọi chức năng; lịch sử đo chỉ lưu trên thiết bị của bạn, không bao giờ gửi lên internet.
          TsuMIND Pro là tuỳ chọn để ủng hộ tác giả, đổi lại tài khoản có huy hiệu Pro. Mua trên tsudev.com.`,
    xemPro: 'Xem gói Pro',
    ungHo: 'Ủng hộ tác giả',
    taiJson: 'Tải dữ liệu tài khoản (JSON)',
    dangXuat: 'Đăng xuất',
    thaoTac: 'Thao tác',
    thietBi: 'Thiết bị đã đăng nhập',
    bangThietBi: 'Bảng thiết bị',
    cotThietBi: ['Thiết bị', 'Nền tảng', 'Lần cuối'],
    hoatDong: 'Hoạt động bảo mật gần đây',
    bangHoatDong: 'Bảng hoạt động bảo mật',
    cotHoatDong: ['Sự kiện', 'Lúc'],
    xoaDuLieu: 'Xóa tài khoản',
    xoaDan: 'Xóa vĩnh viễn tài khoản Sound Db cùng thiết bị và nhật ký bảo mật trên máy chủ. Lịch sử đo trên thiết bị của bạn không bị ảnh hưởng; tài khoản đăng nhập chung cũng giữ nguyên.',
    nutXoa: 'Xóa tài khoản Sound Db',
  },
  // Chuỗi dùng trong script phía trình duyệt (src/scripts/*). {x} = chỗ điền.
  js: {
    loiHttp: 'Lỗi HTTP {x}',
    loi: 'Lỗi',
    thatBai: 'Thao tác thất bại. Hãy thử lại.',
    dangXuatThietBi: 'Đăng xuất thiết bị',
    xacNhanDangXuat: 'Đăng xuất "{x}" khỏi tài khoản?',
    suKien: {
      login: 'Đăng nhập',
      device_added: 'Thêm thiết bị',
      device_revoked: 'Thu hồi thiết bị',
      logout: 'Đăng xuất thiết bị',
      refresh_reuse_revoked: 'Phát hiện token bị dùng lại - đã thu hồi thiết bị',
    } as Record<string, string>,
    khongTai: 'Không tải được dữ liệu: {x}',
    nhapXacNhan: 'Gõ "xoa-vinh-vien" để xác nhận xóa toàn bộ dữ liệu Sound Db:',
    sai: 'Chuỗi xác nhận không đúng - dữ liệu chưa bị xóa.',
  },
};

export type Dict = typeof vi;
