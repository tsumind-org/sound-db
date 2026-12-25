import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show TsuKeyValueStore;
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import '../data/database.dart';

/// Phiên bản app, CI truyền lúc dựng.
const appVersion = String.fromEnvironment('SOUNDDB_VERSION', defaultValue: '26.12.1101');

/// Trang tải bản mới.
const downloadPage = 'https://sound.tsumind.com/download/';

/// Kho `kv` của app làm chỗ đệm bản kê phiên bản.
class _KvStore implements TsuKeyValueStore {
  const _KvStore(this._store);
  final LocalStore _store;
  @override
  Future<String?> read(String key) => _store.getValue(key);
  @override
  Future<void> write(String key, String value) => _store.setValue(key, value);
  @override
  Future<void> delete(String key) => _store.removeValue(key);
}

/// Báo cho các màn đang giữ micro, loa hay cổng mạng rằng app đã bị khoá chờ cập nhật: lớp phủ chỉ chặn thao tác.
class UpdateLockScope extends InheritedNotifier<TsuUpdateGate> {
  const UpdateLockScope({super.key, required TsuUpdateGate gate, required super.child}) : super(notifier: gate);

  static bool lockedOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UpdateLockScope>()?.notifier?.isLocked ?? false;
}

/// Phần giữ camera hay cổng mạng: bị khoá thì gỡ khỏi cây để tự nhả, hết khoá thì dựng lại. Chỉ gọi `close()` từ ngoài
/// là chưa đủ, vì màn đồng bộ tự mở lại cổng khi app quay lại từ nền.
class ReleaseWhenLocked extends StatelessWidget {
  const ReleaseWhenLocked({super.key, required this.builder});
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => UpdateLockScope.lockedOf(context) ? const SizedBox.shrink() : builder(context);
}

/// Cổng bắt buộc cập nhật (APP_INTEGRITY 2.2). Mọi bản dựng hiện phát hành qua GitHub; bản cho cửa hàng phải truyền
/// `--dart-define=SOUNDDB_CHANNEL=<kênh>`.
TsuUpdateGate createUpdateGate(LocalStore store) => TsuUpdateGate(
  product: 'sounddb',
  channel: const String.fromEnvironment('SOUNDDB_CHANNEL', defaultValue: 'github'),
  platform: Platform.operatingSystem,
  version: appVersion,
  store: _KvStore(store),
);
