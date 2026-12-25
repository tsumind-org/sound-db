# Chính sách bảo mật - Sound Db

## Báo lỗ hổng

**KHÔNG mở issue công khai.** Dùng [Báo cáo lỗ hổng riêng tư của GitHub](https://github.com/tsumind-org/sound-db/security/advisories/new).
Gửi kèm: thành phần (app/web/máy chủ), phiên bản, cách tái hiện, tác động. Cam kết phản hồi trong 7 ngày, bản sửa
cho lỗi nghiêm trọng trong 30 ngày. Quy trình chung: [`.standards/SECURITY.md`](.standards/SECURITY.md).

## Phạm vi và biện pháp chính

- **Âm thanh không rời thiết bị**: chỉ xử lý trong bộ nhớ, không ghi âm. Số đo và lịch sử cũng chỉ ở trên thiết bị, không lên máy chủ.
- **Mạng**: app chỉ ra internet để kiểm có bản mới hay không; đồng bộ giữa thiết bị chạy trong mạng nội bộ. Công tắc *Chế độ ngoại tuyến hoàn toàn* chặn mọi kết nối.
- **Cập nhật**: bản kê phiên bản có chữ ký Ed25519, khoá công khai ghim trong app; chữ ký sai thì app không tin.
- **Không tài khoản**: app, website và máy chủ không có đăng nhập, cookie hay token (ADR-0010, ADR-0013).
- **Web**: CSP không `unsafe-inline`/`unsafe-eval`, WebAssembly và micro chỉ mở ở trang `/do/`.
- **Máy chủ**: chỉ phục vụ tệp tĩnh và `/api/v1/health`, không route nào nhận dữ liệu người dùng.

Mô hình mối đe dọa chi tiết: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) mục 6.

## Kiểm chứng bản tải về

Mỗi bản phát hành kèm `SHA256SUMS` và chứng thực nguồn gốc bản build (GitHub Artifact Attestations):

```bash
gh attestation verify <tệp> --repo tsumind-org/sound-db
```

Bản phát hành trước 30/11/2026 (khi org GitHub còn tên `tsudev-org`) mang danh tính ký cũ / Releases built before 30/11/2026 carry the old signing identity: dùng / use `tsudev-org/sound-db` thay cho / instead of `tsumind-org/sound-db` (TMNC-EXCEPTION).

## English summary

- **Reporting**: do **not** open a public issue. Use GitHub
  [private vulnerability reporting](https://github.com/tsumind-org/sound-db/security/advisories/new) with the affected
  component (app, web or server), version, steps to reproduce and impact. We reply within 7 days and ship a fix for
  serious issues within 30 days; fixed vulnerabilities are named in [CHANGELOG.md](CHANGELOG.md).
- **Audio never leaves the device**: samples are processed in memory only and never recorded. Measurements and
  history also stay on the device; nothing is uploaded to the server. The app only goes online to check whether a new
  version exists, and a *fully offline* switch blocks all connections.
- **Updates**: the version manifest carries an Ed25519 signature checked against a public key pinned in the app.
- **No accounts**: the app, website and server have no sign-in, cookies or tokens (ADR-0010, ADR-0013).
- **Web**: CSP without `unsafe-inline`/`unsafe-eval`; WebAssembly and the microphone are only allowed on `/do/`.
- **Server**: static files and `/api/v1/health` only; no route accepts user data.
- **Verifying downloads**: every release ships `SHA256SUMS` and GitHub build provenance attestations
  (`gh attestation verify <file> --repo tsumind-org/sound-db`). (bản trước 30/11/2026: `tsudev-org/sound-db`, TMNC-EXCEPTION)
