import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:tsulink/tsulink.dart';
import 'package:tsumind_ui/tsumind_ui.dart';
import 'package:tsumind_ui_link/tsumind_ui_link.dart';

import '../data/database.dart';
import '../data/tsubak_archive.dart';
import '../services/system_settings.dart';
import 'history_link.dart';
import 'history_link_controller.dart';

/// [LinkRecords] trên `LinkNode` thật.
class NodeRecords implements LinkRecords {
  NodeRecords(this.node);

  final LinkNode node;

  @override
  Future<String?> read(String table, String key) => node.read(table: table, key: key);

  @override
  Future<void> write(String table, String key, String valueJson) =>
      node.write(table: table, key: key, valueJson: valueJson);

  @override
  Future<List<LinkRecordChange>> changesAfter(int after, int limit) async => [
    for (final c in await node.changesAfter(after: after, limit: limit))
      (seq: c.seq, table: c.table, key: c.key, valueJson: c.valueJson),
  ];
}

/// Mở kho Tsu Link của Sound Db (ADR-0011) một lần, khi người dùng mở màn Đồng bộ thiết bị.
///
/// Danh tính thiết bị (chứng thư + khoá riêng ECDSA P-256) và khoá kho 32 byte (kho mã hoá - ADR-0007 của tsulink) nằm
/// trong kho bí mật hệ điều hành (AndroidKeyStore/DPAPI qua `flutter_secure_storage`); thư mục dữ liệu chỉ chứa bản mã.
class LinkService {
  LinkService({
    required this.store,
    required this.alias,
    this.secure = const FlutterSecureStorage(),
    Future<Directory> Function()? dataRoot,
  }) : _dataRoot = dataRoot ?? getApplicationSupportDirectory;

  final LocalStore store;

  /// Tên máy hiện cho máy kia (kiểu máy).
  final String alias;
  final FlutterSecureStorage secure;
  final Future<Directory> Function() _dataRoot;

  static const app = 'sounddb';
  static const identityKey = 'sounddb.link.identity';
  static const storageKeyKey = 'sounddb.link.storage_key';
  static const dirName = 'tsulink';

  Future<HistoryLinkController>? _controller;
  LinkNode? _node;

  /// Bộ điều khiển cho `TsuLinkSyncScreen`; lỗi mở ⇒ [TsuLinkException] (lần gọi sau thử lại).
  Future<HistoryLinkController> controller() => _controller ??= _open().catchError((Object e) {
    _controller = null;
    throw e is TsuLinkException ? e : TsuLinkException(TsuLinkException.storageKey, '$e');
  });

  Future<HistoryLinkController> _open() async {
    await TsulinkArchive.ready();
    final identity = await _identity();
    final key = await _storageKey();
    final dir = await _dir();
    final node = _node = await LinkNode.openEncrypted(
      dataDir: dir.path,
      app: app,
      alias: alias,
      schemaVersion: HistoryLink.wireVersion,
      identity: identity,
      storageKey: key,
    );
    return HistoryLinkController(
      inner: LinkNodeController(node: node, alias: alias),
      history: HistoryLink(store, NodeRecords(node)),
      setMulticast: SystemSettings.setMulticastLock,
    );
  }

  Future<Directory> _dir() async => Directory(p.join((await _dataRoot()).path, dirName));

  Future<LinkIdentity> _identity() async {
    final saved = await secure.read(key: identityKey);
    if (saved != null) {
      final j = jsonDecode(saved) as Map<String, Object?>;
      return LinkIdentity(certDer: base64Decode(j['cert']! as String), keyPkcs8Der: base64Decode(j['key']! as String));
    }
    final id = await generateIdentity();
    await secure.write(
      key: identityKey,
      value: jsonEncode({'v': 1, 'cert': base64Encode(id.certDer), 'key': base64Encode(id.keyPkcs8Der)}),
    );
    return id;
  }

  Future<List<int>> _storageKey() async {
    final saved = await secure.read(key: storageKeyKey);
    if (saved != null) return base64Decode(saved);
    // Khoá mới mà thư mục còn kho mã hoá cũ (kho bí mật bị xoá) ⇒ không mở được; bỏ kho cũ, ghép đôi lại.
    final dir = await _dir();
    if (dir.existsSync()) await dir.delete(recursive: true);
    final key = await generateStorageKey();
    await secure.write(key: storageKeyKey, value: base64Encode(key));
    return key;
  }

  /// "Xoá dữ liệu cục bộ": đóng kho, xoá kho Tsu Link (bản sao Lịch sử, thiết bị đã ghép) và danh tính, để lần đồng bộ
  /// sau không kéo lại phiên đã xoá từ kho cũ.
  Future<void> wipe() async {
    final c = _controller;
    _controller = null;
    if (c != null) {
      try {
        await (await c).close();
      } catch (_) {}
    }
    _node?.dispose();
    _node = null;
    try {
      final dir = await _dir();
      if (dir.existsSync()) await dir.delete(recursive: true);
    } catch (_) {
      // Chưa từng mở Đồng bộ thiết bị trên nền tảng này (hoặc test không có path_provider): không có kho để xoá.
    }
    for (final k in const [identityKey, storageKeyKey]) {
      try {
        await secure.delete(key: k);
      } catch (_) {}
    }
  }
}
