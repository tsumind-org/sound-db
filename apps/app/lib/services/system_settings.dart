import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Mở trang cài đặt của app trong hệ điều hành (QA-10: quyền micro bị từ chối "không hỏi lại").
/// Chỉ Android có kênh gốc (`MainActivity.kt`); nền tảng khác trả `false` để giao diện ẩn nút.
class SystemSettings {
  static const _channel = MethodChannel('com.tsudev.sounddb/system');

  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<bool> openAppSettings() async {
    if (!supported) return false;
    try {
      await _channel.invokeMethod<void>('openAppSettings');
      return true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Android lọc gói multicast trên Wi-Fi khi app không giữ `MulticastLock` ⇒ khám phá Tsu Link không thấy máy nào.
  /// Giữ CHỈ khi màn Đồng bộ thiết bị mở (LOCAL_SYNC L4); nền tảng khác không cần.
  static Future<void> setMulticastLock(bool hold) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>(hold ? 'acquireMulticast' : 'releaseMulticast');
    } on PlatformException {
      // Thiếu quyền/không có Wi-Fi: khám phá có thể không thấy máy, vẫn ghép đôi được qua địa chỉ trong mã QR.
    } on MissingPluginException {
      // Test không có kênh gốc.
    }
  }
}
