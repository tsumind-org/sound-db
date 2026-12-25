// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show showTsuOpenExternal;
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import 'app_scope.dart';
import 'l10n/l10n.dart';
import 'features/analysis/analysis_page.dart';
import 'features/history/history_page.dart';
import 'features/meter/meter_page.dart';
import 'features/settings/backup_section.dart';
import 'features/settings/settings_page.dart';
import 'features/tools/tools_page.dart';
import 'services/measurement.dart';
import 'services/update_gate.dart';
import 'theme/app_theme.dart';

class SoundDbApp extends StatelessWidget {
  const SoundDbApp({super.key, required this.services, this.updateGate});

  final AppServices services;

  /// Có bản mới thì khoá toàn bộ chức năng, chỉ còn cập nhật và xuất dữ liệu. `null` chỉ dùng trong test màn hình.
  final TsuUpdateGate? updateGate;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: services,
      child: ListenableBuilder(
        listenable: services.settings,
        builder: (context, _) => MaterialApp(
          title: 'Sound Db',
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            // Chuỗi/định dạng dùng ngoài cây widget (dịch vụ, format.dart) theo đúng ngôn ngữ đang hiển thị.
            setActiveLocale(Localizations.localeOf(context));
            final gate = updateGate;
            if (gate == null) return child!;
            return TsuUpdateGateView(
              gate: gate,
              onUpdate: (c) => showTsuOpenExternal(c, downloadPage, ten: 'Sound Db', dich: 'trang tải bản mới'),
              onExport: BackupSection.export,
              logo: Image.asset('assets/brand/icon-512.png', filterQuality: FilterQuality.medium),
              child: UpdateLockScope(
                gate: gate,
                child: _StopWhenLocked(gate: gate, measurement: services.measurement, child: child!),
              ),
            );
          },
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: services.settings.theme.mode,
          // null = theo hệ thống; hệ thống dùng ngôn ngữ chưa hỗ trợ ⇒ tiếng Anh (PRODUCT_POLICY mục 1.1).
          locale: services.settings.locale,
          localeResolutionCallback: (device, _) => resolveAppLocale(device),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            // ignore: deprecated_member_use
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            // ignore: deprecated_member_use
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const HomeShell(),
        ),
      ),
    );
  }
}

/// Khoá chờ cập nhật thì nhả micro ngay; phiên đang đo giữ nguyên để tiếp tục khi mở khoá.
class _StopWhenLocked extends StatefulWidget {
  const _StopWhenLocked({required this.gate, required this.measurement, required this.child});
  final TsuUpdateGate gate;
  final MeasurementController measurement;
  final Widget child;

  @override
  State<_StopWhenLocked> createState() => _StopWhenLockedState();
}

class _StopWhenLockedState extends State<_StopWhenLocked> {
  // Nghe thẳng cổng, không đợi dựng khung hình: cửa sổ thu nhỏ vẫn phải nhả micro ngay.
  void _onGate() => widget.measurement.setBlocked(widget.gate.isLocked);

  @override
  void initState() {
    super.initState();
    widget.gate.addListener(_onGate);
    _onGate();
  }

  @override
  void didUpdateWidget(_StopWhenLocked old) {
    super.didUpdateWidget(old);
    if (old.gate == widget.gate && old.measurement == widget.measurement) return;
    old.gate.removeListener(_onGate);
    widget.gate.addListener(_onGate);
    _onGate();
  }

  @override
  void dispose() {
    widget.gate.removeListener(_onGate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon, this.page);
  final String Function(AppLocalizations l) label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}

const _destinations = [
  _Destination(_navMeter, Icons.speed_outlined, Icons.speed, MeterPage()),
  _Destination(_navAnalysis, Icons.graphic_eq_outlined, Icons.graphic_eq, AnalysisPage()),
  _Destination(_navTools, Icons.tune_outlined, Icons.tune, ToolsPage()),
  _Destination(_navHistory, Icons.history_outlined, Icons.history, HistoryPage()),
  _Destination(_navSettings, Icons.settings_outlined, Icons.settings, SettingsPage()),
];

String _navMeter(AppLocalizations l) => l.navMeter;
String _navAnalysis(AppLocalizations l) => l.navAnalysis;
String _navTools(AppLocalizations l) => l.navTools;
String _navHistory(AppLocalizations l) => l.navHistory;
String _navSettings(AppLocalizations l) => l.navSettings;

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    // Trang ẩn của IndexedStack vẫn bật TickerMode (Visibility.maintain) ⇒ tắt rõ ràng: hoạt ảnh trang ẩn dừng và màn
    // cần dữ liệu tốn CPU (Bộ chỉnh âm xin dò cao độ) biết mình có đang hiển thị không (QA-11).
    final body = IndexedStack(
      index: _index,
      children: [
        for (var i = 0; i < _destinations.length; i++) TickerMode(enabled: i == _index, child: _destinations[i].page),
      ],
    );
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Sound Db', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              destinations: [
                for (final d in _destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label(context.l10n)),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final d in _destinations)
            NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label(context.l10n)),
        ],
      ),
    );
  }
}
