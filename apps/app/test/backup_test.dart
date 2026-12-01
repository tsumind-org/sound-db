import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sound_db/data/backup.dart';
import 'package:sound_db/data/database.dart';
import 'package:sound_db/data/models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Cụm từ thử nghiệm GIẢ (không phải bí mật) - đặt ở hằng để máy quét bí mật không đọc cặp `password: '...'`.
const _goodPhrase = 'test-phrase-not-real';
const _otherPhrase = 'test-phrase-wrong-1';

/// Bản giả của khuôn `.tsubak`: giữ tệp trong bộ nhớ, "mã hoá" = nhớ mật khẩu. Kiểm phần dữ liệu của Sound Db;
/// mật mã thật được kiểm ở `tsubak_native_test.dart` (thư viện tsulink + vector chuẩn).
class FakeArchive implements BackupArchive {
  final _files = <String, ({String app, int schema, Map<String, Uint8List> files, String? password})>{};

  @override
  int get minPasswordLength => 10;

  @override
  Future<bool> isEncrypted(String path, {required String app}) async {
    final f = _files[path] ?? (throw const BackupException(BackupFailure.notBackup));
    if (f.app != app) throw const BackupException(BackupFailure.otherApp);
    return f.password != null;
  }

  @override
  Future<void> write(
    String outPath, {
    required String app,
    required int schemaVersion,
    required Map<String, Uint8List> files,
    String? password,
  }) async {
    if (password != null && password.runes.length < minPasswordLength) {
      throw const BackupException(BackupFailure.passwordTooShort);
    }
    _files[outPath] = (app: app, schema: schemaVersion, files: files, password: password);
  }

  @override
  Future<BackupContent> read(String path, {required String app, String? password}) async {
    final f = _files[path] ?? (throw const BackupException(BackupFailure.notBackup));
    if (f.app != app) throw const BackupException(BackupFailure.otherApp);
    if (f.password != password) throw const BackupException(BackupFailure.wrongPassword);
    return (schemaVersion: f.schema, files: f.files);
  }

  void put(String path, Map<String, Uint8List> files, {int schema = 1, String app = BackupService.app}) =>
      _files[path] = (app: app, schema: schema, files: files, password: null);
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<LocalStore> open() async =>
      LocalStore.openAt('${Directory.systemTemp.createTempSync('sounddb-bak').path}/db.sqlite');

