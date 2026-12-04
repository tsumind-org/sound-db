// S8 (ADR-0008, PRODUCT_POLICY 3.6, 3.7, 4.1, 7.4, 7.6; phiếu HD-0013): quyền lợi TsuMIND Pro trên THIẾT BỊ - `.tsulic`
// kiểm chữ ký ngoại tuyến + cửa hàng; không tài khoản, không máy chủ quyền lợi. Màn mua tự nguyện, ô xác nhận không chọn sẵn.
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sound_db/app.dart';
import 'package:sound_db/app_scope.dart';
import 'package:sound_db/data/database.dart';
import 'package:sound_db/l10n/app_localizations.dart';
import 'package:sound_db/legacy_cleanup.dart';
import 'package:sound_db/pro/license_keys.dart';
import 'package:sound_db/pro/pro_page.dart';
import 'package:sound_db/pro/pro_service.dart';
import 'package:sound_db/pro/store_pro.dart';
import 'package:sound_db/services/measurement.dart';
import 'package:sound_db/services/settings.dart';
import 'package:sound_db/theme/app_theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

/// Khoá ký CHỈ dùng trong test (hạt giống cố định, ai cũng biết) - không bao giờ ghim vào app.
const _kid = 'tsu-lic-2099';
final _keyPair = Ed25519().newKeyPairFromSeed(List<int>.generate(32, (i) => i + 1));

String _b64(List<int> b) => base64Url.encode(b).replaceAll('=', '');

var _seq = 0;

Future<String> _license({String product = 'sounddb', String kind = 'pro', required DateTime until}) async {
  final id = List<int>.generate(16, (i) => (i * 7 + ++_seq) & 0xff);
  final payload = <String, Object>{
    'issued_at': 1767225600,
    'kind': kind,
    'lic_id': _b64(id),
    'pro_until': kind == 'pro' ? until.millisecondsSinceEpoch ~/ 1000 : 0,
    'product': product,
    'v': 1,
  };
  final bytes = utf8.encode(jsonEncode(payload));
  final sig = await Ed25519().sign(bytes, keyPair: await _keyPair);
  return '${_b64(bytes)}.${_b64(sig.bytes)}.$_kid';
}

class _FakeStore implements StoreProSource {
  _FakeStore(this.active);
  bool active;
  int calls = 0;
  @override
  Future<bool> hasActivePro() async {
    calls++;
    return active;
  }
}

Future<LocalStore> _store() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  return LocalStore.openAt('${Directory.systemTemp.createTempSync('sounddb-pro').path}/db.sqlite');
}

Future<ProService> _pro(LocalStore store, {StoreProSource? shop, bool offline = false}) async {
  final pub = await (await _keyPair).extractPublicKey();
  final kv = LocalKeyValueStore(store);
  return ProService.withKv(
    kv,
    licenses: TsuLicenseStore(
      verifier: TsuLicenseVerifier(product: sounddbProductId, publicKeys: {_kid: pub.bytes}),
      store: kv,
    ),
    storeSource: shop ?? const NoStoreProSource(),
    offline: () => offline,
  );
}

Future<AppServices> _services({ProService? pro}) async {
  final store = await _store();
  final settings = Settings(store);
  await settings.load();
  return AppServices(
    store: store,
    settings: settings,
    measurement: MeasurementController(settings),
    pro: pro ?? ProService(store),
    deviceModel: 'Máy thử',
  );
}

Widget _app(AppServices s, {Locale locale = const Locale('vi')}) => AppScope(
  services: s,
  child: MaterialApp(
    theme: buildTheme(Brightness.light),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: const ProPage(),
  ),
);

