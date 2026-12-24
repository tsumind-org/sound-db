import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import 'data/database.dart';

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

/// Khoá trong kho cục bộ của gói Pro và quyền lợi qua tài khoản, đã bỏ hẳn (ADR-0012): giấy phép, huy hiệu, chủ đề màu, nhắc gia hạn.
const legacyProKeys = [
  legacyProNoticeKey,
  ...legacySignInReminderKeys,
  'tsu.entitlements.jws',
  'tsu.entitlements.jwks',
  'tsu.installation_id',
  'tsu.dpop.key',
  'tsu.licenses',
  'tsu.pro_expired.notified_until',
  'tsu.pro_renewal.seen_pro_until',
  'sounddb.badge_display',
  'setting.pro_theme',
];

/// Xoá dấu vết gói Pro ở lần chạy đầu của bản mới (gọi lại vô hại).
Future<void> removeLegacyProKeys(LocalStore store) async {
  for (final key in legacyProKeys) {
    await store.removeValue(key);
  }
}
