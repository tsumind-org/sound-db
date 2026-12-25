// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../l10n/l10n.dart';
import '../services/system_settings.dart';
import '../services/update_gate.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// Màn quét mã QR (ghép đôi TsuLink): quyền camera xin lúc mở màn này (khi người dùng bấm), không
/// lúc mở app. Trả chuỗi đọc được (bên gọi tự kiểm), `null` khi người dùng quay lại.
class QrScanPage extends StatefulWidget {
  const QrScanPage({super.key, required this.title, required this.hint, required this.maxLength});

  final String title;
  final String hint;

  /// Bỏ qua mã dài hơn (không phải mã cần quét).
  final int maxLength;

  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final code in capture.barcodes) {
      final raw = code.rawValue;
      if (raw == null || raw.length > widget.maxLength) continue;
      _done = true;
      Navigator.of(context).pop(raw);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: ReleaseWhenLocked(
              builder: (context) => MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
                errorBuilder: (context, error) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(SdbSpacing.s6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          error.errorCode == MobileScannerErrorCode.permissionDenied ? l.cameraDenied : l.cameraError,
                          textAlign: TextAlign.center,
                        ),
                        if (error.errorCode == MobileScannerErrorCode.permissionDenied && SystemSettings.supported)
                          TextButton(onPressed: SystemSettings.openAppSettings, child: Text(l.openSettings)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: p.bgSurface,
            padding: const EdgeInsets.all(SdbSpacing.s4),
            child: Text(widget.hint),
          ),
        ],
      ),
    );
  }
}
