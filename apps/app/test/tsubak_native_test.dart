// `.tsubak` qua thư viện tsulink THẬT (LOCAL_SYNC.md mục 10, PLAN Phase S4): vector chuẩn
// `conformance/tsubak-vectors-v1.json` của tsulink chạy trên đúng bản .so app đóng gói, rồi xuất ⇒ nhập lại khớp từng
// byte, sai mật khẩu ⇒ lỗi rõ và máy không đổi. Cần `SOUNDDB_TSULINK_LIB` = đường dẫn libtsulink_dart (CI lấy từ
// `flutter build linux`); thiếu biến ⇒ bỏ qua (bộ `flutter test` thường không dựng Rust).
//
//   SOUNDDB_TSULINK_LIB=$PWD/build/linux/x64/release/bundle/lib/libtsulink_dart.so flutter test test/tsubak_native_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart' show ExternalLibrary;
import 'package:flutter_test/flutter_test.dart';
import 'package:sound_db/data/backup.dart';
import 'package:sound_db/data/database.dart';
import 'package:sound_db/data/models.dart';
import 'package:sound_db/data/tsubak_archive.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// Hàm đối chiếu vector chỉ dành cho test - tsulink không xuất ra API công khai.
// ignore: implementation_imports
import 'package:tsulink/src/rust/api/conformance.dart';
// ignore: implementation_imports
import 'package:tsulink/src/rust/api/tsubak.dart' show TsubakError;

// Cụm từ thử nghiệm GIẢ (không phải bí mật) - đặt ở hằng để máy quét bí mật không đọc cặp `password: '...'`.
const _goodPhrase = 'test-phrase-not-real';
const _otherPhrase = 'test-phrase-wrong-1';
const _shortPhrase = 'short';

/// Thư mục gốc repo tsulink trong pub cache (gói git `path: bindings/dart` ⇒ lùi hai cấp).
Directory _tsulinkRepo() {
  final config = jsonDecode(File('.dart_tool/package_config.json').readAsStringSync()) as Map<String, dynamic>;
  final pkg = (config['packages'] as List).cast<Map<String, dynamic>>().firstWhere((p) => p['name'] == 'tsulink');
  final root = Uri.parse(pkg['rootUri'] as String);
  final dir = root.isAbsolute ? root.toFilePath() : File('.dart_tool/${root.path}').absolute.path;
  return Directory('$dir/../..').absolute;
}

String _enc(List<int> b) => base64Url.encode(b).replaceAll('=', '');
Uint8List _b64u(String s) => base64Url.decode(base64Url.normalize(s));

