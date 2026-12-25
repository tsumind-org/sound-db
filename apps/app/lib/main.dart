import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import 'app.dart';
import 'app_scope.dart';
import 'data/database.dart';
import 'data/legacy_dir.dart';
import 'legacy_cleanup.dart';
import 'services/measurement.dart';
import 'services/settings.dart';
import 'services/update_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Windows: chép dữ liệu từ %APPDATA%\TsuDEV của bản trước TRƯỚC mọi truy cập lưu trữ (INSTALL_LOCATIONS.md mục 6). // TMNC-EXCEPTION
  // Lỗi ⇒ dừng ở màn lỗi, KHÔNG tạo CSDL mới (sẽ bỏ rơi dữ liệu cũ, vẫn còn nguyên ở thư mục cũ).
  try {
    await migrateLegacyAppDir();
  } on Object catch (e) {
    debugPrint('Chuyển thư mục dữ liệu thất bại: ${e.runtimeType}');
    runApp(const _MigrationErrorApp());
    return;
  }
  final store = await LocalStore.open();
  final settings = Settings(store);
  await settings.load();
  await removeLegacyProKeys(store);
  final services = AppServices(
    store: store,
    settings: settings,
    measurement: MeasurementController(settings),
    deviceModel: await _deviceModel(),
  );
  final gate = createUpdateGate(store);
  TsuGateBackObserver(gate).attach(); // trước runApp, để nút Quay lại vào lớp khoá trước
  runApp(SoundDbApp(services: services, updateGate: gate));
  // Không tài khoản (ADR-0008): xoá token đăng nhập cũ trong kho bí mật. Dữ liệu đo KHÔNG rời thiết bị (ADR-0009).
  unawaited(removeLegacySecureKeys());
}

Future<String> _deviceModel() async {
  try {
    final info = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final a = await info.androidInfo;
      return '${a.manufacturer} ${a.model}';
    }
    if (Platform.isIOS) return (await info.iosInfo).utsname.machine;
    if (Platform.isMacOS) return (await info.macOsInfo).model;
    if (Platform.isWindows) return (await info.windowsInfo).productName;
    if (Platform.isLinux) return (await info.linuxInfo).prettyName;
  } catch (_) {}
  return Platform.operatingSystem;
}

/// Màn lỗi tối giản khi chép dữ liệu thất bại: dữ liệu cũ còn nguyên, mở lại app để thử lại.
class _MigrationErrorApp extends StatelessWidget {
  const _MigrationErrorApp();

  @override
  Widget build(BuildContext context) => const MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Không chuyển được dữ liệu sang thư mục mới. Dữ liệu cũ còn nguyên. '
            'Hãy đóng và mở lại ứng dụng; nếu vẫn lỗi, kiểm tra dung lượng ổ đĩa.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}
