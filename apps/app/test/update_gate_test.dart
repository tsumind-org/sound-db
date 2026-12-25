import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:record/record.dart' show InputDevice;
import 'package:sound_db/app.dart';
import 'package:sound_db/data/database.dart' show LocalStore;
import 'package:sound_db/features/settings/device_sync_page.dart';
import 'package:sound_db/link/history_link.dart';
import 'package:sound_db/link/history_link_controller.dart';
import 'package:sound_db/link/link_service.dart';
import 'package:sound_db/services/audio_input.dart';
import 'package:sound_db/services/measurement.dart';
import 'package:sound_db/services/update_gate.dart';
import 'package:tsumind_ui/tsumind_ui.dart';
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import 'app_screens_test.dart' show services;
import 'history_link_test.dart' show FakeRecords;

/// APP_INTEGRITY mục 6: bản cũ thấy yêu cầu cập nhật, không có lối bỏ qua (`update_gate` trong app-integrity.json).
class _Mic extends AudioInput {
  _Mic() : super(sampleRate: 48000);
  var mo = false;
  @override
  Stream<Float32List> get samples => const Stream.empty();
  @override
  Future<void> start({InputDevice? device}) async => mo = true;
  @override
  Future<void> stop() async => mo = false;
}

/// Cổng TsuLink giả: chỉ ghi nhận đang mở hay đóng.
class _CongLink implements TsuLinkController {
  var mo = false;
  @override
  Stream<void> get changes => const Stream.empty();
  @override
  Future<TsuLinkSelf> open() async {
    mo = true;
    return const TsuLinkSelf(alias: 'A', fingerprint: 'AA');
  }

