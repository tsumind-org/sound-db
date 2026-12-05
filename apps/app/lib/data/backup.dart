import 'dart:convert';
import 'dart:typed_data';

import 'database.dart';

/// Lỗi sao lưu người dùng hiểu được (màn Cài đặt đổi sang lời nhắn).
enum BackupFailure {
  /// Sai mật khẩu - không có dữ liệu nào được nhập.
  wrongPassword,

  /// Mật khẩu ngắn hơn [BackupArchive.minPasswordLength] (sau chuẩn hoá NFKC).
  passwordTooShort,

  /// Tệp không phải `.tsubak`, hỏng, sai tổng kiểm hoặc không có dữ liệu Sound Db hợp lệ.
  notBackup,

  /// `.tsubak` của app khác trong hệ TsuMIND.
  otherApp,

  /// Tệp do bản Sound Db mới hơn tạo - cần cập nhật app.
  newerVersion,

  /// Lỗi đọc/ghi tệp (đầy ổ, không có quyền...).
  io,
}

class BackupException implements Exception {
  const BackupException(this.failure, [this.detail = '']);

  final BackupFailure failure;
  final String detail;

  @override
  String toString() => 'BackupException(${failure.name}${detail.isEmpty ? '' : ': $detail'})';
}

/// Tệp `.tsubak` đã mở: số phiên bản khuôn dữ liệu của app + các tệp bên trong.
typedef BackupContent = ({int schemaVersion, Map<String, Uint8List> files});

/// Khuôn tệp `.tsubak` (ADR-0002 của tsulink). Bản thật: `TsulinkArchive` (mật mã Rust dùng chung, không viết lại);
/// test dùng bản giả để kiểm phần dữ liệu của Sound Db mà không cần thư viện gốc.
abstract interface class BackupArchive {
  int get minPasswordLength;

  /// Đọc phần công khai: tệp có mã hoá không. Sai khuôn/app khác ⇒ [BackupException].
  Future<bool> isEncrypted(String path, {required String app});

  /// Ghi nguyên tử ra [outPath]. `password == null` ⇒ không mã hoá.
  Future<void> write(
    String outPath, {
    required String app,
    required int schemaVersion,
    required Map<String, Uint8List> files,
    String? password,
  });

  Future<BackupContent> read(String path, {required String app, String? password});
}

/// Kết quả nhập.
typedef ImportResult = ({int sessions, int calibrations, int applied, int skipped});

/// Xuất/nhập Lịch sử + hồ sơ hiệu chuẩn ra `.tsubak` (LOCAL_SYNC.md mục 9, ADR-0009, PLAN Phase S4).
///
/// Bên trong: `records.json` (nguồn sự thật khi nhập, đủ chuỗi LAeq + dải 1/3 octave) và hai tệp CSV mở được bằng
/// bảng tính (`sessions.csv`, `calibrations.csv`) - người dùng không bị khoá vào Sound Db.
class BackupService {
  BackupService(this.store, this.archive);

  final LocalStore store;
  final BackupArchive archive;

  /// Tên app trong bản kê `.tsubak` (trùng `client_id` OIDC) - lõi từ chối tệp của app khác.
  static const app = 'sounddb';

  /// Khuôn `records.json`. Đổi khuôn không tương thích ⇒ tăng số này; bản cũ hơn vẫn phải nhập được.
  static const schemaVersion = 1;

  static const recordsFile = 'records.json';
  static const sessionsCsv = 'sessions.csv';
  static const calibrationsCsv = 'calibrations.csv';

  static const _format = 'sounddb-records';
  static const _maxIdLength = 128;

  /// Xuất toàn bộ ra [outPath]. Trả số bản ghi (kể cả bia mộ).
  Future<int> export(String outPath, {String? password, DateTime? now}) async {
    final records = await store.exportRecords();
    await archive.write(
      outPath,
      app: app,
      schemaVersion: schemaVersion,
      files: encode(records, now ?? DateTime.now().toUtc()),
      password: password,
    );
    return records.length;
  }

  Future<bool> isEncrypted(String path) => archive.isEncrypted(path, app: app);

  /// Mở + kiểm TOÀN BỘ trước khi ghi (tệp hỏng/sai mật khẩu ⇒ không áp bản nào), rồi áp theo "ghi sau thắng"
  /// trong một giao dịch. Hồ sơ hiệu chuẩn được nhập nhưng KHÔNG đổi offset đang dùng: mỗi micro một offset riêng.
  Future<ImportResult> import(String path, {String? password}) async {
    final content = await archive.read(path, app: app, password: password);
    if (content.schemaVersion > schemaVersion) {
      throw BackupException(BackupFailure.newerVersion, 'schema_version ${content.schemaVersion}');
    }
    final records = decode(content.files);
    final applied = await store.applyRemoteAll(records, pending: true);
    return (
      sessions: records.where((r) => r.kind == 'session' && !r.deleted).length,
      calibrations: records.where((r) => r.kind == 'calibration' && !r.deleted).length,
      applied: applied,
      skipped: records.length - applied,
    );
  }

  // ---- khuôn tệp bên trong (thuần, test trực tiếp) ----

