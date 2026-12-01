// PRO3 + SYN1 (ADR-0009, PRODUCT_POLICY 3.7, 7): màn mua TsuMIND Pro tự nguyện, quyền lợi chỉ cái đang chạy thật,
// ô xác nhận không chọn sẵn, và app không còn đường gửi dữ liệu đo lên mạng.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sound_db/app.dart';
import 'package:sound_db/app_scope.dart';
import 'package:sound_db/data/database.dart';
import 'package:sound_db/l10n/app_localizations.dart';
import 'package:sound_db/pro/pro_page.dart';
import 'package:sound_db/pro/pro_service.dart';
import 'package:sound_db/services/measurement.dart';
import 'package:sound_db/services/settings.dart';
import 'package:sound_db/sync/auth_service.dart';
import 'package:sound_db/theme/app_theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

Future<AppServices> _services() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final store = await LocalStore.openAt('${Directory.systemTemp.createTempSync('sounddb-pro').path}/db.sqlite');
  final settings = Settings(store);
  await settings.load();
  final auth = AuthService(settings);
  return AppServices(
    store: store,
    settings: settings,
    measurement: MeasurementController(settings),
    auth: auth,
    pro: ProService(store, auth, settings),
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
  test('khởi động xoá khoá cục bộ của thông báo Pro 7.3 + nhắc đăng nhập LG3 (AUTH 14.4.2 điểm 6)', () async {
    final s = await _services();
    for (final k in [legacyProNoticeKey, ...legacySignInReminderKeys]) {
      await s.store.setValue(k, '1');
    }
    await s.pro.load();
    for (final k in [legacyProNoticeKey, ...legacySignInReminderKeys]) {
      expect(await s.store.getValue(k), isNull, reason: k);
    }
  });

  test('trang Pro/Ủng hộ ngoài cửa hàng dẫn đúng hợp đồng 7.4', () {
    expect(proBuyUrl.toString(), 'https://tsudev.com/pro?app=sounddb');
    expect(donateUrl.toString(), 'https://tsudev.com/ung-ho?app=sounddb');
    expect(isPlayBuild, isFalse);
  });

  test('quyền lợi Pro chỉ cái đang chạy thật: Q1 huy hiệu + Q2 chủ đề màu (Phase S5)', () {
    expect(soundDbProBenefits, {ProBenefit.badge, ProBenefit.proTheme});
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

  testWidgets('3.8: mở app 5 lần, chưa đăng nhập, chưa Pro ⇒ 0 lời mời Pro/đăng nhập tự hiện', (tester) async {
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

  test('app không còn đường gửi dữ liệu đo lên mạng (N2, ADR-0009)', () {
    final offenders = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final text = f.readAsStringSync();
      if (RegExp(r"/api/v1/(sync|sessions)|SyncService|dirtyRecords").hasMatch(text)) offenders.add(f.path);
    }
    expect(offenders, isEmpty);
  });
}
