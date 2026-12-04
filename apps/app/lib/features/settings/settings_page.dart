import 'package:flutter/material.dart';
import 'package:tsumind_ui/tsumind_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_scope.dart';
import '../../core/format.dart';
import '../../l10n/l10n.dart';
import '../../pro/pro_page.dart';
import '../../sync/api_config.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.g.dart';
import '../../widgets/common.dart';
import '../account/account_actions.dart';
import 'backup_section.dart';
import 'calibration.dart';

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
        listenable: Listenable.merge([settings, services.auth, services.pro]),
        builder: (context, _) {
          final p = context.palette;
          final l = context.l10n;
          Widget header(String text) => Padding(
                padding: const EdgeInsets.fromLTRB(SdbSpacing.s4, SdbSpacing.s6, SdbSpacing.s4, SdbSpacing.s2),
                child: Text(text, style: TextStyle(color: p.textLink, fontWeight: FontWeight.w600)),
              );
          return ListView(children: [
            header(l.sectionAccount),
            const _AccountSection(),
            header(l.sectionCalibration),
            ListTile(
              leading: const Icon(Icons.tune),
              title: Text(l.micCalibration),
              subtitle: Text(settings.calibrated
                  ? l.calibratedOffset(formatDb(settings.calibrationOffsetDb, digits: 2))
                  : l.notCalibratedOffset(formatDb(settings.calibrationOffsetDb, digits: 0))),
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CalibrationPage())),
            ),
            header(l.sectionBackup),
            const BackupSection(),
            header(l.sectionTheme),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: SdbSpacing.s4),
              child: SegmentedButton<ThemeChoice>(
                segments: [
                  ButtonSegment(value: ThemeChoice.light, icon: const Icon(Icons.light_mode_outlined), label: Text(l.themeLight)),
                  ButtonSegment(value: ThemeChoice.dark, icon: const Icon(Icons.dark_mode_outlined), label: Text(l.themeDark)),
                  ButtonSegment(value: ThemeChoice.system, icon: const Icon(Icons.monitor_outlined), label: Text(l.themeSystem)),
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
                child: Image.asset('assets/brand/icon-512.png', width: 40, height: 40, semanticLabel: l.logoSemantics),
              ),
              title: const Text('Sound Db'),
              subtitle: Text(l.versionLine(appVersion)),
              onTap: () => launchUrl(Uri.parse(apiBase), mode: LaunchMode.externalApplication),
            ),
            ListTile(
              leading: const TsuDevMark(size: 24),
              title: const Text('tsudev.com'),
              onTap: () => launchUrl(Uri.parse('https://tsudev.com'), mode: LaunchMode.externalApplication),
            ),
            const SizedBox(height: SdbSpacing.s8),
          ]);
        },
      ),
    );
  }
}

/// Ô trạng thái TsuMIND Pro - lối vào Pro thụ động ở Cài đặt › Tài khoản (PRODUCT_POLICY 3.7.2), mở màn Pro / Ủng hộ.
class _ProTile extends StatelessWidget {
  const _ProTile();

  @override
  Widget build(BuildContext context) {
    final pro = AppScope.of(context).pro;
    final until = pro.proUntil;
    final l = context.l10n;
    final date = until == null ? '' : formatDate(until.toLocal());
    return ListTile(
      key: const Key('pro-tile'),
      leading: const Icon(Icons.workspace_premium_outlined),
      title: Text(pro.isPro ? l.proUntil(date) : l.freePlan),
      subtitle: Text(pro.isPro
          ? l.proTileOn
          : l.proTileOff),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ProPage())),
    );
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection();

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final auth = services.auth;
    final p = context.palette;
    final l = context.l10n;
    if (!auth.signedIn) {
      // Mục Tài khoản THỤ ĐỘNG (AUTH_AND_ACCOUNT 2.1 + 14.4, phiếu LG4): không màn chọn lối vào, không tự hiện.
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TsuAccountTile(
          state: TsuAccountState.signedOut,
          locale: Localizations.localeOf(context),
          onSignIn: () => AccountActions.signIn(context),
          onOpenAccountPage: () =>
              launchUrl(Uri.parse('${TsuMindEndpoints.origin}/tai-khoan'), mode: LaunchMode.externalApplication),
          onOpenWhy: () => launchUrl(TsuAccountStrings.whyUrl, mode: LaunchMode.externalApplication),
        ),
        if (AccountActions.scanSupported)
          ListTile(
            // Quét để đăng nhập (CROSS_DEVICE_LOGIN Đ1) - chức năng tự bản chất cần tài khoản, chỉ mở khi bấm.
            leading: const Icon(Icons.qr_code_scanner),
            title: Text(l.xdScanTitle),
            onTap: auth.busy ? null : () => AccountActions.scanToSignIn(context),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SdbSpacing.s4),
          child: Text(l.guestMode, style: TextStyle(color: p.textMuted, fontSize: 12)),
        ),
        const _ProTile(),
      ]);
    }
    final user = auth.user!;
    return Column(children: [
      ListTile(
        leading: CircleAvatar(
          backgroundColor: p.bgHover,
          child: Text(user.name.isEmpty ? '?' : user.name.characters.first.toUpperCase(), style: TextStyle(color: p.textPrimary)),
        ),
        title: TsuNameWithBadge(name: user.name, badge: services.pro.state.badge),
        subtitle: Text(user.email),
      ),
      const _ProTile(),
      ListTile(
        leading: const Icon(Icons.devices_outlined),
        title: Text(l.manageOnWeb),
        onTap: () => launchUrl(Uri.parse('$apiBase${l.localeName == 'en' ? '/en' : ''}/bang-dieu-khien/'), mode: LaunchMode.externalApplication),
      ),
      ListTile(
        leading: const Icon(Icons.logout),
        title: Text(l.signOut),
        onTap: () async {
          await auth.signOut();
          await services.pro.clear();
        },
      ),
      ListTile(
        leading: Icon(Icons.delete_forever_outlined, color: p.danger),
        title: Text(l.signOutWipe),
        subtitle: Text(l.signOutWipeHint),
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
          await auth.signOut();
          await services.pro.clear();
          await services.store.wipe();
          await services.settings.load();
        },
      ),
    ]);
  }
}