  static Map<String, Uint8List> encode(List<SyncRecord> records, DateTime now) {
    final doc = {
      'format': _format,
      'v': schemaVersion,
      'exported_at': now.toUtc().toIso8601String(),
      'records': [for (final r in records) r.toJson()],
    };
    Uint8List utf8Bytes(String s) => Uint8List.fromList(utf8.encode(s));
    return {
      recordsFile: utf8Bytes(const JsonEncoder.withIndent(' ').convert(doc)),
      // BOM để Excel nhận UTF-8 (cùng cách với xuất một phiên ở Lịch sử).
      sessionsCsv: utf8Bytes('﻿${sessionsToCsv(records)}'),
      calibrationsCsv: utf8Bytes('﻿${calibrationsToCsv(records)}'),
    };
  }

  /// Đọc `records.json`; sai bất kỳ bản ghi nào ⇒ từ chối cả tệp ([BackupFailure.notBackup]).
  static List<SyncRecord> decode(Map<String, Uint8List> files) {
    BackupException bad(String why) => BackupException(BackupFailure.notBackup, why);
    final raw = files[recordsFile];
    if (raw == null) throw bad('thiếu $recordsFile');
    Object? doc;
    try {
      doc = jsonDecode(utf8.decode(raw));
    } on FormatException catch (e) {
      throw bad('$recordsFile: ${e.message}');
    }
    if (doc is! Map<String, Object?> || doc['format'] != _format) throw bad('khuôn lạ');
    final v = doc['v'];
    if (v is! int || v < 1) throw bad('v');
    if (v > schemaVersion) throw BackupException(BackupFailure.newerVersion, 'v $v');
    final list = doc['records'];
    if (list is! List<Object?>) throw bad('records');
    final out = <SyncRecord>[];
    final seen = <String>{};
    for (final (i, item) in list.indexed) {
      if (item is! Map<String, Object?>) throw bad('records[$i]');
      final kind = item['kind'];
      final id = item['id'];
      final updatedAt = item['updated_at'];
      final deleted = item['deleted'];
      final data = item['data'];
      if (kind != 'session' && kind != 'calibration') throw bad('records[$i].kind');
      if (id is! String || id.isEmpty || id.length > _maxIdLength) throw bad('records[$i].id');
      if (updatedAt is! int || updatedAt < 0) throw bad('records[$i].updated_at');
      if (deleted is! bool) throw bad('records[$i].deleted');
      if (data is! Map<String, Object?>) throw bad('records[$i].data');
      if (!seen.add('$kind/$id')) throw bad('trùng $kind/$id');
      out.add(SyncRecord(kind: kind as String, id: id, updatedAt: updatedAt, deleted: deleted, data: data));
    }
    return out;
  }

  static const _summaryKeys = ['laeq', 'lceq', 'lzeq', 'lafmax', 'lafmin', 'lasmax', 'lcpeak', 'l10', 'l50', 'l90'];

  static String sessionsToCsv(List<SyncRecord> records) {
    final b = StringBuffer()
      ..writeln(
        [
          'id',
          'bat_dau_utc',
          'thoi_luong_s',
          'nhan',
          'ghi_chu',
          'thiet_bi',
          'nen_tang',
          'hieu_chuan_offset_db', //
          ..._summaryKeys.map((k) => '${k}_db'),
        ].join(','),
      );
    for (final r in records) {
      if (r.kind != 'session' || r.deleted) continue;
      final d = r.data;
      final summary = (d['summary'] as Map<String, Object?>?) ?? const {};
      b.writeln(
        [
          _cell(r.id),
          _cell(d['started_at']),
          _cell(d['duration_s']),
          _cell(d['label']),
          _cell(d['note']),
          _cell(d['device_model']),
          _cell(d['platform']),
          _cell(d['calibration_offset_db']),
          for (final k in _summaryKeys) _cell(summary[k]),
        ].join(','),
      );
    }
    return b.toString();
  }

  static String calibrationsToCsv(List<SyncRecord> records) {
    final b = StringBuffer()..writeln('id,ten,offset_db,phuong_phap,cap_nhat_utc');
    for (final r in records) {
      if (r.kind != 'calibration' || r.deleted) continue;
      final d = r.data;
      b.writeln(
        [
          _cell(r.id),
          _cell(d['name']),
          _cell(d['offset_db']),
          _cell(d['method']),
          _cell(DateTime.fromMillisecondsSinceEpoch(r.updatedAt, isUtc: true).toIso8601String()),
        ].join(','),
      );
    }
    return b.toString();
  }

  /// Ô CSV (RFC 4180). Chữ bắt đầu bằng `= + - @` hoặc tab/CR được thêm `'` để bảng tính không chạy như công thức
  /// (chèn công thức CSV); số giữ nguyên.
  static String _cell(Object? v) {
    if (v == null) return '';
    if (v is num) return v.isFinite ? '$v' : '';
    var s = '$v';
    if (s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
    if (s.contains(RegExp('[",\r\n]'))) s = '"${s.replaceAll('"', '""')}"';
    return s;
  }
}
