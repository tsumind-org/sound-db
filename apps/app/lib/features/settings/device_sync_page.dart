import 'dart:async';

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import '../../app_scope.dart';
import '../../l10n/l10n.dart';
import '../../link/history_link_controller.dart';
import '../../services/update_gate.dart';
import '../../theme/tokens.g.dart';
import '../../widgets/qr_scan_page.dart';

/// Cài đặt › Đồng bộ thiết bị (PLAN Phase S6, ADR-0011): màn chung `TsuLinkSyncScreen` của tsumind_ui trên kho TsuLink
/// của máy này. Kho mở lần đầu khi người dùng vào màn; cổng mạng chỉ mở khi màn đang hiện (LOCAL_SYNC L4).
class DeviceSyncPage extends StatefulWidget {
  const DeviceSyncPage({super.key});

  @override
  State<DeviceSyncPage> createState() => _DeviceSyncPageState();
}

class _DeviceSyncPageState extends State<DeviceSyncPage> {
  Future<HistoryLinkController>? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= AppScope.of(context).link.controller();
    // App bị khoá chờ cập nhật ⇒ đóng cổng mạng nội bộ, không đợi người dùng rời màn.
    if (UpdateLockScope.lockedOf(context)) unawaited(_controller!.then((c) => c.close()).catchError((Object _) {}));
  }

  /// Camera quét QR chỉ trên Android (bản Windows dùng "Hiện mã QR" hoặc "So mã số").
  static bool get _canScan => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<String?> _scan(BuildContext context) {
    final l = context.l10n;
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => QrScanPage(title: l.deviceSyncScanTitle, hint: l.deviceSyncScanHint, maxLength: 2048),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FutureBuilder<HistoryLinkController>(
      future: _controller,
      builder: (context, snap) {
        final c = snap.data;
        if (c != null) return TsuLinkSyncScreen(controller: c, scanQr: _canScan ? _scan : null);
        return Scaffold(
          appBar: AppBar(title: Text(l.deviceSync)),
          body: Center(
            child: snap.hasError
                ? Padding(
                    padding: const EdgeInsets.all(SdbSpacing.s6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l.deviceSyncOpenFailed, textAlign: TextAlign.center),
                        const SizedBox(height: SdbSpacing.s4),
                        FilledButton(
                          onPressed: () => setState(() => _controller = AppScope.of(context).link.controller()),
                          child: Text(l.retry),
                        ),
                      ],
                    ),
                  )
                : const CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
