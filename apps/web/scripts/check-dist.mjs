// Kiểm bản build (ECOSYSTEM_IDENTITY.md mục 2.2 và 4): title đúng khuôn, og:site_name = TsuMIND, canonical,
// description 120-160 ký tự, KHÔNG script/CSS nội tuyến (CSP script-src/style-src 'self'), theme.js nạp chặn trước
// stylesheet, bộ chọn giao diện đúng hợp đồng, liên kết mở tab mới có rel đủ, không em-dash/en-dash, liên kết nội bộ không gãy.
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const dist = join(dirname(fileURLToPath(import.meta.url)), '../dist');
const loi = [];
const lienKet = [];
// ADR-0009, ADR-0012: website sản phẩm KHÔNG bán, không lối góp tiền,
// không còn "đồng bộ/sao lưu đám mây", không chữ "phi lợi nhuận/non-profit/từ thiện", không logo Bộ Công Thương.
const CAM = [
  [/tsumind\.com\/(pro|ung-ho)\b|TsuMIND Pro\b|ủng hộ tác giả|support the author/i, 'gói trả tiền hoặc lối góp tiền (ADR-0012)'], // UNGHO-MAY: mẫu cấm để chặn, không hiện cho người dùng
  [/đồng bộ (và sao lưu )?(lên )?đám mây|sao lưu đám mây|cloud (sync|backup)|sync(ed)? to the cloud/i, 'nói đồng bộ/sao lưu đám mây (ADR-0009)'],
  [/đăng nhập bằng|tiếp tục với tài khoản|sign in with|continue with/i, 'lối đăng nhập (ADR-0013)'],
  [/phi lợi nhuận|non-?profit|từ thiện|tax-deductible|khấu trừ thuế/i, 'chữ cấm 3.7.4'],
  [/online\.gov\.vn|logoSaleNoti|Bộ Công Thương/i, 'logo/liên kết Bộ Công Thương (3.7.5 - chỉ tsumind.com)'],
];
function duyet(thuMuc) {
  for (const e of readdirSync(thuMuc, { withFileTypes: true })) {
    const p = join(thuMuc, e.name);
    if (e.isDirectory()) duyet(p);
    else if (e.name.endsWith('.html')) kiemTra(p, readFileSync(p, 'utf8'));
  }
}
/** Bỏ mọi khối <script>...</script> (không phân biệt hoa thường) để chỉ kiểm chữ hiển thị. Cắt theo vị trí, không regex. */
function boScript(html) {
  const thap = html.toLowerCase();
  let ra = '';
  let i = 0;
  for (;;) {
    const dau = thap.indexOf('<script', i);
    if (dau < 0) return ra + html.slice(i);
    ra += html.slice(i, dau);
    const cuoi = thap.indexOf('</script', dau);
    if (cuoi < 0) return ra;
    const dong = thap.indexOf('>', cuoi);
    if (dong < 0) return ra;
    i = dong + 1;
  }
}
function kiemTra(tep, html) {
  const ten = tep.slice(dist.length);
  const chuHienThi = boScript(html);
  for (const [mau, ly] of CAM) if (mau.test(chuHienThi)) loi.push(`${ten}: ${ly}`);
  // PRODUCT_POLICY 3.10: trang không dẫn khách tới kho mã, kể cả địa chỉ nằm trong tham số (scorecard.dev).
  if (/href="https?:[^"]*github(?:usercontent)?\.com/i.test(html)) loi.push(`${ten}: có liên kết GitHub`);
  const title = html.match(/<title>([^<]*)<\/title>/)?.[1] ?? '';
  if (!/^(.+ - )?Sound Db \| TsuMIND$/.test(title)) loi.push(`${ten}: title sai khuôn: ${title}`);
  if (!html.includes('<meta property="og:site_name" content="TsuMIND">')) loi.push(`${ten}: thiếu og:site_name TsuMIND`);
  if (!/<link rel="canonical" href="https:\/\/sound\.tsumind\.com\//.test(html)) loi.push(`${ten}: thiếu canonical`);
  const mota = html.match(/<meta name="description" content="([^"]*)"/)?.[1] ?? '';
  const dai = [...mota.replace(/&[a-z#0-9]+;/g, 'x')].length;
  if (dai < 120 || dai > 160) loi.push(`${ten}: description ${dai} ký tự (cần 120-160)`);
  const scripts = [...html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/g)];
  for (const [, attrs, body] of scripts) {
    if (!/\bsrc="\//.test(attrs) || body.trim()) loi.push(`${ten}: script nội tuyến (CSP chặn): ${attrs}`);
  }
  const viTriTheme = html.indexOf('<script src="/theme.js">');
  const viTriCss = html.search(/<link[^>]*rel="stylesheet"/);
  if (viTriTheme < 0 || viTriTheme > html.indexOf('</head>') || (viTriCss >= 0 && viTriTheme > viTriCss)) loi.push(`${ten}: theme.js phải nằm trong <head>, trước stylesheet`);
  const luaChon = [...html.matchAll(/data-chon-giao-dien="([a-z]+)"/g)].map((m) => m[1]).join(',');
  if (luaChon !== 'light,dark,system') loi.push(`${ten}: bộ chọn giao diện cần light,dark,system: ${luaChon}`);
  if (html.indexOf('id="giao-dien"') < html.indexOf('<footer')) loi.push(`${ten}: bộ chọn giao diện phải ở chân trang`);
  const lang = html.match(/<html lang="(vi|en)" data-theme="dark"/)?.[1];
  if (!lang) loi.push(`${ten}: cần <html lang="vi|en" data-theme="dark">`);
  else if ((lang === 'en') !== ten.startsWith('/en/')) loi.push(`${ten}: lang="${lang}" lệch thư mục`);
  // PRODUCT_POLICY mục 1: lang.js nạp chặn trong <head> (tự chọn ngôn ngữ lần đầu), trang có bản dịch phải có hreflang đủ.
  const viTriLang = html.indexOf('<script src="/lang.js">');
  if (viTriLang < 0 || viTriLang > html.indexOf('</head>')) loi.push(`${ten}: thiếu lang.js trong <head>`);
  if (!html.includes('data-mot-ngon-ngu')) {
    for (const h of ['vi', 'en', 'x-default']) if (!html.includes(`hreflang="${h}"`)) loi.push(`${ten}: thiếu hreflang ${h}`);
    if (!/data-chon-ngon-ngu="vi"[\s\S]*data-chon-ngon-ngu="en"/.test(html)) loi.push(`${ten}: thiếu bộ chọn ngôn ngữ`);
  }
  if (/<style[\s>]/.test(html) || / style="/.test(html)) loi.push(`${ten}: có CSS nội tuyến (CSP chặn)`);
  for (const a of html.matchAll(/<a [^>]*target="_blank"[^>]*>/g)) {
    if (!a[0].includes('rel="noopener noreferrer"')) loi.push(`${ten}: thiếu rel noopener noreferrer`);
  }
  const chu = html.replace(/<pre[\s\S]*?<\/pre>/g, '').replace(/<script[\s\S]*?<\/script>/g, '').replace(/<[^>]+>/g, ' ');
  if (/[\u2013\u2014]/.test(chu)) loi.push(`${ten}: có em-dash/en-dash trong chữ hiển thị`);
  for (const m of html.matchAll(/(?:href|src)="(\/[^"#?]*)/g)) lienKet.push([ten, m[1]]);
}
duyet(dist);
const csp = readFileSync(join(dist, '_headers'), 'utf8').match(/Content-Security-Policy:\s*(.+)/)?.[1] ?? '';
if (!/script-src 'self'(;| )/.test(csp)) loi.push(`_headers: CSP cần script-src 'self': ${csp}`);
if (/'unsafe-(inline|eval)'/.test(csp)) loi.push(`_headers: CSP không được có 'unsafe-inline'/'unsafe-eval'`);
for (const f of ['theme.js', 'lang.js', 'wasm/sounddb_dsp.js', 'wasm/sounddb_dsp_bg.wasm', 'worklet/thu-am.js', 'favicon.svg', 'favicon.ico', 'favicon-96x96.png', 'apple-touch-icon.png', 'og-image.png', '.well-known/security.txt']) {
  if (!existsSync(join(dist, f))) loi.push(`thiếu dist/${f}`);
}
const DONG = ['/api/'];
// Tệp cài đi qua /tai/ (public/_redirects chuyển tiếp): chỉ nhận đúng dạng thẻ + tên tệp của Sound dB.
const TAI = /^\/tai\/v[\d.]+(?:-[a-z]+\.\d+)?\/(?:sound-db_[\w.-]+|SHA256SUMS[\w.-]*)$/;
if (!readFileSync(join(dist, '_redirects'), 'utf8').split('\n').some((d) => d.startsWith('/tai/:the/:tep '))) loi.push('_redirects: thiếu luật /tai/:the/:tep');
for (const [ten, duong] of lienKet) {
  if (DONG.some((d) => duong.startsWith(d)) || TAI.test(duong)) continue;
  const dich = join(dist, duong);
  if (!existsSync(dich) && !existsSync(join(dich, 'index.html'))) loi.push(`${ten}: liên kết gãy ${duong}`);
}
// SEC2 / RFC 9116: security.txt còn hạn và hạn ≤ 1 năm (tính từ lúc build - CI đỏ trước khi tệp hết hạn), Contact đầu
// tiên là security@tsumind.com, Policy trỏ /security/. Mẫu: tsumind test/securityTxt.test.ts.
const secTxt = readFileSync(join(dist, '.well-known/security.txt'), 'utf8');
const het = Date.parse(secTxt.match(/^Expires:\s*(\S+)/m)?.[1] ?? '');
const NAM = 365 * 24 * 3600 * 1000;
if (!Number.isFinite(het)) loi.push('security.txt: thiếu/sai Expires');
else if (het <= Date.now()) loi.push(`security.txt: Expires đã qua (${new Date(het).toISOString()}) - gia hạn`);
else if (het - Date.now() > NAM + 24 * 3600 * 1000) loi.push('security.txt: Expires xa hơn 1 năm (RFC 9116 khuyên < 1 năm)');
if (secTxt.match(/^Contact:\s*(\S+)/m)?.[1] !== 'mailto:security@tsumind.com') loi.push('security.txt: Contact đầu tiên phải là mailto:security@tsumind.com');
if (!/^Policy: https:\/\/sound\.tsumind\.com\/security\/$/m.test(secTxt)) loi.push('security.txt: Policy phải trỏ /security/');
// SEC2: mỗi bằng chứng có liên kết https của bên thứ ba + ngày đo thật (không ở tương lai, không chỗ trống chờ điền);
// trang /security (vi + en) hiện đủ mục.
// E2 (Scorecard): địa chỉ kết quả mang tên kho GitHub nên trang chỉ hiện điểm (PRODUCT_POLICY 3.10).
const KHONG_LIEN_KET = new Set(['E2']);
const tin = JSON.parse(readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../../../docs/security/trust.json'), 'utf8'));
for (const e of tin.evidence) {
  if (!/^https:\/\//.test(e.url ?? '')) loi.push(`trust.json ${e.id}: thiếu liên kết kiểm chứng https`);
  const d = Date.parse(e.measured ?? '');
  if (!/^\d{4}-\d{2}-\d{2}$/.test(e.measured ?? '') || !(d <= Date.now() + 24 * 3600 * 1000)) loi.push(`trust.json ${e.id}: ngày đo sai ${e.measured}`);
  if (!e.status || /_PENDING\b|\bTODO\b/.test(e.status)) loi.push(`trust.json ${e.id}: chưa có kết quả đo thật`);
}
for (const [trang, chu] of [['security/index.html', 'Báo lỗ hổng'], ['en/security/index.html', 'Report a vulnerability']]) {
  const html = readFileSync(join(dist, trang), 'utf8');
  if (!html.includes(chu) || !html.includes('mailto:security@tsumind.com')) loi.push(`${trang}: thiếu mục ${chu}`);
  // Mục không kèm liên kết (Scorecard) vẫn phải hiện kết quả.
  for (const e of tin.evidence) if (!html.includes(`<td>${e.status.replace(/&/g, '&amp;')}</td>`)) loi.push(`${trang}: thiếu kết quả ${e.id}`);
  for (const e of tin.evidence) if (!KHONG_LIEN_KET.has(e.id) && !html.includes(e.url.replace(/&/g, '&amp;'))) loi.push(`${trang}: thiếu liên kết ${e.id}`);
}
// Đường dẫn cũ phải chuyển 301 thẳng tới trang có thật (HD-0245).
{
  const cu = {'bao-mat': 'security', 'en/bao-mat': 'en/security', 'huong-dan': 'docs', 'en/huong-dan': 'en/docs', 'tai-ve': 'download', 'en/tai-ve': 'en/download'};
  const rd = readFileSync(join(dist, '_redirects'), 'utf8').split('\n');
  for (const [a, b] of Object.entries(cu)) {
    for (const d of [`/${a}/ /${b}/ 301`, `/${a} /${b}/ 301`]) if (!rd.includes(d)) loi.push(`_redirects: thiếu dòng "${d}"`);
    if (!existsSync(join(dist, b, 'index.html'))) loi.push(`301 trỏ tới trang không có: /${b}/`);
    if (existsSync(join(dist, a, 'index.html'))) loi.push(`còn trang ở đường dẫn cũ: /${a}/`);
  }
}
if (loi.length) {
  console.error(`check-dist: ${loi.length} lỗi\n  ${loi.join('\n  ')}`);
  process.exit(1);
}
console.log('check-dist: đạt.');
