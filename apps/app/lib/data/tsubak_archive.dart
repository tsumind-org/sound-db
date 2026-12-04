import 'package:flutter/foundation.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:tsulink/tsulink.dart';

import 'backup.dart';

/// [BackupArchive] trên lõi Rust `tsulink` (ADR-0002 của tsulink: zip + libsodium secretstream XChaCha20-Poly1305,
/// Argon2id 64 MiB/3 lượt, NFKC). Argon2id chạy ở luồng nền của flutter_rust_bridge - không chặn giao diện.
class TsulinkArchive implements BackupArchive {
  static Future<void>? _init;

  /// Nạp thư viện gốc một lần, chỉ khi người dùng thật sự xuất/nhập (khởi động app không trả giá).
  static Future<void> _ready() =>
      _init ??= RustLib.init().catchError((Object e) {
        _init = null;
        throw BackupException(BackupFailure.io, 'tsulink: $e');
      });

  /// Test chạy trên máy dev/CI nạp `.so` dựng sẵn thay vì bản cargokit đóng gói theo app.
  @visibleForTesting
  static Future<void> initWith(ExternalLibrary library) =>
      _init = RustLib.init(externalLibrary: library);

  @override
  int get minPasswordLength => 10; // = tsubakMinPasswordLength (ADR-0002 mục 3); hàm gốc cần thư viện đã nạp.

  @override
  Future<bool> isEncrypted(String path, {required String app}) => _guard(
    () async {
      final info = await tsubakInspect(path);
      if (info.app != app) throw const BackupException(BackupFailure.otherApp);
      return info.encrypted;
    },
  );

  @override
  Future<void> write(
    String outPath, {
    required String app,
    required int schemaVersion,
    required Map<String, Uint8List> files,
    String? password,
  }) => _guard(() async {
    await tsubakWrite(
      app: app,
      schemaVersion: schemaVersion,
      entries: [
        for (final e in files.entries) TsubakSource(path: e.key, data: e.value),
      ],
      password: password,
      outPath: outPath,
    );
  });

  @override
  Future<BackupContent> read(
    String path, {
    required String app,
    String? password,
  }) => _guard(() async {
    final b = await tsubakRead(path: path, app: app, password: password);
    return (
      schemaVersion: b.manifest.schemaVersion,
      files: {for (final e in b.entries) e.path: e.data},
    );
  });

  static Future<T> _guard<T>(Future<T> Function() body) async {
    await _ready();
    try {
      return await body();
    } on TsubakException catch (e) {
      throw BackupException(switch (e) {
        TsubakWrongPassword() => BackupFailure.wrongPassword,
        TsubakPasswordTooShort() => BackupFailure.passwordTooShort,
        TsubakWrongApp() => BackupFailure.otherApp,
        TsubakUnsupportedVersion() => BackupFailure.newerVersion,
        // SourceChanged/Cancelled (tsulink 0.9+): app ghi từ bộ nhớ, không huỷ giữa chừng - nếu có thì coi như lỗi
        // tạm thời, người dùng thử lại.
        TsubakIo() ||
        TsubakDestinationUnavailable() ||
        TsubakSourceChanged() ||
        TsubakCancelled() => BackupFailure.io,
        TsubakNotTsubak() ||
        TsubakUnsafePath() ||
        TsubakTooLarge() ||
        TsubakChecksumMismatch() ||
        TsubakDuplicatePath() ||
        TsubakCorrupt() ||
        TsubakInvalidArgument() ||
        TsubakOther() => BackupFailure.notBackup,
      }, e.message);
    }
  }
}
