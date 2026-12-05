import 'package:flutter/widgets.dart';

import 'data/backup.dart';
import 'data/database.dart';
import 'data/tsubak_archive.dart';
import 'link/link_service.dart';
import 'pro/pro_service.dart';
import 'services/measurement.dart';
import 'services/settings.dart';

/// Gói các dịch vụ dùng chung cho cây widget (không dùng thư viện quản lý
/// trạng thái ngoài: ít phụ thuộc = ít bề mặt chuỗi cung ứng).
class AppServices {
  AppServices({
    required this.store,
    required this.settings,
    required this.measurement,
    required this.pro,
    required this.deviceModel,
    BackupArchive? backupArchive,
    LinkService? link,
  }) : backup = BackupService(store, backupArchive ?? TsulinkArchive()),
       link = link ?? LinkService(store: store, alias: deviceModel);

  final LocalStore store;
  final Settings settings;
  final MeasurementController measurement;
  final ProService pro;
  final String deviceModel;

  /// Xuất/nhập `.tsubak` (Cài đặt › Sao lưu, PLAN Phase S4).
  final BackupService backup;

  /// Đồng bộ Lịch sử với máy đã ghép đôi qua mạng nội bộ (Cài đặt › Đồng bộ thiết bị, Phase S6, ADR-0011).
  final LinkService link;
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.services;

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
