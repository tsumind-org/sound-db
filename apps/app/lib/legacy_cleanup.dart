import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Khoá trong kho bí mật hệ điều hành của đăng nhập cũ (ADR-0003, đã gỡ ở Phase S8 - ADR-0008): refresh token, hồ sơ,
/// mã thiết bị. App không còn tài khoản ⇒ xoá ở lần chạy đầu của bản mới (gọi lại vô hại).
const legacySecureKeys = ['sounddb.refresh_token', 'sounddb.user', 'sounddb.device_id', 'sounddb.last_online_ms'];

/// Xoá dấu vết đăng nhập cũ trong kho bí mật. Kho không mở được (Linux không có Secret Service) ⇒ bỏ qua.
Future<void> removeLegacySecureKeys([FlutterSecureStorage storage = const FlutterSecureStorage()]) async {
  for (final key in legacySecureKeys) {
    try {
      await storage.delete(key: key);
    } catch (_) {}
  }
}
