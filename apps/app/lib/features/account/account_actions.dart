import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_scope.dart';
import '../../l10n/l10n.dart';
import '../../sync/auth_service.dart';
import '../../widgets/common.dart';
import 'xd_scan.dart';

/// Lối vào tài khoản, chỉ chạy khi người dùng BẤM (tsumind-standards AUTH_AND_ACCOUNT 2.1 + 14.4, phiếu LG4): không
/// màn chọn lối vào trong app - Google/GitHub/email chọn trên trang của cổng.
///
/// "Đăng nhập trên trình duyệt": trình duyệt HỆ THỐNG + OIDC/PKCE (ADR-0003, máy chủ Sound Db giữ PKCE verifier và đổi
/// mã). "Quét để đăng nhập" (Đ1, CROSS_DEVICE_LOGIN, chỉ điện thoại): quét QR trên máy tính đã đăng nhập ⇒ mở
/// `https://<cổng>/x/<id>` trong trình duyệt hệ thống (trang đó lo Cho phép + email che + mã khớp) ⇒ đăng nhập OIDC như
/// thường - phiên cổng vừa tạo trong CÙNG trình duyệt nên cổng trả mã ngay.
abstract final class AccountActions {
  /// Đ1 chỉ có trên thiết bị có camera sau (điện thoại); máy tính dùng Đ2 ở trang đăng nhập của cổng.
  static bool get scanSupported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Trả `true` khi đã đăng nhập.
  static Future<bool> signIn(BuildContext context) async {
    final services = AppScope.of(context);
    if (services.auth.busy) return false;
    final l = context.l10n;
    try {
      await services.auth.signIn(deviceName: services.deviceModel);
      await services.pro.refresh();
      await services.sync.syncNow();
    } on AuthException catch (e) {
      if (context.mounted) showMessage(context, e.message);
    } catch (e) {
      if (context.mounted) showMessage(context, l.signInFailed('$e'));
    }
    return services.auth.signedIn;
  }

  static Future<void> scanToSignIn(BuildContext context) async {
    final uri = await Navigator.of(context).push<Uri>(MaterialPageRoute(builder: (_) => const XdScanPage()));
    if (uri == null || !context.mounted) return;
    final l = context.l10n;
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) showMessage(context, l.signInFailed(uri.host));
      return;
    }
    if (!context.mounted) return;
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.xdContinueTitle),
        content: Text(l.xdContinueBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.xdContinue)),
        ],
      ),
    );
    if (go == true && context.mounted) await signIn(context);
  }
}
