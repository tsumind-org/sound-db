# STATE.md - Trạng thái project Sound Db

> **PHIÊN KẾ TIẾP ĐỌC TRƯỚC:** `logs/handover/20261125-11_ban-giao-sound-db.md` (việc 👤 có agent hỗ trợ: Required
> reviewers, worktree qa11, Pro, QR3, TalkBack; rồi QA-11 quyết định đóng/làm tiếp; bẫy mục 3). Phiên `sound-db-ff` kết
> thúc trưa 25/11/2026, main sạch, LOCKS trống, chuẩn v6.0.0. Điện thoại SM-M325FV đang cắm (adb.exe thấy máy).

> **Phiên kế tiếp (phiếu toàn hệ 20261117-P2):** đọc `~/projects/logs/handover/20261117-P2_ke-hoach-phan-phoi-tin-cay-da-nen-tang.md` hàng 2 (`sound-db`) ở mục 3
> + `.standards/docs/DISTRIBUTION_TRUST.md` (chuẩn v3.7.0) + `.standards/docs/VERSIONING.md` mục 2. Khuôn thẻ/tên tệp mới chỉ áp
> cho bản phát hành KẾ TIẾP, đọc mục 2.4 (updater đã cài) trước khi đổi.

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên.
> Quy trình: `.standards/docs/AGENT_PROTOCOL.md`.

## Hàng đợi task (làm từ trên xuống)

