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
import 'package:sound_db/services/audio_input.dart';
import 'package:sound_db/services/measurement.dart';
import 'package:sound_db/services/update_gate.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show InMemoryKeyValueStore, TsuButton, TsuLinkPolicy;
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import 'app_screens_test.dart' show services;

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

  testWidgets('mất mạng: dùng app bình thường', (t) async {
    await moApp(t, cong(() async => throw const SocketException('x')));
    expect(find.text('Cần cập nhật ứng dụng'), findsNothing);
  });
}
