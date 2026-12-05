import 'dart:convert';

import '../data/database.dart';
import '../data/models.dart';

/// Một thay đổi trong nhật ký của kho Tsu Link máy này (gồm thay đổi nhận từ máy khác).
typedef LinkRecordChange = ({int seq, String table, String key, String? valueJson});

/// Phần kho bản ghi của `LinkNode` mà [HistoryLink] cần - tách ra để test không cần thư viện gốc.
abstract interface class LinkRecords {
  Future<String?> read(String table, String key);

  Future<void> write(String table, String key, String valueJson);

  Future<List<LinkRecordChange>> changesAfter(int after, int limit);
}

/// Nối Lịch sử (bảng `sessions` của [LocalStore]) với kho bản ghi Tsu Link (ADR-0011).
///
/// - Chỉ phiên đo đi qua Tsu Link; hồ sơ hiệu chuẩn gắn với micro của từng máy nên ở lại.
/// - Xung đột: "ghi sau thắng" theo `updated_at` của app (như nhập `.tsubak`); xoá là bia mộ `deleted: true` có
///   `updated_at`, nên xoá và sửa đồng thời cũng xét theo mốc đó.
/// - Đẩy: phiên `dirty` (lần đầu: mọi phiên) ghi vào bảng [table], trừ khi kho Tsu Link đã có bản cùng hoặc mới hơn.
/// - Kéo: đọc nhật ký sau số thứ tự đã kéo, áp qua [LocalStore.applyRemoteAll]; bản hỏng/lạ bị bỏ qua. Kho tsulink chọn
///   theo thứ tự ghi (HLC) chứ không theo `updated_at`: bản cũ hơn ghi sau có thể đè bản mới trong kho chung. Khi kéo
///   thấy bản ở máy này mới hơn ⇒ đánh dấu đẩy lại ([needsRepair]), vòng đồng bộ kế tiếp sửa kho chung.
class HistoryLink {
  HistoryLink(this.store, this.records);

  final LocalStore store;
  final LinkRecords records;

  /// Bảng trong kho Tsu Link.
  static const table = 'session';

  /// Khuôn bản ghi trên dây (đổi khuôn ⇒ tăng `schemaVersion` khi mở `LinkNode`, LOCAL_SYNC L5).
  static const wireVersion = 1;

  static const seededKey = 'link.seeded';
  static const pulledSeqKey = 'link.pulled_seq';
  static const _pageSize = 500;
  static const _maxIdLength = 64;

  /// Đẩy thay đổi của máy này vào kho Tsu Link; trả số bản đã ghi.
  Future<int> push() async {
    final seeded = await store.getValue(seededKey) == '1';
    final list = await store.sessionsToPush(all: !seeded);
    var written = 0;
    for (final r in list) {
      final current = await records.read(table, r.id);
      final theirs = current == null ? null : decodeWire(r.id, current);
      if (theirs == null || theirs.updatedAt < r.updatedAt) {
        await records.write(table, r.id, encodeWire(r));
        written++;
      }
    }
    await store.markPushed(list);
    if (!seeded) await store.setValue(seededKey, '1');
    return written;
  }

  /// Áp thay đổi mới trong kho Tsu Link vào Lịch sử; trả số phiên đã áp.
  Future<int> pull() async {
    var after = int.tryParse(await store.getValue(pulledSeqKey) ?? '') ?? 0;
    var applied = 0;
    while (true) {
      final page = await records.changesAfter(after, _pageSize);
      if (page.isEmpty) break;
      final batch = <SyncRecord>[];
      for (final c in page) {
        if (c.table != table || c.valueJson == null) continue;
        final r = decodeWire(c.key, c.valueJson!);
        if (r != null) batch.add(r);
      }
      applied += await store.applyRemoteAll(batch, repairOlder: true);
      after = page.last.seq;
      await store.setValue(pulledSeqKey, '$after');
      if (page.length < _pageSize) break;
    }
    return applied;
  }

  /// Còn phiên chờ đẩy (sửa xen giữa, hoặc kéo thấy bản ở máy này mới hơn kho chung).
  Future<bool> needsRepair() async => await store.countPendingSessions() > 0;

  static String encodeWire(SyncRecord r) => jsonEncode({
    'v': wireVersion,
    'updated_at': r.updatedAt,
    'deleted': r.deleted,
    'data': r.deleted ? const <String, Object?>{} : r.data,
  });

  /// Đọc bản ghi từ máy khác; sai khuôn ⇒ `null` (bỏ qua, không làm hỏng Lịch sử).
  static SyncRecord? decodeWire(String id, String json) {
    if (id.isEmpty || id.length > _maxIdLength) return null;
    try {
      final j = jsonDecode(json);
      if (j is! Map<String, Object?>) return null;
      final v = j['v'];
      final updatedAt = j['updated_at'];
      final deleted = j['deleted'];
      final data = j['data'];
      if (v != wireVersion || updatedAt is! int || updatedAt < 0 || deleted is! bool) return null;
      if (data is! Map<String, Object?>) return null;
      if (!deleted) {
        // Kiểm kiểu từng trường như lúc Lịch sử đọc lại (ném nếu sai kiểu).
        final s = MeasurementSession.fromData(
          id,
          data,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt, isUtc: true),
        );
        if (s.seriesLaeq.length > MeasurementSession.maxSeriesPoints) return null;
      }
      return SyncRecord(
        kind: 'session',
        id: id,
        updatedAt: updatedAt,
        deleted: deleted,
        data: deleted ? const {} : data,
      );
    } catch (_) {
      return null;
    }
  }
}
