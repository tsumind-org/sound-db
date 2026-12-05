import 'dart:async';

import 'package:tsumind_ui/tsumind_ui.dart';

import 'history_link.dart';

/// [TsuLinkController] của Sound Db: bọc phần nối `tsulink` chung ([inner], `LinkNodeController`) và giữ Lịch sử khớp
/// với kho Tsu Link (ADR-0011).
///
/// - [open]: giữ khoá multicast ([setMulticast]), mở cổng, đẩy thay đổi của máy này để máy khác tới lấy được.
/// - [sync] (máy này gọi): đẩy trước, đồng bộ, rồi kéo về Lịch sử.
/// - Máy khác vừa đồng bộ với máy này ([changes] của [inner]): kéo về Lịch sử rồi mới báo màn.
class HistoryLinkController implements TsuLinkController, TsuLinkAccessControl {
  HistoryLinkController({required this.inner, required this.history, this.setMulticast});

  final TsuLinkController inner;
  final HistoryLink history;

  /// Giữ/nhả `MulticastLock` của Android; `null` ⇒ nền tảng không cần.
  final Future<void> Function(bool hold)? setMulticast;

  final _changes = StreamController<void>.broadcast();
  StreamSubscription<void>? _innerChanges;

  /// Chuỗi đẩy/kéo chạy lần lượt (không chồng giao dịch lên nhau).
  Future<void> _queue = Future.value();

  Future<T> _serial<T>(Future<T> Function() body) {
    final run = _queue.then((_) => body());
    _queue = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<void> _pushQuiet() => _serial(history.push).then<void>((_) {}, onError: (_) {});

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<TsuLinkSelf> open() async {
    await setMulticast?.call(true);
    try {
      final self = await inner.open();
      _innerChanges ??= inner.changes.listen((_) async {
        try {
          await _serial(history.pull);
          // Bản ở máy này mới hơn bản máy kia vừa gửi ⇒ ghi lại vào kho chung để máy kia lấy ở vòng sau.
          await _pushQuiet();
        } catch (_) {
          // Kho Lịch sử lỗi: lần đồng bộ kế tiếp kéo lại từ số thứ tự đã lưu.
        }
        if (!_changes.isClosed) _changes.add(null);
      });
      await _pushQuiet();
      return self;
    } catch (_) {
      await setMulticast?.call(false);
      rethrow;
    }
  }

  @override
  Future<void> close() async {
    await _innerChanges?.cancel();
    _innerChanges = null;
    try {
      await inner.close();
    } finally {
      await setMulticast?.call(false);
    }
  }

  /// Tối đa số vòng đồng bộ một lần bấm: vòng sau chỉ chạy khi vòng trước để lại bản cần đẩy lại (ADR-0011 mục 3).
  static const maxRounds = 2;

  @override
  Stream<TsuLinkProgress> sync(String fingerprint, {TsuLinkCancel? cancel}) async* {
    for (var round = 0; round < maxRounds; round++) {
      await _pushQuiet();
      yield* inner.sync(fingerprint, cancel: cancel);
      try {
        await _serial(history.pull);
        if (!await history.needsRepair()) return;
      } catch (e) {
        throw TsuLinkException(-1, 'áp vào Lịch sử: $e');
      }
    }
  }

  @override
  Future<List<TsuLinkDevice>> devices() => inner.devices();

  @override
  Future<bool> removeDevice(String fingerprint) => inner.removeDevice(fingerprint);

  @override
  Future<TsuLinkHost> startHost() => inner.startHost();

  @override
  Future<TsuLinkDevice> joinQr(String uri, {TsuLinkCancel? cancel}) => inner.joinQr(uri, cancel: cancel);

  @override
  Stream<TsuLinkPeer> discover({TsuLinkCancel? cancel}) => inner.discover(cancel: cancel);

  @override
  Future<TsuLinkSas> joinSas(TsuLinkPeer peer, {TsuLinkCancel? cancel}) => inner.joinSas(peer, cancel: cancel);

  /// Quyền GHI theo thiết bị (tsulink ADR-0008): kiểm ở bên nhận, màn hiện mục "Quyền của thiết bị". Lịch sử chỉ có một
  /// bảng nên không khai mục "Giới hạn".
  @override
  Future<bool> setDeviceAccess(String fingerprint, TsuLinkAccess access) {
    if (inner case final TsuLinkAccessControl c) return c.setDeviceAccess(fingerprint, access);
    return Future.value(false);
  }
}
