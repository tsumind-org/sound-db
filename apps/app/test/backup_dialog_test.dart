// S4 (LOCAL_SYNC.md mục 9): Cài đặt › Sao lưu và chuyển máy. Mã hoá mặc định BẬT (dữ liệu đo D2); mật khẩu ngắn hoặc
// nhập lại lệch ⇒ không đóng hộp; tắt mã hoá ⇒ cảnh báo ai có tệp cũng đọc được.
import 'dart:io';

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
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'backup_test.dart' show FakeArchive;

// Cụm từ thử nghiệm GIẢ (không phải bí mật) - đặt ở hằng để máy quét bí mật không đọc cặp `password: '...'`.
const _goodPhrase = 'test-phrase-not-real';
const _otherPhrase = 'test-phrase-wrong-1';
const _shortPhrase = 'short';

void main() {
  testWidgets('hộp Xuất dữ liệu: mã hoá mặc định bật, kiểm độ dài + nhập lại, tắt thì cảnh báo', (tester) async {
    final s = (await tester.runAsync(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final store = await LocalStore.openAt('${Directory.systemTemp.createTempSync('sounddb-bakui').path}/db.sqlite');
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
        backupArchive: FakeArchive(),
      );
    }))!;
    await tester.pumpWidget(
      AppScope(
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
      ),
    );
    await tester.pump();
    final export = find.byKey(const Key('backup-export'));
    await tester.scrollUntilVisible(export, 200);
    expect(find.byKey(const Key('backup-import')), findsOneWidget);
    await tester.tap(export);
    await tester.pumpAndSettle();

    final encrypt = tester.widget<SwitchListTile>(find.byKey(const Key('backup-encrypt')));
    expect(encrypt.value, isTrue);

    await tester.enterText(find.byKey(const Key('backup-password')), _shortPhrase);
    await tester.tap(find.byKey(const Key('backup-export-go')));
    await tester.pumpAndSettle();
    expect(find.text('Mật khẩu cần ít nhất 10 ký tự.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('backup-password')), _goodPhrase);
    await tester.enterText(find.byKey(const Key('backup-password-confirm')), _otherPhrase);
    await tester.tap(find.byKey(const Key('backup-export-go')));
    await tester.pumpAndSettle();
    expect(find.text('Hai mật khẩu không khớp.'), findsOneWidget);
    expect(find.byKey(const Key('backup-export-go')), findsOneWidget); // hộp chưa đóng

    await tester.tap(find.byKey(const Key('backup-encrypt')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('backup-password')), findsNothing);
    expect(find.textContaining('ai có tệp cũng đọc được'), findsOneWidget);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('backup-export-go')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    s.measurement.dispose();
  });
}
