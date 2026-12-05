// Đồng bộ Lịch sử qua Tsu Link (PLAN Phase S6, ADR-0011, LOCAL_SYNC.md mục 10 phần CRDT): kho tsulink giả trong bộ nhớ
// (LWW theo mốc ghi như HLC của tsulink) - mạng, ghép đôi, mật mã thật kiểm ở `history_link_native_test.dart`.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sound_db/data/database.dart';
import 'package:sound_db/data/models.dart';
import 'package:sound_db/link/history_link.dart';
import 'package:sound_db/link/history_link_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

int _clock = 0;

/// Kho bản ghi giả: mỗi khoá giữ (giá trị, mốc); nhật ký đánh số tăng dần như `changes_after`.
class FakeRecords implements LinkRecords {
  final rows = <String, ({String value, int hlc})>{};
  final log = <LinkRecordChange>[];
  int writes = 0;

  void _put(String table, String key, String value, int hlc) {
    rows['$table/$key'] = (value: value, hlc: hlc);
    log.add((seq: log.length + 1, table: table, key: key, valueJson: value));
  }

  @override
  Future<String?> read(String table, String key) async => rows['$table/$key']?.value;

  @override
  Future<void> write(String table, String key, String valueJson) async {
    writes++;
    _put(table, key, valueJson, ++_clock);
  }

  @override
  Future<List<LinkRecordChange>> changesAfter(int after, int limit) async =>
      log.where((c) => c.seq > after).take(limit).toList();

  /// Một phiên đồng bộ hai chiều: mỗi khoá lấy bản có mốc lớn hơn.
  static void sync(FakeRecords a, FakeRecords b) {
    for (final (from, to) in [(a, b), (b, a)]) {
      for (final e in from.rows.entries) {
        final mine = to.rows[e.key];
        if (mine == null || mine.hlc < e.value.hlc) {
          final i = e.key.indexOf('/');
          to._put(e.key.substring(0, i), e.key.substring(i + 1), e.value.value, e.value.hlc);
        }
      }
    }
  }
}

MeasurementSession _session(String id, String label, {required int updatedMs, bool deleted = false}) =>
    MeasurementSession(
      id: id,
      startedAt: DateTime.utc(2026, 12, 5, 8),
      durationSeconds: 3,
      label: label,
      note: '',
      summary: {'laeq': 52.4, 'lcpeak': null},
      seriesLaeq: [51.0, 52.5, 53.7],
      thirdOctaveLzeq: {'1000': 40.5},
      calibrationOffsetDb: 118.2,
      deviceModel: 'SM-M325FV',
      platform: 'android',
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedMs, isUtc: true),
      deleted: deleted,
    );

class _Device {
  _Device(this.store) : records = FakeRecords() {
    link = HistoryLink(store, records);
  }

  final LocalStore store;
  final FakeRecords records;
  late final HistoryLink link;

  static Future<_Device> open() async =>
      _Device(await LocalStore.openAt('${Directory.systemTemp.createTempSync('sounddb-link').path}/db.sqlite'));

  Future<MeasurementSession?> get(String id) => store.getSession(id);
}

/// Đồng bộ như bộ điều khiển làm: đẩy, trao đổi, kéo; còn bản cần đẩy lại ⇒ thêm vòng (tối đa
/// [HistoryLinkController.maxRounds]).
Future<void> _syncAll(_Device a, _Device b) async {
  for (var round = 0; round < HistoryLinkController.maxRounds; round++) {
    await a.link.push();
    await b.link.push();
    FakeRecords.sync(a.records, b.records);
    await a.link.pull();
    await b.link.pull();
    if (!await a.link.needsRepair() && !await b.link.needsRepair()) return;
  }
}

class _FakeInner implements TsuLinkController {
  final events = <String>[];
  final innerChanges = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => innerChanges.stream;

  @override
  Future<TsuLinkSelf> open() async {
    events.add('open');
    return const TsuLinkSelf(alias: 'A', fingerprint: 'AA');
  }

  @override
  Future<void> close() async => events.add('close');

  @override
  Stream<TsuLinkProgress> sync(String fingerprint, {TsuLinkCancel? cancel}) async* {
    events.add('sync');
    yield const TsuLinkProgress(item: 'session', done: 1, total: 1);
  }

