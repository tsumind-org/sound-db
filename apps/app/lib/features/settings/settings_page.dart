import 'package:flutter/material.dart';
import 'package:tsumind_ui/tsumind_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_scope.dart';
import '../../core/format.dart';
import '../../l10n/l10n.dart';
import '../../pro/pro_page.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.g.dart';
import '../../widgets/common.dart';
import 'backup_section.dart';
import 'device_sync_page.dart';
import 'calibration.dart';

/// Website sản phẩm (Giới thiệu).
const siteUrl = String.fromEnvironment('SOUNDDB_SITE', defaultValue: 'https://sound.tsumind.com');

const appVersion = String.fromEnvironment('SOUNDDB_VERSION', defaultValue: '26.12.0101');

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final settings = services.settings;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: ListenableBuilder(
        listenable: Listenable.merge([settings, services.pro]),
        builder: (context, _) {
          final p = context.palette;
          final l = context.l10n;
          Widget header(String text) => Padding(
            padding: const EdgeInsets.fromLTRB(SdbSpacing.s4, SdbSpacing.s6, SdbSpacing.s4, SdbSpacing.s2),
            child: Text(
              text,
              style: TextStyle(color: p.textLink, fontWeight: FontWeight.w600),
            ),
          );
          return ListView(
            children: [
              header('TsuMIND Pro'),
              const _ProSection(),
              header(l.sectionCalibration),
              ListTile(
                leading: const Icon(Icons.tune),
                title: Text(l.micCalibration),
                subtitle: Text(
                  settings.calibrated
                      ? l.calibratedOffset(formatDb(settings.calibrationOffsetDb, digits: 2))
                      : l.notCalibratedOffset(formatDb(settings.calibrationOffsetDb, digits: 0)),
                ),
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CalibrationPage())),
              ),
              header(l.sectionBackup),
              const BackupSection(),
              ListTile(
                key: const Key('device-sync'),
                leading: const Icon(Icons.devices_outlined),
                title: Text(l.deviceSync),
                subtitle: Text(l.deviceSyncHint),
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const DeviceSyncPage())),
              ),
              const _WipeTile(),
              header(l.sectionTheme),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: SdbSpacing.s4),
                child: SegmentedButton<ThemeChoice>(
                  segments: [
                    ButtonSegment(
                      value: ThemeChoice.light,
                      icon: const Icon(Icons.light_mode_outlined),
                      label: Text(l.themeLight),
                    ),
                    ButtonSegment(
                      value: ThemeChoice.dark,
                      icon: const Icon(Icons.dark_mode_outlined),
                      label: Text(l.themeDark),
                    ),
                    ButtonSegment(
                      value: ThemeChoice.system,
                      icon: const Icon(Icons.monitor_outlined),
                      label: Text(l.themeSystem),
                    ),
                  ],
                  selected: {settings.theme},
                  onSelectionChanged: (v) => settings.setTheme(v.first),
                ),
              ),
              // Q2 (ADR-0009, PRODUCT_POLICY 3.7.3): chưa Pro vẫn thấy đủ mẫu màu, chỉ "Mặc định" chọn được.
              Padding(
                padding: const EdgeInsets.fromLTRB(SdbSpacing.s4, SdbSpacing.s4, SdbSpacing.s4, 0),
                child: TsuProThemePicker(
                  key: const Key('pro-theme-picker'),
                  selectedId: settings.proThemeId,
                  hasPro: services.pro.isPro,
                  highContrast: MediaQuery.highContrastOf(context),
                  onChanged: settings.setProThemeId,
                  onLearnMore: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ProPage())),
                ),
              ),
              header(l.sectionLanguage),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: SdbSpacing.s4),
                // Tên ngôn ngữ viết bằng chính ngôn ngữ đó (không dịch) để ai cũng tìm được.
                child: SegmentedButton<String>(
                  key: const Key('language-choice'),
                  segments: [
                    ButtonSegment(value: '', label: Text(l.languageSystem)),
                    const ButtonSegment(value: 'vi', label: Text('Tiếng Việt')),
                    const ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {settings.localeCode ?? ''},
                  onSelectionChanged: (v) => settings.setLocaleCode(v.first.isEmpty ? null : v.first),
                ),
              ),
              header(l.sectionMeasurement),
              SwitchListTile(
                title: Text(l.keepScreenOn),
                value: settings.keepScreenOn,
                onChanged: settings.setKeepScreenOn,
              ),
              ListTile(
                title: Text(l.a4Reference),
                subtitle: Text(formatHz(settings.a4Hz)),
                trailing: SizedBox(
                  width: 200,
                  child: Slider(min: 415, max: 466, divisions: 51, value: settings.a4Hz, onChanged: settings.setA4),
                ),
              ),
              header(l.sectionPrivacy),
              SwitchListTile(
                title: Text(l.offlineMode),
                subtitle: Text(l.offlineModeHint),
                value: settings.offlineMode,
                onChanged: settings.setOfflineMode,
              ),
              ListTile(
                leading: const Icon(Icons.shield_outlined),
                title: Text(l.audioNeverLeaves),
                subtitle: Text(l.audioNeverLeavesHint),
              ),
              header(l.sectionAbout),
              ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/brand/icon-512.png',
                    width: 40,
                    height: 40,
                    semanticLabel: l.logoSemantics,
                  ),
                ),
                title: const Text('Sound Db'),
                subtitle: Text(l.versionLine(appVersion)),
                onTap: () => launchUrl(Uri.parse(siteUrl), mode: LaunchMode.externalApplication),
              ),
              ListTile(
                leading: const TsuMindMark(size: 24),
                title: const Text('tsumind.com'),
                onTap: () => launchUrl(Uri.parse('https://tsumind.com'), mode: LaunchMode.externalApplication),
              ),
              const SizedBox(height: SdbSpacing.s8),
            ],
          );
        },
      ),
    );
  }
}

