# Sổ antivirus / báo nhầm - Sound Db

Chuẩn: `.standards/docs/DISTRIBUTION_TRUST.md` mục 3, 3.1. Job VirusTotal chạy trong workflow phát hành
(`tsumind-org/.github/.github/workflows/virustotal.yml`); cờ mới ⇒ nộp báo nhầm cho hãng trong ≤ 48 giờ theo phiếu điều
phối `~/projects/logs/handover/20261122-AV1_bao-nham-antivirus-toan-he.md`.

| Ngày | Bản | Tệp | Kết quả | Việc đã làm |
| --- | --- | --- | --- | --- |
| 31/12/2026 | v26.12.3102 | `sound-db_26.12.3102_windows-x64-setup.exe` (SHA-256 `61c64ef2848ee599d7bf0289c3ab0dcb9f17d9d22d5ba512125e0fd16bd6802d`, [báo cáo](https://www.virustotal.com/gui/file/61c64ef2848ee599d7bf0289c3ab0dcb9f17d9d22d5ba512125e0fd16bd6802d)) | **3/70**: DeepInstinct `MALICIOUS`, SecureAge (APEX) `Malicious`, Skyhigh (SWG) `BehavesLike.Win32.ObfuscatedPoly.vc` - nhãn chung `obfuscatedpoly`, cờ học máy/hành vi của bộ cài Inno chưa ký | Release `v26.12.3102` giữ NHÁP (run 52972352223). SecureAge: đã nộp kèm tệp 01:38 01/01/2027 qua https://uav.secureage.com/falsepositive/index.php, trang báo "Report Submitted", không cấp mã. Đã gửi thư 13:25 01/01/2027 từ `security@tsumind.com`: DeepInstinct `vt-fps-requests@deepinstinct.com` (Resend `01a2cfec-59b9-7d98-8902-ecf49335a400`), Skyhigh `gatewayantimalwarefpsubmission@skyhighsecurity.com` (Resend `01a2cfec-5d25-7e9e-9712-b01468a7da04`). Đo lại 04/01 đến 08/01/2027 |
| 23/11/2026 | v26.11.2301 | 10 tệp (tên cũ + tên chuẩn `{os}-{arch}`) | 0/73 mỗi tệp - sạch (job `virustotal` của Release, ghi trong ghi chú Release) | Không cần nộp |
| 22/11/2026 | v26.11.1705 | `sound-db_26.11.1705_arm64-setup.apk`, `_x64-setup.apk`, `_universal-macos.zip`, `_x64-windows.zip` | 0+0/74 mỗi tệp - sạch | Không cần nộp (phiếu AV1) |