  @override
  Future<List<TsuLinkDevice>> devices() async => const [];

  @override
  Future<bool> removeDevice(String fingerprint) async => true;

  @override
  Future<TsuLinkHost> startHost() => throw UnimplementedError();

  @override
  Future<TsuLinkDevice> joinQr(String uri, {TsuLinkCancel? cancel}) => throw UnimplementedError();

  @override
  Stream<TsuLinkPeer> discover({TsuLinkCancel? cancel}) => const Stream.empty();

  @override
  Future<TsuLinkSas> joinSas(TsuLinkPeer peer, {TsuLinkCancel? cancel}) => throw UnimplementedError();
}

/// Ghi lại thứ tự push/pull quanh bộ điều khiển.
class _TracingRecords extends FakeRecords {
  _TracingRecords(this.events);

  final List<String> events;

  @override
  Future<List<LinkRecordChange>> changesAfter(int after, int limit) {
    events.add('pull');
    return super.changesAfter(after, limit);
  }
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('lần đẩy đầu gửi MỌI phiên (cả phiên nhập trước đó, dirty = 0), lần sau không gửi lại', () async {
    final a = await _Device.open();
    await a.store.saveSession(_session('s1', 'Phòng ngủ', updatedMs: 1000));
    await a.store.applyRemoteAll([
      SyncRecord(
        kind: 'session',
        id: 'old',
        updatedAt: 500,
        deleted: false,
        data: _session('old', 'Cũ', updatedMs: 500).toData(),
      ),
    ]);
    expect(await a.link.push(), 2);
    expect(a.records.rows.keys, containsAll(['session/s1', 'session/old']));
    expect(await a.link.push(), 0);
    expect(a.records.writes, 2);
  });

  test('hồ sơ hiệu chuẩn KHÔNG đi qua Tsu Link (gắn micro từng máy)', () async {
    final a = await _Device.open();
    await a.store.saveCalibration(
      CalibrationProfile(id: 'c1', name: 'Micro trong', offsetDb: 1.5, method: 'manual', updatedAt: DateTime.utc(2026)),
    );
    await a.link.push();
    expect(a.records.rows, isEmpty);
  });

  test('phiên lưu ở máy A sang máy B; B không đẩy ngược bản vừa nhận', () async {
    final a = await _Device.open();
    final b = await _Device.open();
    await a.store.saveSession(_session('s1', 'Quán cà phê', updatedMs: 1000));
    await _syncAll(a, b);
    expect((await b.get('s1'))!.label, 'Quán cà phê');
    expect((await b.get('s1'))!.dirty, isFalse);
    final before = b.records.writes;
    await b.link.push();
    expect(b.records.writes, before);
  });

  test('hai máy sửa cùng phiên ngoại tuyến ⇒ cả hai giữ bản sửa SAU (updated_at), kể cả khi bản cũ ghi sau', () async {
    final a = await _Device.open();
    final b = await _Device.open();
    await a.store.saveSession(_session('s1', 'Gốc', updatedMs: 1000));
    await _syncAll(a, b);
    // B sửa sau nhưng A đẩy sau (mốc tsulink của A lớn hơn, kho chung giữ bản của A) - vòng sửa đưa bản B về.
    await b.store.saveSession(_session('s1', 'Sửa ở B', updatedMs: 3000));
    await b.link.push();
    await a.store.saveSession(_session('s1', 'Sửa ở A', updatedMs: 2000));
    await _syncAll(a, b);
    expect((await a.get('s1'))!.label, 'Sửa ở B');
    expect((await b.get('s1'))!.label, 'Sửa ở B');
    expect(HistoryLink.decodeWire('s1', a.records.rows['session/s1']!.value)!.data['label'], 'Sửa ở B');
    expect(await a.link.needsRepair(), isFalse);
    expect(await b.link.needsRepair(), isFalse);
  });

  test('xoá và sửa đồng thời ⇒ theo mốc: xoá sau thắng sửa trước', () async {
    final a = await _Device.open();
    final b = await _Device.open();
    await a.store.saveSession(_session('s1', 'Gốc', updatedMs: 1000));
    await _syncAll(a, b);
    await b.store.saveSession(_session('s1', 'Sửa', updatedMs: 3500));
    await a.store.saveSession(_session('s1', 'Gốc', updatedMs: 4000, deleted: true));
    await _syncAll(a, b);
    expect((await a.get('s1'))!.deleted, isTrue);
    expect((await b.get('s1'))!.deleted, isTrue);
    // Bia mộ không mang nội dung phiên.
    expect(jsonDecode(a.records.rows['session/s1']!.value)['data'], isEmpty);
  });