void main() {
  test('lần chạy đầu xoá khoá cục bộ của JWS/JWKS/mã cài đặt + thông báo 7.3 + nhắc đăng nhập LG3 (HD-0013)', () async {
    final store = await _store();
    final keys = [legacyProNoticeKey, ...legacySignInReminderKeys, ...legacyEntitlementKeys];
    expect(
      legacyEntitlementKeys,
      containsAll(['tsu.entitlements.jws', 'tsu.entitlements.jwks', 'tsu.installation_id']),
    );
    for (final k in keys) {
      await store.setValue(k, '1');
    }
    await ProService(store).load();
    for (final k in keys) {
      expect(await store.getValue(k), isNull, reason: k);
    }
    expect(legacySecureKeys, contains('sounddb.refresh_token'));
  });

  test('bản app chưa có khoá công khai thật: mọi .tsulic bị từ chối (unknownKey), không lưu gì', () async {
    final store = await _store();
    final pro = ProService(store);
    await pro.load();
    final text = await _license(until: DateTime.utc(2099));
    await expectLater(
      pro.addLicense(text),
      throwsA(isA<TsuLicenseException>().having((e) => e.error, 'error', TsuLicenseError.unknownKey)),
    );
    expect(await store.getValue(TsuLicenseStore.storageKey), isNull);
    expect(pro.isPro, isFalse);
  });

  test('khoá ghim KHÔNG phải khoá mẫu công khai của bộ quy ước (templates/tsulic/vectors.json)', () {
    const sample = '6e44c18fad42f030f11c03b86920244212834d849e83d8d3816a486282984ebc';
    for (final e in tsuLicensePublicKeys.entries) {
      final hex = e.value.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      expect(hex, isNot(sample), reason: e.key);
      expect(e.key, matches(RegExp(r'^tsu-lic-[0-9]{4}$')));
      expect(e.value, hasLength(32));
    }
    // Nạp thử: khoá bậc nhỏ / sai độ dài ⇒ ArgumentError ngay lúc dựng.
    expect(() => TsuLicenseVerifier(product: sounddbProductId, publicKeys: tsuLicensePublicKeys), returnsNormally);
  });

  test('.tsulic Pro còn hạn ⇒ Pro + huy hiệu + proUntil; lưu lại và kiểm lại ở lần mở sau', () async {
    final store = await _store();
    final pro = await _pro(store);
    await pro.load();
    final until = DateTime.utc(2099, 1, 1);
    await pro.addLicense(await _license(until: until));
    expect(pro.isPro, isTrue);
    expect(pro.proUntil, until);
    expect(pro.badge, TsuBadgeKind.pro);

    final again = await _pro(store);
    await again.load();
    expect(again.isPro, isTrue, reason: 'đọc lại từ kho, kiểm chữ ký lại');
  });

  test('.tsulic hết hạn: không Pro nhưng giữ proUntil để nhắc 7.6; sai sản phẩm / hỏng ⇒ từ chối', () async {
    final store = await _store();
    final pro = await _pro(store);
    await pro.load();
    final past = DateTime.utc(2025, 1, 1);
    await pro.addLicense(await _license(until: past));
    expect(pro.isPro, isFalse);
    expect(pro.proUntil, past);
    expect(pro.badge, TsuBadgeKind.none);

    await expectLater(
      pro.addLicense(await _license(product: 'qulythuchi', until: DateTime.utc(2099))),
      throwsA(isA<TsuLicenseException>().having((e) => e.error, 'error', TsuLicenseError.wrongProduct)),
    );
    await expectLater(pro.addLicense('khong-phai-giay-phep'), throwsA(isA<TsuLicenseException>()));
    // Giấy phép mọi sản phẩm (`*`) nhận được.
    await pro.addLicense(await _license(product: '*', until: DateTime.utc(2099)));
    expect(pro.isPro, isTrue);
  });

  test('Ủng hộ (donor) chỉ cho huy hiệu Ủng hộ, không mở Pro; ẩn huy hiệu ⇒ none và lưu cục bộ (4.1)', () async {
    final store = await _store();
    final pro = await _pro(store);
    await pro.load();
    await pro.addLicense(await _license(kind: 'donor', until: DateTime.utc(1970)));
    expect(pro.isPro, isFalse);
    expect(pro.badge, TsuBadgeKind.donor);
    await pro.setBadgeDisplay(TsuBadgeKind.none);
    expect(pro.badge, TsuBadgeKind.none);
    final again = await _pro(store);
    await again.load();
    expect(again.badgeDisplay, TsuBadgeKind.none);
  });

  test(
    'cửa hàng báo Pro ⇒ activeNow (có Pro, không ngày hết hạn ⇒ không nhắc 7.6); ngoại tuyến ⇒ không hỏi cửa hàng',
    () async {
      final store = await _store();
      final shop = _FakeStore(true);
      final pro = await _pro(store, shop: shop);
      await pro.load();
      expect(shop.calls, 0, reason: 'load() không gọi mạng');
      await pro.refresh();
      expect(pro.isPro, isTrue);
      expect(pro.proUntil, isNull);

      final offlineShop = _FakeStore(true);
      final off = await _pro(store, shop: offlineShop, offline: true);
      await off.refresh();
      expect(offlineShop.calls, 0);
      expect(off.isPro, isFalse);
    },
  );

  test('trang Pro/Ủng hộ ngoài cửa hàng dẫn đúng hợp đồng 7.4 (không kèm định danh)', () {
    expect(proBuyUrl.toString(), 'https://tsumind.com/pro?app=sounddb');
    expect(donateUrl.toString(), 'https://tsumind.com/ung-ho?app=sounddb');
    expect(isPlayBuild, isFalse);
  });

  test('quyền lợi Pro chỉ cái đang chạy thật: Q1 huy hiệu + Q2 chủ đề màu (Phase S5)', () {
    expect(soundDbProBenefits, {ProBenefit.badge, ProBenefit.proTheme});
  });

  testWidgets('màn Pro: dán .tsulic ⇒ kiểm chữ ký trên máy ⇒ dòng trạng thái đổi sang Pro', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final store = (await tester.runAsync(_store))!;
    final pro = (await tester.runAsync(() => _pro(store)))!;
    final s = (await tester.runAsync(() => _services(pro: pro)))!;
    final text = (await tester.runAsync(() => _license(until: DateTime.utc(2099, 6, 1))))!;
    await tester.pumpWidget(_app(s));
    await tester.pumpAndSettle();
    final l = lookupAppLocalizations(const Locale('vi'));
    expect(find.text(l.proFreeLine), findsOneWidget);

    await tester.tap(find.byKey(const Key('license-paste')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('license-paste-field')), text);
    await tester.tap(find.byKey(const Key('license-paste-ok')));
    // SQLite ffi chạy trên luồng thật; huy hiệu Pro có hiệu ứng liên tục ⇒ pump theo bước, không pumpAndSettle.
    for (var k = 0; k < 5; k++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(pro.isPro, isTrue);
    expect(find.text(l.licenseAdded), findsOneWidget);
    expect(find.textContaining('TsuMIND Pro tới'), findsOneWidget);
  });

  for (final (locale, strings) in [
    (const Locale('vi'), ProPurchaseStrings.vi),
    (const Locale('en'), ProPurchaseStrings.en),
  ]) {
    testWidgets('màn mua ${locale.languageCode}: câu định vị → quyền lợi → điều khoản → ô xác nhận không chọn sẵn', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      final s = (await tester.runAsync(_services))!;
      await tester.pumpWidget(_app(s, locale: locale));
      await tester.pumpAndSettle();

      expect(find.text(strings.positioning), findsOneWidget);
      expect(find.byKey(const ValueKey('tsu-pro-benefit-badge')), findsOneWidget);
      expect(find.byKey(const ValueKey('tsu-pro-benefit-proTheme')), findsOneWidget);
      expect(find.text(strings.termsFor(proPriceVnd)), findsOneWidget);
      // Thứ tự bắt buộc 3.7.3: định vị trên điều khoản, điều khoản trên ô xác nhận, ô xác nhận trên nút mua.
      final y = [
        find.byKey(const ValueKey('tsu-pro-positioning')),
        find.byKey(const ValueKey('tsu-pro-terms')),
        find.byKey(const ValueKey('tsu-pro-confirm')),
        find.byKey(const ValueKey('tsu-pro-buy')),
      ].map((f) => tester.getTopLeft(f).dy).toList();
      expect(y, orderedEquals([...y]..sort()));

      final buy = find.byKey(const ValueKey('tsu-pro-buy'));
      expect(tester.widget<CheckboxListTile>(find.byKey(const ValueKey('tsu-pro-confirm'))).value, isFalse);
      expect(tester.widget<FilledButton>(buy).onPressed, isNull, reason: 'nút mua vô hiệu tới khi đánh dấu');
      await tester.ensureVisible(find.byKey(const ValueKey('tsu-pro-confirm')));
      await tester.tap(find.byKey(const ValueKey('tsu-pro-confirm')));
      await tester.pump();
      expect(tester.widget<FilledButton>(buy).onPressed, isNotNull);
      // Ủng hộ là lựa chọn riêng, có mặt nhưng không thay nút mua.
      expect(find.byKey(const Key('pro-donate')), findsOneWidget);
    });
  }

  testWidgets('3.8: mở app 5 lần, chưa Pro ⇒ 0 lời mời Pro tự hiện', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final s = (await tester.runAsync(_services))!;
    for (var i = 0; i < 5; i++) {
      await tester.pumpWidget(SoundDbApp(key: ValueKey(i), services: s));
      // SQLite ffi chạy trên luồng thật: chờ ngoài fake async để lượt xét nhắc (7.6) chạy hết rồi mới kiểm.
      for (var k = 0; k < 3; k++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pumpAndSettle();
      }
      expect(find.byType(Dialog), findsNothing, reason: 'lần mở ${i + 1}');
      expect(find.byType(BottomSheet), findsNothing, reason: 'lần mở ${i + 1}');
      expect(find.byType(SnackBar), findsNothing, reason: 'lần mở ${i + 1}');
      expect(find.byType(ProPurchaseSheet), findsNothing, reason: 'lần mở ${i + 1}');
    }
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    s.measurement.dispose();
  });

  test('app không còn đường gửi dữ liệu đo, đăng nhập hay máy chủ quyền lợi (N2, ADR-0008, ADR-0009)', () {
    final offenders = <String>[];
    final banned = RegExp(
      r'/api/v1/(sync|sessions|me|auth)|/auth/app/start|SyncService|dirtyRecords|EntitlementsRepository|'
      r'EntitlementVerifier|DiscoveryJwks|InstallationId|TsuMindEntitlementsApi|TsuAccountTile|TsuXdLink|DpopSigner',
    );
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      if (f.path.contains('${Platform.pathSeparator}l10n${Platform.pathSeparator}')) continue;
      if (banned.hasMatch(f.readAsStringSync())) offenders.add(f.path);
    }
    expect(offenders, isEmpty);
  });
}
