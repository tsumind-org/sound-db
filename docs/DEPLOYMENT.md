# Triển khai - Sound Db

## 1. Thành phần production

| Thành phần | Ở đâu | Lệnh |
| --- | --- | --- |
| Website + API | Cloudflare Worker `sound-db`, Custom Domain `sound.tsumind.com` | `npm run deploy` |
| Cơ sở dữ liệu | Cloudflare D1 `sound-db`, vùng `apac` | migration tự áp trong `deploy` |
| App | GitHub Releases (`.github/workflows/release.yml`) | đẩy tag `v<phiên bản>` |

## 2. Lần đầu (chủ dự án hoặc agent có token)

```bash
npx wrangler d1 create sound-db --location apac          # chép database_id vào services/sync-api/wrangler.jsonc
npm run deploy
```

Token Cloudflare cần quyền: Workers Scripts Edit, Workers Routes Edit (zone tsumind.com), D1 Edit, DNS Edit (zone
tsumind.com - để Custom Domain tự tạo bản ghi). Đặt bằng `CLOUDFLARE_API_TOKEN` + `CLOUDFLARE_ACCOUNT_ID` trong shell,
không ghi vào repo.

Nhận token/secret từ chủ dự án (phiếu SEC1): KHÔNG dán vào chat, tệp hay lệnh `!`. Agent chạy `tsu-nhan-bi-mat` (nền),
chủ dự án chỉ bấm Copy trên trang dịch vụ; công cụ xoá mục đó khỏi clipboard + lịch sử Win+V:

```bash
tsu-nhan-bi-mat --bien CLOUDFLARE_API_TOKEN --min 35 --max 90 \
  --kiem 'curl -sf -H "Authorization: Bearer $TSU_SECRET" https://api.cloudflare.com/client/v4/user/tokens/verify' \
  --luu ~/.config/tsumind/cloudflare-tsumind-pages.env         # tầng 1 (ADR-0003), chmod 600, ngoài repo
tsu-nhan-bi-mat --min 35 --max 90 --stdout | gh secret set CLOUDFLARE_API_TOKEN --env production -R tsumind-org/sound-db
```

Đọc giá trị đã lưu: `set -a; . ~/.config/tsumind/cloudflare-tsumind-pages.env; set +a` - không `cat`, không đưa vào tham số lệnh.

## 3. Nghiệm thu sau mỗi lần triển khai

```bash
curl -s https://sound.tsumind.com/api/v1/health                     # {"ok":true,...}
curl -sI https://sound.tsumind.com/do/ | grep -i content-security   # có 'wasm-unsafe-eval', đúng MỘT dòng
curl -sI https://sound.tsumind.com/ | grep -i content-security      # KHÔNG có wasm-unsafe-eval
curl -s -o /dev/null -w '%{http_code}\n' https://sound.tsumind.com/auth/web/start   # 404 (ADR-0013)
```

Mã 200 không chứng minh trang có nội dung: mở `/do/`, bấm Bắt đầu đo, thấy số nhảy.

## 4. Dữ liệu tài khoản cũ

D1 còn dữ liệu của người từng đăng nhập (D2) cho tới khi chủ dự án xác nhận xoá. Yêu cầu xem hay xoá tới qua `contact@tsumind.com`. Bản xuất
`wrangler d1 export` phải mã hoá bằng `age` trước khi cất.
