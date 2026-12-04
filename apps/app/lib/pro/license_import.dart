import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import '../app_scope.dart';
import '../l10n/l10n.dart';
import '../services/system_settings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import '../widgets/common.dart';

/// Tệp `.tsulic` thật < 350 byte; giới hạn rộng để không đọc nhầm tệp lớn vào bộ nhớ.
const maxLicenseFileBytes = 4096;

const _tsulicGroup = XTypeGroup(label: 'TsuMIND license', extensions: ['tsulic', 'txt']);

/// Câu báo lỗi cho người dùng theo lý do từ chối (không lộ chi tiết kỹ thuật).
String licenseErrorText(AppLocalizations l, TsuLicenseError e) => switch (e) {
  TsuLicenseError.malformed ||
  TsuLicenseError.invalidPayload ||
  TsuLicenseError.unsupportedVersion => l.licenseErrFormat,
  TsuLicenseError.unknownKey || TsuLicenseError.badSignature => l.licenseErrSignature,
  TsuLicenseError.wrongProduct => l.licenseErrProduct,
  TsuLicenseError.revoked => l.licenseErrRevoked,
};

/// Ba lối nhập `.tsulic` (PRODUCT_POLICY 7.4): chọn tệp, dán chuỗi, quét QR. Kiểm chữ ký ngoại tuyến; sai ⇒ báo, không lưu.
abstract final class LicenseImport {
  /// Quét QR cần camera sau (điện thoại).
  static bool get scanSupported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> fromFile(BuildContext context) async {
    final mobile =
        !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
    final file = await openFile(acceptedTypeGroups: mobile ? const [] : const [_tsulicGroup]);
    if (file == null || !context.mounted) return;
    String text;
    try {
      if (await file.length() > maxLicenseFileBytes) throw const FormatException('too_large');
      text = utf8.decode(await file.readAsBytes());
    } catch (_) {
      if (context.mounted) showMessage(context, context.l10n.licenseErrFile);
      return;
    }
    if (context.mounted) await add(context, text);
  }

  static Future<void> fromPaste(BuildContext context) async {
    // Không tự đọc clipboard: người dùng dán vào ô (chỉ đọc khi họ chủ động).
    final text = await showDialog<String>(context: context, builder: (_) => const _PasteDialog());
    if (text == null || text.trim().isEmpty || !context.mounted) return;
    await add(context, text);
  }

  static Future<void> fromQr(BuildContext context) async {
    final text = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const LicenseScanPage()));
    if (text == null || !context.mounted) return;
    await add(context, text);
  }

  /// Nhập vào kho; báo kết quả bằng SnackBar.
  static Future<void> add(BuildContext context, String text) async {
    final pro = AppScope.of(context).pro;
    final l = context.l10n;
    try {
      await pro.addLicense(text);
      if (context.mounted) showMessage(context, l.licenseAdded);
    } on TsuLicenseException catch (e) {
      if (context.mounted) showMessage(context, licenseErrorText(l, e.error));
    }
  }
}

class _PasteDialog extends StatefulWidget {
  const _PasteDialog();

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.licensePasteTitle),
      content: TextField(
        key: const Key('license-paste-field'),
        controller: _controller,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        maxLength: maxLicenseFileBytes,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(hintText: l.licensePasteHint, counterText: ''),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const Key('license-paste-ok'),
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l.licenseImportAction),
        ),
      ],
    );
  }
}

/// Màn quét QR giấy phép: quyền camera xin lúc mở màn này (khi người dùng bấm), không lúc mở app. Trả chuỗi đọc được;
/// kiểm chữ ký ở [LicenseImport.add].
class LicenseScanPage extends StatefulWidget {
  const LicenseScanPage({super.key});

  @override
  State<LicenseScanPage> createState() => _LicenseScanPageState();
}

class _LicenseScanPageState extends State<LicenseScanPage> {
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
      if (raw == null || raw.length > maxLicenseFileBytes) continue;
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
      appBar: AppBar(title: Text(l.licenseScan)),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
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
          Container(
            width: double.infinity,
            color: p.bgSurface,
            padding: const EdgeInsets.all(SdbSpacing.s4),
            child: Text(l.licenseScanHint),
          ),
        ],
      ),
    );
  }
}