/// Mục TsuMIND Pro (PRODUCT_POLICY 3.7.2, ADR-0008): không tài khoản - trạng thái quyền lợi trên thiết bị (`.tsulic` /
/// cửa hàng), lối vào màn Pro thụ động, lựa chọn hiện/ẩn huy hiệu (4.1, lưu cục bộ).
class _ProSection extends StatelessWidget {
  const _ProSection();

  @override
  Widget build(BuildContext context) {
    final pro = AppScope.of(context).pro;
    final until = pro.proUntil;
    final l = context.l10n;
    final active = pro.isPro;
    final hasBadge = pro.status.badge(DateTime.now()) != TsuBadgeKind.none;
    return Column(
      children: [
        ListTile(
          key: const Key('pro-tile'),
          leading: const Icon(Icons.workspace_premium_outlined),
          title: TsuNameWithBadge(
            name: active ? (until == null ? 'TsuMIND Pro' : l.proUntil(formatDate(until.toLocal()))) : l.freePlan,
            badge: pro.badge,
          ),
          subtitle: Text(active ? l.proTileOn : l.proTileOff),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ProPage())),
        ),
        if (hasBadge)
          SwitchListTile(
            key: const Key('badge-display'),
            secondary: const Icon(Icons.verified_outlined),
            title: Text(l.showBadge),
            subtitle: Text(l.showBadgeHint),
            value: pro.badgeDisplay != TsuBadgeKind.none,
            onChanged: (on) => pro.setBadgeDisplay(on ? TsuBadgeKind.both : TsuBadgeKind.none),
          ),
      ],
    );
  }
}

/// Xoá dữ liệu cục bộ (Lịch sử, hiệu chuẩn, cài đặt, giấy phép đã nhập) - mọi dữ liệu chỉ ở thiết bị (ADR-0009).
class _WipeTile extends StatelessWidget {
  const _WipeTile();

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;
    return ListTile(
      key: const Key('wipe-local'),
      leading: Icon(Icons.delete_forever_outlined, color: p.danger),
      title: Text(l.wipeLocal),
      subtitle: Text(l.wipeLocalHint),
      onTap: () async {
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l.wipeConfirmTitle),
            content: Text(l.wipeConfirmBody),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
              FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.delete)),
            ],
          ),
        );
        if (ok != true) return;
        await services.store.wipe();
        await services.link.wipe();
        await services.settings.load();
        await services.pro.load();
      },
    );
  }
}