void main() {
  final lib = Platform.environment['SOUNDDB_TSULINK_LIB'];
  final skip = lib == null ? 'đặt SOUNDDB_TSULINK_LIB để chạy với thư viện tsulink thật' : null;
  late Directory tmp;

  setUpAll(() async {
    if (lib == null) return;
    if (!File(lib).existsSync()) fail('Không thấy $lib');
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await TsulinkArchive.initWith(ExternalLibrary.open(lib));
    tmp = await Directory.systemTemp.createTemp('sounddb-tsubak-');
  });

  tearDownAll(() async {
    if (lib != null) await tmp.delete(recursive: true);
  });

  Future<LocalStore> open(String name) => LocalStore.openAt('${tmp.path}/$name.sqlite');

  test('vector chuẩn tsubak-vectors-v1.json: suy khoá Argon2id + mã check, từ chối tham số yếu', () async {
    final v = jsonDecode(
      File('${_tsulinkRepo().path}/conformance/tsubak-vectors-v1.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect(v['format'], 'tsusync-stream-v1');
    final kdf = v['kdf'] as Map<String, dynamic>;
    final cases = (kdf['cases'] as List).cast<Map<String, dynamic>>();
    expect(cases, isNotEmpty);
    for (final k in cases) {
      final d = await conformanceDerive(
        password: k['password'] as String,
        salt: _b64u(k['salt'] as String),
        ops: BigInt.from(k['ops'] as int),
        mem: BigInt.from(k['mem'] as int),
      );
      expect(_enc(d.dataKey), k['data_key'], reason: k['name'] as String);
      expect(_enc(d.check), k['check'], reason: k['name'] as String);
    }
    for (final k in (kdf['reject'] as List).cast<Map<String, dynamic>>()) {
      await expectLater(
        conformanceDerive(
          password: k['password'] as String,
          salt: _b64u(k['salt'] as String),
          ops: BigInt.from(k['ops'] as int),
          mem: BigInt.from(k['mem'] as int),
        ),
        // Cùng mã với test của tsulink: 13 = mật khẩu yếu, 11 = tham số KDF bị từ chối.
        throwsA(isA<TsubakError>().having((e) => e.code, 'code', k['error'] == 'weak_password' ? 13 : 11)),
        reason: k['name'] as String,
      );
    }
  }, skip: skip);

  test('xuất có mật khẩu ⇒ nhập ở máy khác khớp từng byte; sai mật khẩu ⇒ lỗi, máy không đổi', () async {
    final a = await open('a');
    await a.saveSession(
      MeasurementSession(
        id: 's1',
        startedAt: DateTime.utc(2026, 12, 1, 9),
        durationSeconds: 2,
        label: 'Phòng khách',
        note: 'ghi chú',
        summary: {'laeq': 45.3, 'lcpeak': null},
        seriesLaeq: [45.0, 45.6],
        thirdOctaveLzeq: {'1000': 30.2},
        calibrationOffsetDb: 117.5,
        deviceModel: 'SM-M325FV',
        platform: 'android',
        updatedAt: DateTime.fromMillisecondsSinceEpoch(1764579600000, isUtc: true),
      ),
    );
    await a.saveCalibration(
      CalibrationProfile(
        id: 'c1',
        name: 'Micro',
        offsetDb: 117.5,
        method: 'manual',
        updatedAt: DateTime.fromMillisecondsSinceEpoch(1764579600000, isUtc: true),
      ),
    );
    final path = '${tmp.path}/sound-db.tsubak';
    expect(await BackupService(a, TsulinkArchive()).export(path, password: _goodPhrase), 2);

    // Có mã hoá: tên tệp bên trong không lộ.
    final raw = File(path).readAsBytesSync();
    expect(latin1.decode(raw, allowInvalid: true), isNot(contains(BackupService.recordsFile)));

    final b = await open('b');
    final svc = BackupService(b, TsulinkArchive());
    expect(await svc.isEncrypted(path), isTrue);
    await expectLater(
      svc.import(path, password: _otherPhrase),
      throwsA(isA<BackupException>().having((e) => e.failure, 'failure', BackupFailure.wrongPassword)),
    );
    expect(await b.exportRecords(), isEmpty);

    final r = await svc.import(path, password: _goodPhrase);
    expect((r.sessions, r.calibrations, r.applied), (1, 1, 2));
    String dump(List<SyncRecord> rs) => jsonEncode([for (final x in rs) x.toJson()]);
    expect(dump(await b.exportRecords()), dump(await a.exportRecords()));
  }, skip: skip);

  test('không mã hoá ⇒ zip mở được bằng mọi trình giải nén (records.json + CSV thấy được)', () async {
    final a = await open('c');
    final path = '${tmp.path}/plain.tsubak';
    await BackupService(a, TsulinkArchive()).export(path);
    final raw = File(path).readAsBytesSync();
    expect(raw.sublist(0, 2), [0x50, 0x4b]); // "PK"
    final names = latin1.decode(raw, allowInvalid: true);
    for (final f in ['tsubak.json', BackupService.recordsFile, BackupService.sessionsCsv]) {
      expect(names, contains(f));
    }
    expect(await BackupService(a, TsulinkArchive()).isEncrypted(path), isFalse);
  }, skip: skip);

  test('mật khẩu ngắn / tệp không phải .tsubak ⇒ lỗi có kiểu', () async {
    final a = await open('d');
    await expectLater(
      BackupService(a, TsulinkArchive()).export('${tmp.path}/short.tsubak', password: _shortPhrase),
      throwsA(isA<BackupException>().having((e) => e.failure, 'failure', BackupFailure.passwordTooShort)),
    );
    final junk = File('${tmp.path}/junk.tsubak')..writeAsStringSync('không phải zip');
    await expectLater(
      BackupService(a, TsulinkArchive()).isEncrypted(junk.path),
      throwsA(isA<BackupException>().having((e) => e.failure, 'failure', BackupFailure.notBackup)),
    );
  }, skip: skip);
}