- [ ] **ĐỢT Q13 (11/12) - LÀM TRƯỚC MỌI MỤC KHÁC**: `docs/PLAN.md` Phase P1 → P11, một Phase mỗi ngữ cảnh. **P1 XONG 11/12** (PR #104 gộp `60cbcfc`: audit 0, tsuguard 0 có ngoại lệ, 3 cảnh báo Scorecard dismiss, Dependabot #81/#82 gom). **Kế tiếp: P2** (Opus). HẠN: cổng cài đặt (P2) gộp trước
  23/12. Số đo quét sâu: `logs/RA_QUET.md` dòng 11/12. tsuguard `backup_test.dart:92,118`: đã xem (che chuỗi) là lời gọi
  `saveSession(session(...))` của dữ liệu test - P1 xác nhận lại rồi khai ngoại lệ.

- [ ] **XD-0054 / HD-0007 / HD-0174 (ủy quyền chủ dự án 11/12, làm trước P2)**: XONG bước 1 (PR #106): `sound.tsumind.com` là host chuẩn (200),
  `sound.tsudev.com` + `sounddb.tsudev.com` là bí danh (API cho app đã cài, trang tĩnh chuyển 307/`theme.js`); canonical/robots/security.txt/
  check-dist/deploy.yml đã đổi. Bước nghiệm thu của Deploy đỏ vì domain mới chưa lan sau `sleep 10` (tăng thành vòng thử lại khi sửa deploy.yml
  lần sau). **CÒN LÀM (nhánh mới, một Phase mỗi ngữ cảnh)**: (a) đổi TsuDEV/tsudev.com ⇒ TsuMIND/tsumind.com ở chuỗi web `vi.ts`/`en.ts`, `Trang.astro`
  (chân trang, title `| TsuMIND`, `og:site_name`), `DauTsuDev.astro` + ảnh `logo-tsudev-*` (sinh bởi `brand-assets.mjs`; có lockup TsuMIND ở
  `~/projects/tsudev/apps/*/public/brand`), `check-dist.mjs` khuôn title, app `app_vi/en.arb` + `settings_page.dart` + `common.dart` (`TsuDevMark`),
  `tsudev_mark_test.dart`, README/CONTRIBUTING/SECURITY/AGENTS/docs; (b) `allowlist-legacy.txt` đã có ở gốc (nhánh đã đóng, chưa commit - tạo lại: `^logs/`,
  `^CHANGELOG.md:`, `^docs/adr/00[01]`) + `TMNC-EXCEPTION` cho: `com.tsudev.sounddb` (applicationId/bundle/kênh, ràng buộc DL1 - đổi mất dữ liệu máy
  thật), `CompanyName` Windows, OIDC `tsudev.com/oidc` (gỡ ở P4), kho `tsudev-theme`/`tsudev.pagesize.*` (localStorage/prefs), `packaging/package.json`
  (winget `tsudev.SoundDb`, scoop `tsudev-sound-db` - đổi cùng phiếu XD-0002/DP-0003); (c) `NAMING_LEGACY=full NAMING_STRICT=1 .standards/scripts/check-naming.sh`
  đạt rồi thêm vào CI (`ci.yml`); (d) sửa `docs/DEPLOYMENT.md` mục 4.1 (tệp biến `sound-db-upload-202612.env`, dùng công cụ Edit); (e) HD-0174: gỡ
  macOS/Linux/iOS ở `vi.ts`, `en.ts`, `TaiVe.astro` (mảng `nenTang`), README, + CI `check-nen-tang-dung.py`; (f) phiếu `WEB` cho `tsumind` + điền
  Kết quả XD-0054/HD-0007/HD-0174, đóng phiếu. Đăng nhập web OIDC lỗi trên host mới tới P4 (client chỉ đăng ký redirect tên cũ).
- [ ] **Phase S7 - còn thử hai máy Tsu Link** (Android + Windows cùng Wi-Fi): đo 0 byte ra internet ĐẠT 08/12 (`logs/qa/20261208/`),
  bản sao PRO3/SYN1 ĐÓNG. Cần bản Windows có S6 ⇒ làm ở lần phát hành kế (thẻ `v26.12.DDNN`, release.yml chỉ Android + Windows) hoặc
  máy Windows có Flutter. Lưu ý: bản thật trên điện thoại có phiên thử "Phiên đo 00:02 08/12/2026" (đo nhầm gói, báo chủ dự án).
- [x] Ruleset + đồng bộ quy ước (07/12): 👤 đổi tên check `Quy ước TsuMIND` + `--bo-check "Dựng kiểm iOS + macOS"` (ADR-0027, XD-0023
  ĐÓNG ở bộ quy ước); PR #96 gộp `7319a77` (v13.51.0, gỡ job macOS/iOS/Linux). PR #97 bản quyền TsuMIND gộp `23e2b0a`.
- [ ] Phiếu DP-0010 còn: lập `docs/store/google-play.md` trước 26/12/2026 (Phase ⏰ trong PLAN). HD-0027 (đổi `tsudev.com` ⇒
  `tsumind.com` cho OIDC/issuer) - làm cùng lần phát hành kế. HD-0050 ĐÃ ĐÓNG (11/12).
- [ ] 👤 **Khoá CÔNG KHAI `.tsulic`** (S8, phiếu HD-0013): chủ dự án cấp khoá Ed25519 công khai `tsu-lic-<năm>` cho `sounddb` ⇒ agent
  thêm vào `apps/app/lib/pro/license_keys.dart` (bảng đang RỖNG ⇒ mọi `.tsulic` bị từ chối, app ở bản miễn phí).
- [x] Deploy S8 + chân trang TsuMIND (08/12/2026): 👤 Approve lượt 47364898179 (`9c69c36`, migration 0005 bỏ bảng `entitlements`) -
  success; agent duyệt lượt 47863157577 (`23e2b0a`) bằng `duyet-moi-truong.py` - success. Đo: `/api/v1/health` 200 (cả tên cũ
  sounddb.tsudev.com), `/api/v1/me` + `/api/v1/me/entitlements` 401 (`requireUser` chặn `/api/v1/me/*` trước khi tìm route - route đã
  gỡ, không cần 404), chân trang "© 2026 TsuMIND".
- [ ] Phiếu mở chưa xử lý (04/12): UT1 (CI + release.yml đã gỡ ở PR đồng bộ v13.51.0; còn khối nền tảng website), NB1R, NN1, TK1-ADR3,
  HD-0007 (đổi sang tsumind), HD-0011, DP-0001/0003/0005, XD-0002, FM1, HD3/HD4R/HD9R/HH1, KN5R/KN9R, RQ1.
- [ ] **PRO3 + SYN1** (gộp 01/12, ADR-0009, kế hoạch `docs/PLAN.md` Phase S1-S7): bỏ đồng bộ đám mây ở app/máy chủ/web
  (dữ liệu đo chỉ ở thiết bị), Pro tự nguyện chỉ Q1 huy hiệu (+ Q2 ở S5), màn mua `ProPurchaseSheet`, `.tsubak`, rồi Tsu
  Link. ĐÃ PHÁT HÀNH 26.12.0101 (S1 #78, S2/S3 #79, S5 #80, #83); production chạy migration 0004 (01/12 11:32 UTC).
  Còn: S4 `.tsubak` xong; S6 Tsu Link XONG 05/12 (nhánh `feat/s6-tsu-link`, ADR-0011 - chờ CI + gộp); S7 đo proxy trên máy thật (0 byte dữ liệu đo ra internet).
- [ ] 👤 MH1 phần chủ dự án: nếu từng chép cả `~/.config/tsudev/android/` (khoá + mật khẩu) ra ngoài máy ⇒ xoá bản đó,
  sao lưu lại theo `docs/DEPLOYMENT.md` 4.1 (keystore và mật khẩu ở HAI nơi).
- [ ] DL1 (mức CAO, ràng buộc): KHÔNG đổi `CompanyName` Windows (`TsuDEV`), `APPLICATION_ID` Linux `com.tsudev.sounddb`,
  bundle ID macOS khi chưa có bước chép thư mục dữ liệu lần chạy đầu (mẫu qulythuchi PR #111) - mất CSDL + kho bí mật.
- [ ] 👤 Nghiệm thu Pro bằng tài khoản tsudev thật: đăng nhập web → Tài khoản hiện "Bản miễn phí"/"TsuDEV Pro tới ...";
  `wrangler tail` không có `entitlements_unavailable`. (Khoá RP đã đăng ký - đo 20/11, phiếu PRO2 mục 5.) Đo 20/11 23:15:
  D1 có 1 tài khoản (tạo 23:01, 1 phiên web) nhưng bảng `entitlements` RỖNG ⇒ chưa từng gọi `/api/v1/me` thành công
  hoặc kênh RP lỗi; tail 30 phút không có lượt mở trang Tài khoản. Từ bước B đổi tên miền: đăng nhập lại ở sound.tsudev.com.
- [ ] GP1 Google Play Console (`logs/handover/20261120-GP1_*`): 2.1 kiểm mã micro ĐẠT; bước 1-7 trên Play Console chưa làm.
- [ ] DM1 đổi tên miền: scoop-bucket #26 + homebrew-tap #13 đã đổi homepage; tsudev PR #348 (thẻ tsudev.com/apps, logo) chờ
  CI. Homepage trong .deb/.rpm (pkg.tsudev.com) tự đổi ở bản phát hành KẾ TIẾP - không cần làm gì thêm.
- [ ] Play Billing `tsudev_pro`/`nam` + ủng hộ trong app bản Play (chờ tsudev B2).
- [ ] `NSMicrophoneUsageDescription` tiếng Anh (`en.lproj/InfoPlist.strings`) - cần phiên trên macOS (AGENTS.md B.4).
- [ ] Phiếu V1 bước 3-4: chờ scoop-bucket, homebrew-tap, linux-packages chuyển sang tên tệp chuẩn (phiếu điều phối
  `~/projects/logs/handover/20261123-SDB-V1_*`) ⇒ đổi `packaging/package.json`, bỏ tên cũ ở `release.yml`. Đo 23/11
  19:55 (`gh api`): CHƯA repo nào chuyển; scoop + cask còn ở 26.11.1705 (chưa tự lên 26.11.2301) ⇒ giữ tên cũ.

- [ ] 👤 QR3 E2E trên máy thật: máy tính đăng nhập tsudev.com ⇒ Tài khoản ⇒ Đăng nhập trên điện thoại ⇒ app Sound Db
  "Quét để đăng nhập" (ADR-0008). DK2: chờ duyệt nhãn tín nhiệm. Dependabot npm (TS 7, vitest 5): cần `astro check` hỗ
  trợ TS 7 + `vitest-pool-workers` hỗ trợ vitest 5 trước khi nhận (PR #48 đã revert).
- [ ] **Việc 👤 có agent hỗ trợ** (phiếu 11 P1): Required reviewers ĐÃ BẬT (👤 chạy 25/11, AGENTS.md B.5), worktree sound-db-qa11 ĐÃ GỠ (bản sao
  `logs/qa/qa11-worktree-20261125/`), **QA-11 ĐÓNG** (👤 chấp nhận ~0,3 lõi; đo lại ở bản phát hành kế tiếp), Pro nghiệm thu, QR3 E2E,
  TalkBack. SignPath: đo 0/6 (25/11) ⇒ KHÔNG nộp.
- [ ] 👤 TalkBack thật: bật TalkBack, vuốt qua Đo mức khi đang đo - chỉ đọc vùng mức khi đổi, không đọc dồn (QA-05).
- [ ] **ƯU TIÊN 1 - Kiểm thử toàn diện trên smartphone thật qua adb** (5 phase: kết nối + smoke, chức năng từng tab,
  phi chức năng + bảo mật, sửa lỗi + chuẩn hoá mã, phát hành bản sửa). Kế hoạch + lệnh + tiêu chí:
  `logs/handover/20261117-06_ke-hoach-kiem-thu-smartphone-adb.md`. 👤 cần bật Gỡ lỗi không dây và chạy `adb pair`.
  Thêm: đo thời gian Argon2id (E2E1 rủi ro 2) + kiểm giao diện tiếng Anh trên máy thật. 23/11: Phase 1 xong; 24/11:
  Phase 2-3 xong trừ đăng nhập/đồng bộ + TalkBack nghe thật (👤); QA-07..10 đã sửa (PR #41), QA-11 mở. Phase 5: phát
  hành bản sửa (versionCode arm64 = số dựng + 2000, phải > 26114303 đang cài trên máy).
- [ ] 👤 Đăng nhập tsudev: ĐÃ HẾT TẮC (22:20 17/11) - `/auth/web/start` → `/oidc/auth` 303 → `/oidc/interaction/<uid>`
  307 → `tsudev.com/login` 200. Còn nghiệm thu bằng tài khoản tsudev thật của chủ dự án: đăng nhập web
  (sounddb.tsudev.com → Đăng nhập) + app, rồi đồng bộ hai thiết bị. Agent không có tài khoản ⇒ không tự làm được.
- [ ] 👤 Duyệt `xuat-ban` của linux-packages khi có run mới cho 26.11.2301.
- [ ] Phiếu V1 (khuôn phiên bản thống nhất): chờ `tsudev-standards` v3.7.0 ⇒ sync, bản chuyển tiếp phát hành cả
  tên tệp cũ + mới (`{os}-{arch}`, `SHA256SUMS.txt`), phiếu cho scoop-bucket + homebrew-tap. Kế hoạch: phiếu V1 mục 6.
- [ ] winget: PR vào microsoft/winget-pkgs (bộ phân loại từng chặn - để chủ dự án)

## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |

## Đã hoàn thành (mới nhất trên cùng)

- 05/12/2026 - phiên sound-db: **HD-0021 ĐÓNG** - nâng tsulink lên `v0.12.0` (SHA `808c630`; lỗi nội bộ Rust thành ngoại lệ Dart
  thay vì sập app, `onProgress` đúng thứ tự). App test 104 + `tsubak_native_test` 4/4 với .so thật. S6 vẫn chờ màn chung `tsumind_ui`.

- 04/12/2026 - phiên sound-db (S8): **Quyền lợi Pro trên thiết bị** (ADR-0010, phiếu HD-0013): `tsumind_ui` v0.14.0;
  `ProService` = `TsuLicenseStore` + Play Billing (`in_app_purchase_android`, chỉ bản `SOUNDDB_STORE=play`); nhập `.tsulic` tệp/dán/QR;
  công tắc hiện/ẩn huy hiệu; gỡ `AuthService`/đăng nhập/QR/scheme callback/`app_links`/`http`/`crypto`; lần mở đầu xoá
  `tsu.entitlements.*`, `tsu.installation_id`, refresh token. Máy chủ gỡ kênh RP + `/me/entitlements` + bảng `entitlements` (0005);
  web bỏ khối trạng thái Pro. Test: app 104, máy chủ 22. `revokedIds` rỗng (B.4). PR #89 merge `9c69c36`. **XK-0003 ĐÓNG "đã gỡ"**:
  xoá secret `RP_PRIVATE_JWK`, `shred` tệp khoá; tsumind XD-0005 XONG 05/12 (`rpPublicJwk` = NULL, không khách
  mua Pro theo tài khoản ⇒ không cần cấp `.tsulic`). HD-0013 mục 7 đã điền.

- 04/12/2026 - phiên sound-db-65: **S4 `.tsubak` XONG** (PR #88, squash): Cài đặt › Sao lưu và chuyển máy xuất/nhập Lịch sử +
  hiệu chuẩn qua tsulink ghim `v0.11.0` (SHA `3bfd5c5`, phiếu TL8 ĐÓNG); thêm nhánh lỗi `TsubakSourceChanged`/`TsubakCancelled`.
  CI xanh: 110 test + 4 test thư viện thật/vector chuẩn. GitGuardian (không bắt buộc) đỏ vì chuỗi giả ở `441d09d` - squash nên
  commit đó không vào main. Commit 22 phiếu `logs/handover` nhận được (phiếu CT0). XK-0003: khoá RP còn dùng ⇒ gỡ ở S8.

- 01/12/2026 - phiên sound-db: **MH1** - cài age 1.2.1 + minisign 0.12 (`~/.local/bin`, gói apt đã kiểm SHA-256); mật
  khẩu keystore chuyển sang `~/.config/tsumind/sound-db-upload.env`, ký thử trước/sau đạt (chứng chỉ `FE:18:…:62:CE`,
  không xoay); không bản sao bí mật trên ổ E/C. `docs/DEPLOYMENT.md` 4.1.

- 01/12/2026 - phiên sound-db: **XK4 ĐÓNG** - dev sinh lại `.dev.vars`; production chủ dự án chạy `wrangler secret put
  SESSION_SECRET` (01/12), kiểm `/api/v1/auth/status` 200. Phiếu nằm ngoài git (`.gitignore` mẫu `*secret*`).

- 01/12/2026 - phiên sound-db: **Phát hành 26.12.0101** (chủ dự án uỷ quyền duyệt): Release run 46636150928 - 13 tệp +
  `.intoto.jsonl`; Deploy 46446601874 (lượt cũ trong hàng đợi) rồi 46636041289 áp 0004 ✅, version 0e31d6b1. Kiểm
  production: `/api/v1/sessions` 404, `/api/v1/me` 401, `/tai-ve/` hiện 26.12.0101, không còn chữ đồng bộ đám mây.

- 01/12/2026 - phiên sound-db: **XK4 + S7 chuẩn bị** - sinh lại `.dev.vars` (XK4 phần dev); bản 26.12.0101 (pubspec
  26.12.0101+26120101, versionCode arm64 26122101 > 26114501). Xoay `SESSION_SECRET` production, huỷ lượt Deploy cũ
  46446601874, duyệt Deploy, đẩy thẻ phát hành: bộ phân loại quyền của Claude Code chặn ⇒ 👤 (lệnh ở phiếu XK4 mục 4).

- 01/12/2026 - phiên sound-db: **Phase S5** - Q2 chủ đề màu Pro: `TsuProThemePicker` ở Cài đặt › Giao diện, `withProTheme`
  chỉ đổi 16 vai trò nền/nhấn, `highContrastTheme` = bảng mặc định, lưu `setting.pro_theme`; màn mua thêm
  `ProBenefit.proTheme`. Test `pro_theme_test.dart` (5 chủ đề × Sáng/Tối, tương phản ≥ 4,5:1). analyze sạch, 93/93.
  S4 `.tsubak` CHỜ tsulink mở API Dart (phiếu `~/projects/tsulink/logs/handover/20261201-TB1_*`, điều phối đã nhận).
- 01/12/2026 - phiên sound-db: **Phase S2 + S3** - máy chủ bỏ `src/sync`, `/api/v1/sessions*`, `purge.ts`, migration
  0004 (DROP `records`, cột `users.rev`); test 35/35 (`account.test.ts` mới). Web: trang Tài khoản bỏ phần Phiên đo,
  trang Bảo mật theo 7.7 + Luật 91/2025; `check-dist` thêm cổng chặn chữ đồng bộ đám mây/phi lợi nhuận/BCT. README,
  ARCHITECTURE, THREAT_MODEL, SECURITY, AGENTS.md B.4/B.5 cập nhật. PR #79 tự merge theo ADR-0002 (`8889a2d`);
  CodeQL bắt regex lọc `<script>` ở `check-dist` ⇒ sửa cắt theo vị trí (AKB `LES-20261201-1500-19a8`).

- 01/12/2026 - phiên sound-db: **Phase S1** - app gỡ `SyncService` + chuỗi đồng bộ, màn TsuMIND Pro dùng
  `ProPurchaseSheet` (chỉ Q1), test 3.8 + N2. analyze sạch, test 81/81.
- 01/12/2026 - phiên sound-db: **Phase S0** - gộp PRO3 + SYN1 theo quyết định chủ dự án (Pro tự nguyện, chỉ Q1/Q2;
  dữ liệu chỉ ở thiết bị). ADR-0009 thay 0004/0005/0006; `docs/PLAN.md` S0-S7. PR #77 tự merge theo ADR-0002.

- 01/12/2026 - phiên sound-db: **UIF2** - `tsudev_ui` 0.4.0 ⇒ `tsumind_ui` 0.12.0; bỏ ProNotice (7.3) + màn chọn lối
  vào; Cài đặt › Tài khoản dùng `TsuAccountTile` + Quét để đăng nhập; `removeLegacyLocalKeys` lúc khởi động (LG4 phần
  app chưa đăng nhập). analyze sạch, test 80/80. Phiếu `logs/handover/20261201-UIF2_*` mục 2. PR #75 tự merge theo ADR-0002 (AM1) - mọi check xanh, `a66d556`; đã báo phiên `tsudev-ui-flutter-4c`.

- 25/11/2026 trưa - `sound-db-ff`: **Nghiệm thu 26.11.2501** trên SM-M325FV (SHA256 + 2 chứng thực, cài đè giữ Lịch sử
  2/2, Cài đặt 26.11.2501; `cpu_rate` release Đo mức 29-31). **QA-11 bước 4** (PR #68): lọc A/C/Z theo khối trùng bit,
  `RealFft` cho phổ + NSDF, phân vị một lượt, `instantDb` ⇒ bench x86 189 ⇒ 72 ms/giây âm; máy thật profile Đo mức
  34-38 ⇒ 31-32, Bộ chỉnh âm 72-77 ⇒ 59-65 (CHƯA < 30). **Scorecard Signed-Releases** (PR #69): `release.yml` đính
  `sound-db_<v>.intoto.jsonl`; đã đính bù cho Release 26.11.2501 (kiểm ngoại tuyến `--bundle` đạt). **UI2 + chuẩn
  v6.0.0** (PR #70, production run 45551877260): nền Sáng giấy, preload font + dự phòng đo khớp (CLS 0,049 ⇒ 0,0001,
  LCP 1876 ⇒ 1108 ms), bảng `/en/tai-ve/` 360 px, lưới thẻ 3 × 3, hoạ tiết tĩnh, quét production 96/96 đạt.
  **SignPath** đo 0/6 ⇒ không nộp (phiếu 20261113-02 mục 7). V1: scoop 26.11.1705, cask 26.11.2401, vẫn tên cũ.

- 25/11/2026 sáng - `sound-db-9d`: **QA-11 bước 3** (PR #62): hồ sơ CPU Dart máy thật qua VM service ⇒ dựng/vẽ 51 %,
  FFT phổ thừa 18 % ⇒ phổ chỉ tính đủ nhịp khi Phân tích hiển thị, Đo mức dựng theo phần (`select:`), lưới đồ thị tĩnh,
  số đo 10 Hz ⇒ Đo mức 72-83 ⇒ **32-38** jiffies/s (CHƯA < 30), Cài đặt 15. **SEC2** (PR #63): `/security/` + `/en/`
  (SSL Labs A+ 4/4, Observatory A+ 140, Scorecard 6.3, BP 100 %, PVR bật), `security.txt` mailto security@, cổng
  check-dist; production kiểm bằng nội dung. **Bản 26.11.2501** (PR #64, run 45510603646 đạt; SHA256 + 2 chứng thực +
  VirusTotal 0/10 tệp; cài đè máy thật CHƯA - adb rớt). Dependabot #57, #58 merge (0 check không đạt).

- 25/11/2026 rạng sáng - `sound-db-56` (máy thật SM-M325FV): **26.11.2401 nghiệm thu** - SHA256 + `gh attestation verify`
  đạt, cài đè gói chính giữ Lịch sử 2/2, Cài đặt hiện 26.11.2401. **QA-11**: đo theo luồng thấy chi phí chính là trang
  ẩn của IndexedStack dựng lại 20 lần/giây ⇒ `VisibleListenableBuilder` (PR #60): Cài đặt 88-92 ⇒ 18-19 jiffies/s, tab
  đang đo 88-93 ⇒ 69-76. Test trùng bit DSP (PR #59). Script đo `scripts/android/qa11-cpu.sh` + `thr.sh`. Nhận phiếu SEC2.

- 24/11/2026 tối - `sound-db-56` (tiếp `sound-db-f9`/`sound-db-10` bị tắt đột ngột): **Bản 26.11.2401** (PR #53, Release
  run 45409204596 đạt, Latest). **QA-11** (PR #54): hồ sơ CPU `packages/dsp-dart/tool/bench.dart` - `bandLevels` 51 %,
  dò cao độ 22 %; lập sẵn bảng dải octave + trọng số (126 762 giá trị trùng bit, `vectors.json` không đổi) + chỉ dò cao độ
  khi Bộ chỉnh âm hiển thị (`TickerMode` cho trang ẩn của IndexedStack) ⇒ x86 giảm ~75 %; còn đo máy thật. **Dependabot**
  npm bỏ qua TS ≥ 7, vitest ≥ 5 (PR #55). App 73 test.

- 24/11/2026 chiều - `sound-db-c9` (phiếu điều phối `20261124-QR1` bản sao repo, `-LG2`): **UI1** biểu tượng thanh điều
  hướng 1,19:1 → 4,45:1 (Sáng) / 1,21 → 6,21 (Tối), dùng `TsuNavTheme` của `tsudev_ui` v0.3.0, test đo tương phản (PR #44,
  #47). **Chuẩn v5.1.0** + cổng CI: `--fatal-infos`, cây sạch sau dựng, ngân sách JS web ≤ 170 KB (6,0 KB), APK ≤ 25 MB
  (21,6/23,1 MB) (PR #44); **knip** 6.44.2 + **cargo-machete** 0.9.2, xoá 2 mã chết (PR #46). **LG2** logo vector xoá nền,
  `favicon.svg`, icon hệ điều hành dựng từ SVG (hết nợ crop 704 px) + dấu hiệu TsuDEV trước liên kết tsudev.com (web +
  app); production đã deploy, ảnh Edge Sáng/Tối (PR #45). **QR3** đăng nhập QR vai thiết bị mới + `TsuSignInScreen`
  (PR #51, ADR-0008) sau khi tsudev mở khoá; E2E máy thật chờ 👤. **Sự cố 24/11 17:45**: vòng chờ CI ghi CỨNG số PR nên
  merge NHẦM Dependabot #48 (TS 7 + vitest 5, job web đỏ) ⇒ main đỏ; Deploy hỏng ở bước test TRƯỚC khi triển khai
  (production không đổi, đã kiểm). Revert PR #50 ⇒ CI + Deploy xanh (fe62191). Từ nay chờ/merge theo TÊN NHÁNH lấy từ
  `gh pr create`, chỉ merge khi 0 check không đạt.

- 24/11/2026 - `sound-db-c9` (PR #41): **SEC1 đóng**. **Tìm/lọc Lịch sử** app + web (không dấu, khoảng thời gian, DB v3 +
  migration 0003 `search_norm`; lệch chuẩn ghi AGENTS B.4). **QA-06 đóng, không đổi offset** (Chrome thu nguồn `MIC` nhạy
  hơn `UNPROCESSED` ~45-50 dB, một máy, không máy đo chuẩn). Phiếu 06 phần "CHƯA": sửa **QA-07** (Lịch sử không tự cập
  nhật), **QA-08** (chữ 2.0 + bàn phím: kết quả 0 px), **QA-09** (Máy phát ra nền lệch trạng thái), **QA-10** (nút Mở cài
  đặt khi từ chối quyền - đã thử trên máy); mở **QA-11** (đo dùng ~0,9 lõi CPU - DSP trên luồng chính); đo 24 phút RAM
  phẳng 187 MB; ĐẠT: Bộ chỉnh âm 440,0 Hz/0 cent, 360×640 dp, Cài đặt (Tối, ngoại tuyến, hiệu chuẩn), quyền
  "không hỏi lại" không crash. TalkBack thật cần 👤 nghe. SDB-V1: ba repo CHƯA chuyển; excavator scoop-bucket đỏ vì
  `tsudev-contact` (hash 404) ⇒ Scoop kẹt 26.11.1705.
  **Production đã deploy** (run 45325031102, migration 0003 ✅, phiên bản Worker 204c9fa7): lần đầu hỏng `7403` vì token
  Cloudflare cũ hết quyền ⇒ chủ dự án tạo token mới (thêm D1 Edit), nhận qua `tsu-nhan-bi-mat`; nghiệm thu DEPLOYMENT mục 3 đạt.

- 23/11/2026 - `sound-db-38`: **Bản 26.11.2302** (Latest, PR #39, run 45212957432 mọi job đạt gồm VirusTotal): QA-03,
  QA-04, QA-05. `sha256sum -c SHA256SUMS.txt` + `gh attestation verify` APK arm64 đạt. Tên cũ + chuẩn song song.

- 23/11/2026 - `sound-db-38`: **Kiểm thử máy thật Samsung SM-M325FV** (phiếu 06, PR #38): cài đè 26.11.2301 đạt (SHA256 +
  chứng thực, Lịch sử 0/0 → 2/2 giữ dữ liệu 21/11); Phase 1 số đo khởi động lạnh/RAM/nhịp vẽ/FrameTiming; âm chuẩn 1 kHz
  app đọc 1000,0 Hz; 1200 bản ghi đạt; Phase 3 backup/logcat/chết tiến trình đạt. Sửa **QA-03** (Tiếp tục xoá phiên),
  **QA-04** (Ticker ⇒ Timer, 80 → 20 khung/giây, build p99 60 → 3 ms), **QA-05** (vùng live chỉ báo vùng mức); mở
  **QA-06**. Bộ đo `integration_test` (hiệu năng, quy mô Lịch sử), bản profile `.profile` cài song song. SDB-V1: ba repo
  chưa chuyển tên tệp.

- 23/11/2026 - `sound-db-98`: **Bản 26.11.2301** (Latest, PR #36): QA-01 + QA-02, bản sắc v5.0.0; 5 nền tảng đạt,
  VirusTotal 0/73 mọi tệp, `sha256sum -c SHA256SUMS.txt` + `gh attestation verify` đạt; lần đầu phát hành thêm tên
  tệp chuẩn `{os}-{arch}` + `SHA256SUMS.txt` (phiếu V1 bước 2). **STD50 xong**: PR #34 (sync `.standards` v5.0.0,
  `data-product="sounddb"`, màu xanh vàng chanh, Space Grotesk, `--radius-control`) + PR #35 (trang chủ bố cục
  `do-luong` mặt đồng hồ trung tâm, hoạ tiết `song-am`, og-image mới, app `LevelDial`). Production đã deploy (đo:
  `data-product="sounddb"`, /tai-ve/ hiện 26.11.2301). PR #33 ghi kết quả QA 21/11 + AV1 đóng. adb: không có thiết bị.

- 21/11/2026 - Kiểm thử máy thật Samsung SM-M325FV qua adb (phiếu 06 Phase 1-2 một phần, phiên bị cắt ngang - kết quả
  ghi lại 23/11 ở phiếu 06 mục 6): **QA-01** Lịch sử trống vì SQLite máy không có JSON1 (PR #30), **QA-02** dải 1/3
  octave dưới 10 Hz (PR #31). **TR1-b**: hồ sơ OpenSSF Best Practices 16974, CONTRIBUTING tiếng Anh, fuzz lõi DSP (PR #32).
  AV1: VirusTotal 22/11 v26.11.1705 sạch 0/74 (`docs/store/antivirus.md`).

- 20/11/2026 - `sound-db-32`: **Đổi tên miền sang sound.tsudev.com** (ADR-0007, PR #24 bước A + #25 bước B, theo yêu cầu
  chủ dự án): một Worker gắn hai tên miền; sounddb.tsudev.com giữ VĨNH VIỄN (API cho app đã cài, `/auth/*` 307 về tên
  mới, trang tự chuyển qua `theme.js` + canonical); token nhận `iss` của cả hai tên; tsudev đã thêm callback mới (SDB2,
  đo 303). Loại `run_worker_first: true` (thử thật: mất `_headers`). Phiếu SDB1 sang tsusync (PR tsusync #7). GP1 2.1:
  kiểm mã micro đạt. adb: không có thiết bị.

- 20/11/2026 - `sound-db-67`: **i18n tiếng Anh** cho app + web (PR #22): ARB vi/en 202 khoá, lần đầu theo ngôn ngữ
  hệ thống (chưa hỗ trợ ⇒ en), Cài đặt → Ngôn ngữ, máy đã cài giữ vi; web `/en/*` + `lang.js` tự chọn lần đầu, hreflang,
  `/en/do/` qua Worker. Sửa tràn 12 px chân bảng ở màn 360 px. App 30 test, web check-dist kiểm điều khoản Pro vi + en.
  **Khoá RP `sounddb` trên tsudev đã đăng ký** (kênh trạng thái 200), phiếu PRO2 đóng; production D1 chưa có người dùng.
  **ADR-0006 + phiếu E2E1** (ĐỀ XUẤT): chuyển đồng bộ sang tsusync. adb: chưa có thiết bị ghép.

- 20/11/2026 - `sound-db-28`: **PRO1 + PRO2** (ADR-0005, quy ước v4.1.0): đồng bộ đám mây là TsuDEV Pro - gate
  `402 pro_required` ở máy chủ, quyền lợi qua kênh RP tsudev (`private_key_jwt`, đệm 24 giờ, JWS kiểm đủ), xoá có xác
  minh qua kênh trạng thái; app `tsudev_ui` v0.2.0 (không đẩy khi miễn phí, màn Pro/Ủng hộ, nhắc gia hạn 7.6, nhiều
  thiết bị 7.3, huy hiệu); web khối Gói Pro. Máy chủ 36 test, app 20 test. **LG1**: logo riêng Sound Db (PR #20) cho
  web + icon mọi nền tảng, dây chuyền `crop` bỏ dấu ✦.

- 17/11/2026 - Cài thử APK `sound-db_26.11.1705_x64-setup.apk` (SHA256 khớp) trên emulator Android 16 x86_64 (AVD
  `sounddb36`): cài đạt, versionName 26.11.1705 / versionCode 26115705, app mở màn Đo mức đúng giao diện, không lỗi
  Flutter/crash của app. Bấm Bắt đầu đo hiện hộp xin quyền micro. ANR chỉ của systemui/gms (máy quá tải). Emulator
  chạy qua `wsl.exe -e <script>` để nhận nhóm `kvm` mới cấp mà không phải khởi động lại phiên.

- 17/11/2026 - Scoop lên 26.11.1705 (excavator 44106910857 đạt; 403 rate limit lần trước là tạm thời). Phiếu V1: đã
  đối chiếu - thẻ, tiêu đề Release, phiên bản trong app/web, versionCode đúng khuôn; tên tệp + `SHA256SUMS` lệch, kế
  hoạch chuyển tiếp ở phiếu V1 mục 6. OIDC vẫn tắc (`tsudev.com/oidc/interaction/*` 404 lúc 21:45).

- 17/11/2026 - Bản 26.11.1705: APK Android ký số (arm64, x86_64) lần đầu; sửa `build.gradle.kts` (`java.util.Properties`
  không giải được trong khối android {} - job Android sẽ hỏng ngay lần ký thật). Khóa ký ở
  `~/.config/tsudev/android/` (600), 4 secret ở Environment `release`. Secret Cloudflare ở `production`; Deploy tự
  động khi đẩy main (run 44097415902 đạt nghiệm thu). Homebrew 26.11.1705. Phiếu `20261117-05`.

- 17/11/2026 - Kênh APT/DNF (pkg.tsudev.com) có Sound Db 26.11.1704; /tai-ve/ hiện lệnh từ catalog.json. scoop-bucket
  #17 merge (excavator đạt), Scoop + Homebrew ở 26.11.1704.

- 17/11/2026 - Bản 26.11.1704: bản Linux dựng trên ubuntu-22.04 (GLIBC cao nhất 2.34, có bước chặn hồi quy) - chạy
  được trên Debian 12/Ubuntu 22.04. linux-packages #30 đạt 12/12, đã merge; chờ duyệt xuất bản. Web đã deploy.
  Phiếu: `logs/handover/20261117-03_ban-giao-sua-glibc-linux-26.11.1704.md`.

- 17/11/2026 - Bản 26.11.1702 (sửa Lịch sử, đăng nhập không WebView, iOS mode đo lường). Scoop + Homebrew đã ở
  26.11.1702. Phiếu bàn giao cuối phiên: `logs/handover/20261117-02_ban-giao-phien-khoi-tao-sound-db.md`.

- 17/11/2026 - Scoop `tsudev-sound-db` (scoop-bucket#16, cài thử thật trên Windows đạt) và Homebrew cask (homebrew-tap#8, cài thử trên macOS đạt), tự cập nhật theo Release. iOS mode `.measurement`; CI thêm job dựng kiểm iOS + macOS (bắt buộc trong ruleset). `packaging/package.json`, khối Cài bằng lệnh trên /tai-ve/.

- 17/11/2026 - Đợt kiểm thử trình duyệt + app (Playwright, axe, test toàn app Flutter 2 cỡ màn hình). Lỗi đã sửa:
  (1) NGHIÊM TRỌNG: truy vấn Lịch sử dùng `json_extract(data, "$.started_at")` nháy kép - SQLite mới coi là tên
  cột, trang Lịch sử hỏng trên máy thật; (2) web: nội dung dính mép điện thoại (padding `... 0` đè lề `.khung`);
  (3) bảng điều khiển tràn ngang 111px do nhãn ẩn `.an-di` neo theo khung trang; (4) lệnh ghi lỗi không báo người
  dùng; (5) đua phản hồi khi bấm chuyển trang nhanh; (6) console 401 khi là khách (thêm `/api/v1/auth/status`);
  (7) `<pre>` không dùng được bàn phím; (8) app: nhãn tần số phổ đồ tràn 25px, chân bảng phân trang tràn 27px trên
  điện thoại, tra AppScope trong dispose(); (9) tạo plugin thu âm/phát lười. Đạt: header/footer nhất quán mọi trang,
  tên tài khoản hiển thị đúng 1 lần, chống XSS (nhãn/thiết bị chứa thẻ HTML hiển thị như chữ).

- 17/11/2026 - Bản phát hành 26.11.1701 (Windows/macOS/Linux) trên GitHub Releases, SHA256SUMS + chứng thực nguồn
  gốc (đã `gh attestation verify` đạt). CI 5 job xanh; ruleset `main-bao-ve`. Bỏ flutter_web_auth_2 (WebView nhúng):
  di động dùng app_links, desktop dùng vòng lặp 127.0.0.1. iOS/macOS dựng trên macos-26.

- 17/11/2026 - Repo `tsudev-org/sound-db` (Public, secret scanning + push protection + Dependabot). Production
  sounddb.tsudev.com: Worker `sound-db` + D1 `sound-db` (apac, id cfcceb24-...), secret đặt. Nghiệm thu: health ok,
  `/do/` một CSP có WASM, `/api/v1/me` 401, máy đo trên Chromium với tông 1 kHz -20 dBFS đọc 77,0 dB / 1,000 kHz.
  tsudev đã sửa host OIDC (#297) và thêm thẻ Sound Db ở tsudev.com/apps (#298). npm audit 0 lỗ hổng (overrides).

- 17/11/2026 - Khởi tạo toàn bộ dự án (agent-sound): lõi DSP Rust + WASM (12 test độ chính xác IEC), bản Dart khớp
  vector đối chiếu, app Flutter 5 nền tảng (APK Android dựng được, 7 test app), máy chủ Workers + D1 (17 test),
  website + máy đo trên trình duyệt (nghiệm thu đầu-cuối tông 1 kHz đọc đúng 77,0 dB), CI/CodeQL/deploy/release,
  tài liệu kiến trúc + 4 ADR.

## Quyết định quan trọng

- 17/11/2026 - Monorepo, Rust tham chiếu + Flutter + Astro + Workers/D1: `docs/adr/0001-*`
- 17/11/2026 - App dùng bản Dart khớp vector đối chiếu thay vì Rust FFI: `docs/adr/0002-*`
- 17/11/2026 - Đăng nhập đi qua máy chủ Sound Db (IdP tsudev dùng token mờ, tắt CORS, chưa có client native): `docs/adr/0003-*`
- 17/11/2026 - Đồng bộ ghi sau thắng, con trỏ `rev`: `docs/adr/0004-*`
- 20/11/2026 - TsuDEV Pro: gate 402 máy chủ, kênh RP, xoá có xác minh: `docs/adr/0005-*`
- 20/11/2026 - (ĐỀ XUẤT) Đồng bộ sang tsusync, mã hoá đầu cuối: `docs/adr/0006-*`
- 20/11/2026 - Tên miền chuẩn sound.tsudev.com, tên cũ giữ vĩnh viễn: `docs/adr/0007-*`
- 24/11/2026 - Đăng nhập QR: app chỉ làm vai thiết bị mới qua trình duyệt hệ thống, giữ ADR-0003: `docs/adr/0008-*`
- 17/11/2026 - Dùng logo tsudev chung cho tới khi có logo riêng được duyệt.

## Sự cố bảo mật

- (chưa có)
