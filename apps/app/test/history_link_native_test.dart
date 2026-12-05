// Đồng bộ Lịch sử qua thư viện tsulink THẬT (PLAN Phase S6, ADR-0011, LOCAL_SYNC.md mục 10): hai kho mã hoá trong một
// tiến trình, ghép đôi bằng QR, đồng bộ qua địa chỉ mạng nội bộ (loopback bị luật L1 chặn). Cần `SOUNDDB_TSULINK_LIB` như
// `tsubak_native_test.dart`:
//   SOUNDDB_TSULINK_LIB=$PWD/build/linux/x64/release/bundle/lib/libtsulink_dart.so flutter test test/history_link_native_test.dart
import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart' show ExternalLibrary;
import 'package:flutter_test/flutter_test.dart';
import 'package:sound_db/data/database.dart';
import 'package:sound_db/data/models.dart';
import 'package:sound_db/data/tsubak_archive.dart';
import 'package:sound_db/link/history_link.dart';
import 'package:sound_db/link/link_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tsulink/tsulink.dart';

MeasurementSession _session(String id, String label, int updatedMs, {bool deleted = false}) => MeasurementSession(
  id: id,
  startedAt: DateTime.utc(2026, 12, 5, 8),
  durationSeconds: 3,
  label: label,
  note: 'ghi chú có dấu',
  summary: {'laeq': 52.4, 'lcpeak': null},
  seriesLaeq: [51.0, 52.5, 53.7],
  thirdOctaveLzeq: {'1000': 40.5},
  calibrationOffsetDb: 118.2,
  deviceModel: 'SM-M325FV',
  platform: 'android',
  updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedMs, isUtc: true),
  deleted: deleted,
);

void main() {
  final lib = Platform.environment['SOUNDDB_TSULINK_LIB'];
  final skip = lib == null ? 'đặt SOUNDDB_TSULINK_LIB để chạy với thư viện tsulink thật' : null;
  late Directory root;

  setUpAll(() async {
    if (lib == null) return;
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await TsulinkArchive.initWith(ExternalLibrary.open(lib));
    root = await Directory.systemTemp.createTemp('sounddb-link-native-');
  });

  tearDownAll(() async {
    if (lib != null) await root.delete(recursive: true);
  });

  Future<(LocalStore, LinkNode, HistoryLink)> device(String name) async {
    final store = await LocalStore.openAt('${root.path}/$name.sqlite');
    final node = await LinkNode.openEncrypted(
      dataDir: '${root.path}/$name-link',
      app: LinkService.app,
      alias: 'Máy $name',
      schemaVersion: HistoryLink.wireVersion,
      identity: await generateIdentity(),
      storageKey: await generateStorageKey(),
    );
    return (store, node, HistoryLink(store, NodeRecords(node)));
  }

  test('ghép đôi QR, đồng bộ hai chiều, xung đột theo updated_at, xoá lan sang máy kia', () async {
    final ip = localIps().where((i) => !i.contains(':')).firstOrNull;
    if (ip == null) {
      markTestSkipped('máy không có địa chỉ IPv4 mạng nội bộ');
      return;
    }
    final (sa, a, la) = await device('a');
    final (sb, b, lb) = await device('b');
    expect(a.isEncrypted, isTrue);

    final host = await a.openPairingHost(port: 0);
    final uri = await host.qrUri(ips: [ip]);
    final accepted = host.acceptQr(cancel: LinkCancel());
    await b.joinQr(uri: uri, cancel: LinkCancel());
    await accepted;
    host.dispose();

    /// B phục vụ, A gọi - như màn: A đẩy trước rồi kéo sau, B kéo sau khi phục vụ xong (rồi đẩy lại bản sửa).
    Future<void> round() async {
      await la.push();
      await lb.push();
      final l = await b.listen(port: 0);
      final port = await l.port();
      final served = l.serveOne(wanted: [], onProgress: (_, _, _) {}, cancel: LinkCancel());
      await a.syncWith(
        peer: b.fingerprint,
        addr: '$ip:$port',
        wanted: [],
        onProgress: (_, _, _) {},
        cancel: LinkCancel(),
      );
      await served;
      l.dispose();
      await la.pull();
      await lb.pull();
    }

    Future<void> syncAll() async {
      for (var i = 0; i < 3; i++) {
        await round();
        if (!await la.needsRepair() && !await lb.needsRepair()) return;
      }
    }

    await sa.saveSession(_session('s1', 'Phòng khách', 1000));
    await sb.saveSession(_session('s2', 'Văn phòng', 1100));
    await syncAll();
    expect((await sb.getSession('s1'))!.label, 'Phòng khách');
    expect((await sa.getSession('s2'))!.label, 'Văn phòng');
    expect((await sb.getSession('s1'))!.note, 'ghi chú có dấu');

    // Sửa đồng thời: B sửa sau (3000) nhưng A ghi vào kho sau ⇒ cả hai vẫn giữ bản B.
    await sb.saveSession(_session('s1', 'Sửa ở B', 3000));
    await lb.push();
    await sa.saveSession(_session('s1', 'Sửa ở A', 2000));
    await syncAll();
    expect((await sa.getSession('s1'))!.label, 'Sửa ở B');
    expect((await sb.getSession('s1'))!.label, 'Sửa ở B');

    // Xoá ở A lan sang B.
    await sa.saveSession(_session('s2', 'Văn phòng', 5000, deleted: true));
    await syncAll();
    expect((await sb.getSession('s2'))!.deleted, isTrue);
    expect(await sb.countSessions(), 1);

    // Đồng bộ lại không tạo bản sao, không đổi gì.
    await syncAll();
    expect(await sa.countSessions(), 1);
    expect(await sb.countSessions(), 1);
  }, skip: skip);
}
