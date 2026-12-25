import 'dart:io';

import 'package:tsumind_ui/tsumind_ui.dart' show TsuKeyValueStore;
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import '../data/database.dart';

/// Phiên bản app, CI truyền lúc dựng.
const appVersion = String.fromEnvironment('SOUNDDB_VERSION', defaultValue: '26.12.1101');

/// Trang tải bản mới.
const downloadPage = 'https://sound.tsumind.com/tai-ve/';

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

/// Cổng bắt buộc cập nhật (APP_INTEGRITY 2.2). Mọi bản dựng hiện phát hành qua GitHub; bản cho cửa hàng phải truyền
/// `--dart-define=SOUNDDB_CHANNEL=<kênh>`.
TsuUpdateGate createUpdateGate(LocalStore store) => TsuUpdateGate(
  product: 'sounddb',
  channel: const String.fromEnvironment('SOUNDDB_CHANNEL', defaultValue: 'github'),
  platform: Platform.operatingSystem,
  version: appVersion,
  store: _KvStore(store),
);
