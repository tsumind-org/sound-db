# Hướng dẫn phát triển - Sound Db

> Theo mẫu bộ quy ước (`TESTING_QUALITY.md` mục 9, ADR-0009 mục 2.2.1).

## 1. Target phát hành

- Windows: **`x64`** (một target). Máy Windows 11 ARM chạy bản x64 qua lớp giả lập Prism.
- Ngoại lệ ARM64: **không có**.
- Android: APK theo ABI (`arm64-v8a` là gói chính) - không liên quan target Windows.

## 2. Vòng lặp nhanh (Debug, tiến trình x64)

| Phần | Lệnh |
| --- | --- |
| App Flutter | `flutter run -d windows` (trước phát hành chạy thử gói x64 do CI dựng) |
| Lõi DSP | `cargo test -p sounddb-dsp && (cd packages/dsp-dart && dart test)` |
| Web + máy chủ | `npx npm@11 install && npm test && npm run build` |

Test app: `(cd apps/app && flutter test)`. Cổng quy ước: `./scripts/check-standards.sh`.

## 3. Chạy tay kiến trúc phụ

CI không dựng Windows ARM64. Workflow macOS/iOS/Linux đã xoá (ADR-0009); khôi phục khi chủ dự án ấn định lịch: `git show <commit>:<đường dẫn>`.

## 4. Độ chính xác

Sản phẩm không chuyển đổi/xuất định dạng tệp mẫu ⇒ không áp dụng bộ so sánh trước/sau. Độ chính xác DSP: bản Rust là tham chiếu, Dart phải khớp
`conformance/vectors.json` (xem `AGENTS.md` B.5).
