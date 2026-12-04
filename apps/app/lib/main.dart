import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'app_scope.dart';
import 'data/database.dart';
import 'legacy_cleanup.dart';
import 'pro/pro_service.dart';
import 'services/measurement.dart';
import 'services/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  final settings = Settings(store);
  await settings.load();
  final pro = ProService(store, offline: () => settings.offlineMode);
  await pro.load();
  final services = AppServices(
    store: store,
    settings: settings,
    measurement: MeasurementController(settings),
    pro: pro,
    deviceModel: await _deviceModel(),
  );
  runApp(SoundDbApp(services: services));
  // Không tài khoản (ADR-0008): xoá token đăng nhập cũ trong kho bí mật; quyền lợi Pro đọc từ `.tsulic` + cửa hàng (bản
  // Play). Dữ liệu đo KHÔNG rời thiết bị (ADR-0009). Nhắc gia hạn 7.6 do HomeShell hiện sau khi quyền lợi đã làm mới.
  unawaited(removeLegacySecureKeys());
  unawaited(pro.refresh());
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