  MeasurementSession session(String id, String label, {int updatedMs = 1000, String note = ''}) => MeasurementSession(
    id: id,
    startedAt: DateTime.utc(2026, 11, 30, 8),
    durationSeconds: 3,
    label: label,
    note: note,
    summary: {'laeq': 52.4, 'lceq': 60.1, 'lcpeak': null},
    seriesLaeq: [51.0, 52.5, 53.7],
    thirdOctaveLzeq: {'1000': 40.5},
    calibrationOffsetDb: 118.2,
    deviceModel: 'SM-M325FV',
    platform: 'android',
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedMs, isUtc: true),
  );

  CalibrationProfile calibration(String id, {int updatedMs = 1000}) => CalibrationProfile(
    id: id,
    name: 'Micro trong',
    offsetDb: 118.2,
    method: 'calibrator_94',
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedMs, isUtc: true),
  );

  Future<String> dump(LocalStore s) async => jsonEncode([for (final r in await s.exportRecords()) r.toJson()]);

  test('xuất rồi nhập vào máy khác ⇒ bản ghi khớp từng byte (records.json + dữ liệu phiên)', () async {
    final a = await open();
    await a.saveSession(session('s1', 'Phòng ngủ'));
    await a.saveSession(session('s2', 'Đường, "giờ cao điểm"', note: 'dòng 1\ndòng 2'));
    await a.saveCalibration(calibration('c1'));
    final archive = FakeArchive();
    final count = await BackupService(a, archive).export('/x.tsubak', password: _goodPhrase);
    expect(count, 3);

    final b = await open();
    final svc = BackupService(b, archive);
    expect(await svc.isEncrypted('/x.tsubak'), isTrue);
    final r = await svc.import('/x.tsubak', password: _goodPhrase);
    expect((r.sessions, r.calibrations, r.applied, r.skipped), (2, 1, 3, 0));
    expect(await dump(b), await dump(a));
    expect((await b.getSession('s2'))!.toData(), (await a.getSession('s2'))!.toData());
    expect((await b.listCalibrations()).single.offsetDb, 118.2);

    // Nhập lại cùng tệp: không ghi gì (idempotent).
    final again = await svc.import('/x.tsubak', password: _goodPhrase);
    expect((again.applied, again.skipped), (0, 3));
  });

  test('sai mật khẩu ⇒ wrongPassword, dữ liệu trên máy không đổi', () async {
    final a = await open();
    await a.saveSession(session('s1', 'A'));
    final archive = FakeArchive();
    await BackupService(a, archive).export('/x.tsubak', password: _goodPhrase);
    final b = await open();
    await b.saveSession(session('local', 'Của máy B'));
    final before = await dump(b);
    await expectLater(
      BackupService(b, archive).import('/x.tsubak', password: _otherPhrase),
      throwsA(isA<BackupException>().having((e) => e.failure, 'failure', BackupFailure.wrongPassword)),
    );
    expect(await dump(b), before);
  });

  test('ghi sau thắng: bản trên máy mới hơn được giữ, kể cả bản đã nhập trước (dirty = 0)', () async {
    final archive = FakeArchive();
    final old = await open();
    await old.saveSession(session('s1', 'Cũ', updatedMs: 1000));
    await BackupService(old, archive).export('/old.tsubak');

    final newer = await open();
    await newer.saveSession(session('s1', 'Mới', updatedMs: 5000));
    await BackupService(newer, archive).export('/new.tsubak');

    final b = await open();
    final svc = BackupService(b, archive);
    await svc.import('/new.tsubak'); // bản nhập có dirty = 0
    final r = await svc.import('/old.tsubak');
    expect((r.applied, r.skipped), (0, 1));
    expect((await b.getSession('s1'))!.label, 'Mới');
  });

  test('bia mộ: phiên đã xoá đi theo tệp không kèm nội dung, xoá bản cũ ở máy nhận', () async {
    final a = await open();
    final s = session('s1', 'Bí mật đã xoá', updatedMs: 1000);
    await a.saveSession(s);
    final b = await open();
    final archive = FakeArchive();
    await BackupService(a, archive).export('/1.tsubak');
    await BackupService(b, archive).import('/1.tsubak');
    expect(await b.countSessions(), 1);

    s
      ..deleted = true
      ..updatedAt = DateTime.fromMillisecondsSinceEpoch(2000, isUtc: true);
    await a.saveSession(s);
    await BackupService(a, archive).export('/2.tsubak');
    final files = (await archive.read('/2.tsubak', app: BackupService.app)).files;
    final json = utf8.decode(files[BackupService.recordsFile]!);
    expect(json, isNot(contains('Bí mật đã xoá')));
    expect(utf8.decode(files[BackupService.sessionsCsv]!), isNot(contains('s1')));

    final r = await BackupService(b, archive).import('/2.tsubak');
    expect((r.sessions, r.applied), (0, 1));
    expect(await b.countSessions(), 0);
  });

  test('CSV mở: có BOM, đúng RFC 4180, chặn chèn công thức', () {
    final records = [
      SyncRecord(
        kind: 'session',
        id: 's1',
        updatedAt: 1,
        deleted: false,
        data: session('s1', '=HYPERLINK("x")', note: 'a,b\nc').toData(),
      ),
      SyncRecord(kind: 'calibration', id: 'c1', updatedAt: 0, deleted: false, data: calibration('c1').toData()),
    ];
    final files = BackupService.encode(records, DateTime.utc(2026, 12, 1));
    final raw = files[BackupService.sessionsCsv]!;
    expect(raw.sublist(0, 3), [0xEF, 0xBB, 0xBF]); // BOM để Excel nhận UTF-8
    final csv = utf8.decode(raw.sublist(3));
    expect(csv.startsWith('id,bat_dau_utc,'), isTrue);
    expect(csv, contains('"\'=HYPERLINK(""x"")"'));
    expect(csv, contains('"a,b\nc"'));
    expect(csv, contains(',52.4,60.1,')); // laeq, lceq
    final cal = utf8.decode(files[BackupService.calibrationsCsv]!);
    expect(cal, contains('c1,Micro trong,118.2,calibrator_94,1970-01-01T00:00:00.000Z'));
    expect(BackupService.decode(files).map((r) => r.toJson()), records.map((r) => r.toJson()));
  });

  group('tệp không hợp lệ ⇒ từ chối cả tệp, máy không đổi', () {
    Uint8List j(Object o) => Uint8List.fromList(utf8.encode(jsonEncode(o)));
    Map<String, Object?> rec(String id) => {'kind': 'session', 'id': id, 'updated_at': 1, 'deleted': false, 'data': {}};
    Map<String, Object?> doc(List<Object?> records, {int v = 1}) => {
      'format': 'sounddb-records',
      'v': v,
      'records': records,
    };

    final cases = <String, (Map<String, Uint8List>, BackupFailure)>{
      'thiếu records.json': ({'sessions.csv': Uint8List(0)}, BackupFailure.notBackup),
      'không phải JSON': (
        {
          'records.json': Uint8List.fromList([0xff, 0xfe]),
        },
        BackupFailure.notBackup,
      ),
      'khuôn lạ': (
        {
          'records.json': j({'format': 'khac', 'v': 1, 'records': []}),
        },
        BackupFailure.notBackup,
      ),
      'bản mới hơn': ({'records.json': j(doc([], v: 2))}, BackupFailure.newerVersion),
      'loại lạ': (
        {
          'records.json': j(
            doc([
              {...rec('a'), 'kind': 'user'},
            ]),
          ),
        },
        BackupFailure.notBackup,
      ),
      'id rỗng': (
        {
          'records.json': j(doc([rec('')])),
        },
        BackupFailure.notBackup,
      ),
      'id trùng': (
        {
          'records.json': j(doc([rec('a'), rec('a')])),
        },
        BackupFailure.notBackup,
      ),
      'updated_at sai kiểu': (
        {
          'records.json': j(
            doc([
              {...rec('a'), 'updated_at': '1'},
            ]),
          ),
        },
        BackupFailure.notBackup,
      ),
      // Bản ghi hợp lệ đứng trước bản hỏng cũng KHÔNG được áp.
      'hỏng ở giữa': (
        {
          'records.json': j(
            doc([
              rec('ok'),
              {...rec('b'), 'data': 'x'},
            ]),
          ),
        },
        BackupFailure.notBackup,
      ),
    };
    for (final MapEntry(key: name, value: (files, failure)) in cases.entries) {
      test(name, () async {
        final b = await open();
        final archive = FakeArchive()..put('/bad.tsubak', files);
        await expectLater(
          BackupService(b, archive).import('/bad.tsubak'),
          throwsA(isA<BackupException>().having((e) => e.failure, 'failure', failure)),
        );
        expect(await b.exportRecords(), isEmpty);
      });
    }

    test('schema_version trong bản kê mới hơn app', () async {
      final b = await open();
      final archive = FakeArchive()..put('/n.tsubak', {'records.json': j(doc([]))}, schema: 2);
      await expectLater(
        BackupService(b, archive).import('/n.tsubak'),
        throwsA(isA<BackupException>().having((e) => e.failure, 'failure', BackupFailure.newerVersion)),
      );
    });
  });

  test('applyRemoteAll báo changes một lần cho cả lô', () async {
    final b = await open();
    var ticks = 0;
    b.changes.addListener(() => ticks++);
    final n = await b.applyRemoteAll([
      for (var i = 0; i < 50; i++)
        SyncRecord(kind: 'session', id: 'p$i', updatedAt: 1, deleted: false, data: session('p$i', 'L$i').toData()),
    ]);
    expect((n, ticks), (50, 1));
  });
}
