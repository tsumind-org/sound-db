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
openssl rand -base64 48 | npx wrangler secret put SESSION_SECRET --config services/sync-api/wrangler.jsonc
openssl rand -base64 24 | npx wrangler secret put IP_HASH_SALT --config services/sync-api/wrangler.jsonc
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

Đăng ký client OIDC ở TsuMIND (chỉ OWNER, chèn bảng - TsuMIND `docs/auth.md` mục 8):

```sql
INSERT INTO "OAuthClient" (id, name, "redirectUris", "postLogoutRedirectUris", scopes)
VALUES ('sounddb', 'Sound Db', ARRAY['https://sound.tsudev.com/auth/callback', 'https://sounddb.tsudev.com/auth/callback'], ARRAY['https://sound.tsudev.com/'], ARRAY['profile', 'email']);
```

## 3. Nghiệm thu sau mỗi lần triển khai

```bash
curl -s https://sound.tsumind.com/api/v1/health                     # {"ok":true,...}
curl -sI https://sound.tsumind.com/do/ | grep -i content-security   # có 'wasm-unsafe-eval', đúng MỘT dòng
curl -sI https://sound.tsumind.com/ | grep -i content-security      # KHÔNG có wasm-unsafe-eval
curl -s -o /dev/null -w '%{http_code}\n' https://sound.tsumind.com/api/v1/me   # 401
curl -sI https://sound.tsumind.com/auth/web/start | grep -i '^location: https://tsudev'   # (sau khi đăng ký client)
```

Mã 200 không chứng minh trang có nội dung: mở `/do/`, bấm Bắt đầu đo, thấy số nhảy.

## 4. Sao lưu và xoay khóa

- `npx wrangler d1 export sound-db --remote --output sound-db-$(date +%Y%m%d).sql` (dữ liệu D2: mã hoá bằng `age`
  trước khi cất).
- Xoay `SESSION_SECRET`: mọi access token cũ hết hiệu lực (app tự xoay bằng refresh token, người dùng không thấy).
- Lộ `SESSION_SECRET`: xoay NGAY + `DELETE FROM refresh_tokens;` (buộc mọi thiết bị đăng nhập lại).

### 4.1. Khoá ký Android và bí mật lúc lưu trữ (MH1, SECURITY_BASELINE 12.2)

| Tệp | Nơi | Ghi chú |
| --- | --- | --- |
| Keystore upload (PKCS12, RSA 4096, alias `upload`) | `~/.config/tsumind/khoa-ky/sound-db-202612/upload.jks` (thư mục 700, tệp 600) | Bản thân keystore đã mã hoá bằng mật khẩu. Chứng chỉ SHA-256 `7D:71:DF:11:FB:D2:CD:A8:54:CA:B6:51:19:40:D6:13:0C:97:3F:5B:A9:CC:13:F5:F1:15:10:71:2E:95:60:7C`. Đổi MỘT lần ngày 10/12/2026 vì khoá cũ nghi lộ (XK-0007, trước lần nộp Play đầu tiên); từ lần nộp Play đầu tiên chỉ đổi theo quyết định của chủ dự án |
| Mật khẩu keystore (`ANDROID_KEYSTORE`, `ANDROID_KEY_ALIAS`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`) | `~/.config/tsumind/sound-db-upload-202612.env` (600) | KHÁC thư mục với keystore (từ 01/12/2026) |
| `apps/app/android/key.properties` | trong repo, gitignore, 600 | Gradle đọc khi dựng release tại máy; CI tự tạo từ 4 secret Environment `release` |
| ~~Khoá RP~~ | ĐÃ GỠ 04/12/2026 (ADR-0010, XK-0003): xoá tệp cục bộ + secret Worker `RP_PRIVATE_JWK` | Quyền lợi Pro không còn qua máy chủ |

Ký thử (không in bí mật): `set -a; . ~/.config/tsumind/sound-db-upload-202612.env; set +a`, rồi `jarsigner -keystore "$ANDROID_KEYSTORE"
-storepass:env ANDROID_KEYSTORE_PASSWORD -keypass:env ANDROID_KEY_PASSWORD -signedjar mau-signed.jar mau.jar "$ANDROID_KEY_ALIAS"`
và `keytool -printcert -jarfile mau-signed.jar` phải ra đúng SHA-256 ở trên.

**Sao lưu ra ngoài máy (👤)**: keystore và mật khẩu ở HAI nơi khác nhau - keystore (đã mã hoá) lên ổ ngoài/đám mây,
mật khẩu vào trình quản lý mật khẩu. KHÔNG chép cả thư mục `android/` cùng tệp `.env` lên một chỗ (bài học tsufiles XK1).
Bí mật dạng `.env` cần mang ra ngoài thì `age -p <tệp> > <tệp>.age` (age 1.2.1 ở `~/.local/bin`).