  test('phiên nhập từ .tsubak sau lần đẩy đầu vẫn được đẩy', () async {
    final a = await _Device.open();
    await a.link.push();
    await a.store.applyRemoteAll([
      SyncRecord(
        kind: 'session',
        id: 'bak',
        updatedAt: 700,
        deleted: false,
        data: _session('bak', 'Từ tệp', updatedMs: 700).toData(),
      ),
    ], pending: true);
    expect(await a.link.push(), 1);
  });

  test('bản ghi hỏng từ máy khác bị bỏ qua, không làm hỏng Lịch sử, vẫn kéo tiếp', () async {
    final a = await _Device.open();
    final good = HistoryLink.encodeWire(
      SyncRecord(
        kind: 'session',
        id: 'ok',
        updatedAt: 10,
        deleted: false,
        data: _session('ok', 'Tốt', updatedMs: 10).toData(),
      ),
    );
    final r = a.records;
    r._put('session', 'x1', '{không phải json', 1);
    r._put('session', 'x2', jsonEncode({'v': 2, 'updated_at': 1, 'deleted': false, 'data': {}}), 2);
    r._put(
      'session',
      'x3',
      jsonEncode({
        'v': 1,
        'updated_at': 1,
        'deleted': false,
        'data': {'label': 42},
      }),
      3,
    );
    r._put(
      'session',
      'x4',
      jsonEncode({
        'v': 1,
        'updated_at': 1,
        'deleted': false,
        'data': {
          'series': {'laeq': List.filled(MeasurementSession.maxSeriesPoints + 1, 50.0)},
        },
      }),
      4,
    );
    r._put('session', 'y' * 65, good, 5);
    r._put('khac', 'ok', good, 6);
    r._put('session', 'ok', good, 7);
    expect(await a.link.pull(), 1);
    expect(await a.store.countSessions(), 1);
    expect(await a.store.getValue(HistoryLink.pulledSeqKey), '7');
  });

  test('kéo theo trang (> 500 thay đổi) và nhớ số thứ tự đã kéo', () async {
    final a = await _Device.open();
    for (var i = 0; i < 1203; i++) {
      a.records._put(
        'session',
        'p$i',
        HistoryLink.encodeWire(
          SyncRecord(
            kind: 'session',
            id: 'p$i',
            updatedAt: 1,
            deleted: false,
            data: _session('p$i', 'P$i', updatedMs: 1).toData(),
          ),
        ),
        i,
      );
    }
    expect(await a.link.pull(), 1203);
    expect(await a.link.pull(), 0);
    expect(await a.store.getValue(HistoryLink.pulledSeqKey), '1203');
  });

  test('bộ điều khiển: giữ multicast khi mở, đẩy trước/kéo sau khi đồng bộ, kéo trước khi báo màn', () async {
    final store = await LocalStore.openAt('${Directory.systemTemp.createTempSync('sounddb-link').path}/db.sqlite');
    final events = <String>[];
    final records = _TracingRecords(events);
    final inner = _FakeInner();
    final c = HistoryLinkController(
      inner: inner,
      history: HistoryLink(store, records),
      setMulticast: (hold) async => events.add(hold ? 'lock' : 'unlock'),
    );
    await store.saveSession(_session('s1', 'A', updatedMs: 1));
    await c.open();
    expect(events.first, 'lock');
    expect(records.rows, contains('session/s1'));

    inner.events.clear();
    events.clear();
    await c.sync('BB').toList();
    expect(inner.events, ['sync']);
    expect(events, ['pull']);

    events.clear();
    final notified = c.changes.first;
    inner.innerChanges.add(null);
    await notified;
    expect(events, ['pull']);

    // Bộ giả không đặt được quyền ⇒ trả false, không ném.
    expect(await c.setDeviceAccess('BB', TsuLinkAccess.readWrite), isFalse);

    events.clear();
    inner.events.clear();
    await c.close();
    expect(inner.events, ['close']);
    expect(events, ['unlock']);
  });
}
