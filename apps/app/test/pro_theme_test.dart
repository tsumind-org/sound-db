// S5 (ADR-0009, PRODUCT_POLICY 3.7.1 Q2, DESIGN_SYSTEM 1.3): chủ đề màu Pro ở Cài đặt › Giao diện. Chưa Pro chỉ
// "Mặc định" chọn được; chủ đề chỉ đổi nền/viền/nhấn, chữ + màu ngưỡng mức đo giữ nguyên và vẫn đạt tương phản.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sound_db/app_scope.dart';
import 'package:sound_db/data/database.dart';
import 'package:sound_db/features/settings/settings_page.dart';
import 'package:sound_db/l10n/app_localizations.dart';
import 'package:sound_db/pro/pro_service.dart';
import 'package:sound_db/services/measurement.dart';
import 'package:sound_db/services/settings.dart';
import 'package:sound_db/sync/auth_service.dart';
import 'package:sound_db/theme/app_theme.dart';
import 'package:sound_db/theme/tokens.g.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

double _lum(Color c) {
  double ch(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _contrast(Color a, Color b) {
  final la = _lum(a), lb = _lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Future<(AppServices, LocalStore)> _services() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final store = await LocalStore.openAt('${Directory.systemTemp.createTempSync('sounddb-theme').path}/db.sqlite');
  final settings = Settings(store);
  await settings.load();
  final auth = AuthService(settings);
  final s = AppServices(
    store: store,
    settings: settings,
    measurement: MeasurementController(settings),
    auth: auth,
    pro: ProService(store, auth, settings),
    deviceModel: 'Máy thử',
  );
  return (s, store);
}

void main() {
  for (final t in TsuProTheme.all) {
    for (final b in Brightness.values) {
      test('chủ đề ${t.id} ${b.name}: chỉ đổi nền/nhấn, chữ + ngưỡng mức đo giữ nguyên, tương phản đạt', () {
        // buildTheme dựng cả thanh điều hướng của tsumind_ui - ném lỗi nếu biểu tượng/nền < 3:1.
        final theme = buildTheme(b, pro: t);
        final p = theme.extension<SdbTheme>()!.palette;
        final base = b == Brightness.dark ? SdbPalette.dark : SdbPalette.light;
        final q = t.of(b);
        expect(p.primary, q.primary);
        expect(p.bgBase, q.bgBase);
        expect(theme.colorScheme.primary, q.primary);
        expect(theme.scaffoldBackgroundColor, q.bgBase);
        expect(p.textPrimary, base.textPrimary);
        expect(p.danger, base.danger);
        expect(p.chartLevelDanger, base.chartLevelDanger);
        expect(p.chartLevelSafe, base.chartLevelSafe);
        for (final bg in [p.bgBase, p.bgSurface, p.bgSubtle]) {
          expect(_contrast(p.textPrimary, bg), greaterThanOrEqualTo(4.5), reason: 'textPrimary');
          expect(_contrast(p.textSecondary, bg), greaterThanOrEqualTo(4.5), reason: 'textSecondary');
        }
        expect(_contrast(p.onPrimary, p.primary), greaterThanOrEqualTo(4.5), reason: 'onPrimary');
      });
    }
  }

  test('lựa chọn chủ đề lưu ở kho cục bộ, "Mặc định" xoá khoá', () async {
    final (s, store) = await _services();
    final id = TsuProTheme.all.first.id;
    await s.settings.setProThemeId(id);
    final again = Settings(store);
    await again.load();
    expect(again.proThemeId, id);
    await again.setProThemeId(null);
    expect(await store.getValue('setting.pro_theme'), isNull);
  });

  testWidgets('Cài đặt › Giao diện: chưa Pro thấy đủ chủ đề nhưng chỉ "Mặc định" chọn được', (tester) async {
    final (s, _) = (await tester.runAsync(_services))!;
    await tester.pumpWidget(AppScope(
      services: s,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const SettingsPage(),
      ),
    ));
    await tester.pump();
    final picker = find.byKey(const Key('pro-theme-picker'));
    await tester.scrollUntilVisible(picker, 200, scrollable: find.byType(Scrollable).first);
    expect(s.pro.isPro, isFalse);
    for (final t in TsuProTheme.all) {
      expect(find.byKey(ValueKey('tsu-pro-theme-${t.id}')), findsOneWidget);
    }
    expect(find.text(TsuProThemeStrings.vi.previewNote), findsOneWidget);
    final first = find.byKey(ValueKey('tsu-pro-theme-${TsuProTheme.all.first.id}'));
    await tester.ensureVisible(first);
    await tester.tap(first);
    await tester.pump();
    expect(s.settings.proThemeId, isNull);
    await tester.pumpWidget(const SizedBox());
    s.measurement.dispose();
  });
}