  @override
  Future<void> close() async => mo = false;
  @override
  Future<List<TsuLinkDevice>> devices() async => const [];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _LinkGia extends LinkService {
  _LinkGia(LocalStore store, this.cong) : super(store: store, alias: 'A');
  final _CongLink cong;
  late final _c = HistoryLinkController(inner: cong, history: HistoryLink(store, FakeRecords()));
  @override
  Future<HistoryLinkController> controller() async => _c;
}

class _Nguon implements TsuManifestSource {
  _Nguon(this.tra);
  final Future<TsuSignedManifest> Function() tra;
  @override
  Future<TsuSignedManifest> fetch() => tra();
}

String _b64(List<int> b) => base64Url.encode(b).replaceAll('=', '');

void main() {
  late SimpleKeyPair cap;
  late Map<String, String> khoa;
  setUpAll(() async {
    cap = await DartEd25519().newKeyPair();
    khoa = {'thu': _b64((await cap.extractPublicKey()).bytes)};
  });

  Future<TsuSignedManifest> banKe(Map<String, Object?> kenh) async {
    final t = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 60;
    final p = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'v': 1,
          'issued_at': t,
          'expires_at': t + 86400,
          'products': {
            'sounddb': {'channels': kenh},
          },
        }),
      ),
    );
    final h = _b64(utf8.encode('{"alg":"EdDSA","kid":"thu"}'));
    final s = await DartEd25519().sign(ascii.encode('$h.${_b64(p)}'), keyPair: cap);
    return (payload: p, signature: '$h..${_b64(s.bytes)}');
  }

  TsuUpdateGate cong(Future<TsuSignedManifest> Function() tra) => TsuUpdateGate(
    product: 'sounddb',
    channel: 'github',
    platform: 'windows',
    version: appVersion,
    store: InMemoryKeyValueStore(),
    source: _Nguon(tra),
    keys: khoa,
  );

  Future<void> moApp(WidgetTester t, TsuUpdateGate g) async {
    t.platformDispatcher.localesTestValue = const [Locale('vi', 'VN')];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    final s = await t.runAsync(services);
    await t.pumpWidget(SoundDbApp(services: s!, updateGate: g));
    await t.runAsync(g.check);
    await t.pumpAndSettle();
  }

  const kenhMoi = {
    'github': {'latest': '99.12.3199', 'min': '26.1.0101'},
  };

  test('phiên bản mặc định khớp pubspec và đúng khuôn, cổng thật có hiệu lực', () async {
    final v = RegExp(r'^version: ([^+]+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())![1];
    expect(appVersion, v);
    final s = await services();
    expect(createUpdateGate(s.store).isActive, isTrue);
  });

  test('trang tải qua danh sách trắng', () {
    expect(const TsuLinkPolicy().check(downloadPage), isNotNull);
  });

  testWidgets('có bản mới, chưa dưới mức tối thiểu: vẫn khoá, đúng hai nút, không có nút bỏ qua', (t) async {
    final m = (await t.runAsync(() => banKe(kenhMoi)))!;
    await moApp(t, cong(() async => m));
    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
    expect(find.textContaining('Đã có phiên bản 99.12.3199'), findsOneWidget);
    expect(
      t.widgetList<TsuButton>(find.byType(TsuButton)).map((b) => (b.child as Text).data),
      unorderedEquals(['Cập nhật ngay', 'Xuất dữ liệu']),
    );
    expect(find.byType(NavigationBar).hitTestable(), findsNothing);
    expect(find.byType(NavigationRail).hitTestable(), findsNothing);
  });

  test('huy hiệu bản cũ: 0 không có, 1 vàng, từ 2 đỏ, thiếu recent thì vàng', () async {
    Future<int> dem(List<String>? recent, String latest) async {
      final m = await banKe({
        'github': {'latest': latest, 'recent': ?recent},
      });
      final g = cong(() async => m);
      await g.check();
      return g.soBanCham;
    }

    expect(await dem([appVersion], appVersion), 0);
    expect(await dem(['99.12.3101', appVersion], '99.12.3101'), 1);
    expect(await dem(['99.12.3199', '99.12.3101', appVersion], '99.12.3199'), 2);
    expect(await dem(null, '99.12.3199'), 1);
  });

  testWidgets('gói ký bằng khoá khác, không đọc được chữ ký: khoá; đúng khoá thì không', (t) async {
    final khoaDung = 'ab' * 32;
    final m = (await t.runAsync(() => banKe(const {})))!;
    TsuUpdateGate goi(Future<List<String>> Function() doc) => TsuUpdateGate(
      product: 'sounddb',
      channel: 'github',
      platform: 'android',
      version: appVersion,
      store: InMemoryKeyValueStore(),
      source: _Nguon(() async => m),
      keys: khoa,
      officialCerts: khoaDung,
      readSigners: doc,
    );
    final dung = goi(() async => [khoaDung]);
    await t.runAsync(dung.check);
    expect(dung.isLocked, isFalse);
    final hong = goi(() async => throw Exception());
    await t.runAsync(hong.check);
    expect(hong.isUnofficial, isTrue);

    await moApp(t, goi(() async => ['cd' * 32]));
    expect(find.text('Phiên bản không chính thức'), findsOneWidget);
    expect(
      t.widgetList<TsuButton>(find.byType(TsuButton)).map((b) => (b.child as Text).data),
      unorderedEquals(['Tải bản chính thức', 'Xuất dữ liệu']),
    );
  });

  testWidgets('hộp thoại khoá có logo kèm huy hiệu bản cũ', (t) async {
    final m = (await t.runAsync(() => banKe(kenhMoi)))!;
    await moApp(t, cong(() async => m));
    expect(t.widget<TsuUpdateBadge>(find.byType(TsuUpdateBadge)).soBanCham, 1);
  });

  testWidgets('hai nút mở hộp thoại trên lớp khoá', (t) async {
    final m = (await t.runAsync(() => banKe(kenhMoi)))!;
    await moApp(t, cong(() async => m));
    await t.tap(find.text('Xuất dữ liệu'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('backup-password')).hitTestable(), findsOneWidget);
    await t.tap(find.text('Huỷ').evaluate().isEmpty ? find.text('Hủy') : find.text('Huỷ'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cập nhật ngay'));
    await t.pumpAndSettle();
    expect(find.textContaining('sound.tsumind.com'), findsWidgets);
  });

  testWidgets('đang đo thì khoá: nhả micro, không đo lại được; mở khoá thì đo tiếp được', (t) async {
    var tra = (await t.runAsync(() => banKe(const {})))!;
    final g = cong(() async => tra);
    final mic = _Mic();
    final s = (await t.runAsync(() => services(input: mic)))!;
    await t.pumpWidget(SoundDbApp(services: s, updateGate: g));
    await t.pumpAndSettle();
    await t.runAsync(s.measurement.start);
    expect((s.measurement.state, mic.mo), (MeterState.running, true));

    tra = (await t.runAsync(() => banKe(kenhMoi)))!;
    await t.runAsync(g.check);
    await t.pump();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect((s.measurement.state, mic.mo), (MeterState.paused, false));
    await t.runAsync(s.measurement.start);
    expect(mic.mo, isFalse);

    tra = (await t.runAsync(() => banKe(const {})))!;
    await t.runAsync(g.check);
    await t.pumpAndSettle();
    await t.runAsync(s.measurement.start);
    expect(mic.mo, isTrue);
    await t.runAsync(s.measurement.pause);
  });

  /// Xuống nền (mở trình duyệt tải bản mới) rồi quay lại.
  Future<void> xuongNenRoiQuayLai(WidgetTester t) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
  }

  testWidgets('đang mở Đồng bộ thiết bị thì khoá: đóng cổng, quay lại từ nền cũng không mở; mở khoá thì mở lại', (
    t,
  ) async {
    var tra = (await t.runAsync(() => banKe(const {})))!;
    final g = cong(() async => tra);
    final link = _CongLink();
    final s = (await t.runAsync(() => services(link: (store) => _LinkGia(store, link))))!;
    await t.pumpWidget(SoundDbApp(services: s, updateGate: g));
    await t.pumpAndSettle();
    Future<void> cho() async {
      // Đẩy Lịch sử vào kho qua SQLite chạy trên luồng thật.
      for (var i = 0; i < 6; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    t
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => const DeviceSyncPage()))
        .ignore();
    await cho();
    expect(link.mo, isTrue);

    tra = (await t.runAsync(() => banKe(kenhMoi)))!;
    await t.runAsync(g.check);
    await cho();
    expect(link.mo, isFalse);
    await xuongNenRoiQuayLai(t);
    await cho();
    expect(link.mo, isFalse);

    tra = (await t.runAsync(() => banKe(const {})))!;
    await t.runAsync(g.check);
    await cho();
    expect(link.mo, isTrue);
    await t.pumpWidget(const SizedBox());
    await cho();
  });

  testWidgets('mất mạng: dùng app bình thường', (t) async {
    await moApp(t, cong(() async => throw const SocketException('x')));
    expect(find.text('Cần cập nhật ứng dụng'), findsNothing);
  });
}
