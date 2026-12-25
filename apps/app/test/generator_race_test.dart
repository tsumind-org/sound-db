// Tệp riêng: audioplayers khởi tạo phần dùng chung một lần mỗi tiến trình, hai ca trong một tệp thì ca sau bị treo.
import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sound_db/features/tools/generator_tab.dart';
import 'package:sound_db/l10n/l10n.dart';
import 'package:sound_db/theme/app_theme.dart';

void main() {
  testWidgets('ra nền đúng lúc vừa bấm Phát: không phát sau lệnh dừng', (tester) async {
    final calls = <String>[];
    final cho = Completer<void>();
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const names = ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global'];
    for (final name in names) {
      messenger.setMockMethodCallHandler(MethodChannel(name), (call) async {
        calls.add(call.method);
        if (call.method == 'setReleaseMode') await cho.future;
        return null;
      });
    }
    addTearDown(() {
      for (final name in names) {
        messenger.setMockMethodCallHandler(MethodChannel(name), null);
      }
    });
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(Brightness.light),
      home: const Scaffold(body: GeneratorTab()),
    ));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Phát'), 200);
    await tester.tap(find.text('Phát'));
    await tester.pump();
    expect(calls, contains('setReleaseMode'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    cho.complete();
    await tester.pumpAndSettle();
    expect(calls.where((c) => c == 'resume' || c.startsWith('setSource')), isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  });
}
