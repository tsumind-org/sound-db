import 'dart:io';

import 'package:file_selector/file_selector.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_scope.dart';
import '../../data/backup.dart';
import '../../l10n/l10n.dart';
import '../../widgets/common.dart';

/// Cài đặt › Sao lưu và chuyển máy: xuất/nhập `.tsubak` (LOCAL_SYNC.md mục 9, ADR-0009). Miễn phí, không cần đăng
/// nhập, không mạng. Mã hoá mặc định BẬT vì dữ liệu đo là D2.
class BackupSection extends StatelessWidget {
  const BackupSection({super.key});

  static bool get _mobile => Platform.isAndroid || Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        ListTile(
          key: const Key('backup-export'),
          leading: const Icon(Icons.upload_file_outlined),
          title: Text(l.backupExport),
          subtitle: Text(l.backupExportHint),
          onTap: () => export(context),
        ),
        ListTile(
          key: const Key('backup-import'),
          leading: const Icon(Icons.download_outlined),
          title: Text(l.backupImport),
          subtitle: Text(l.backupImportHint),
          onTap: () => _import(context),
        ),
      ],
    );
  }

  static String backupFileName(DateTime now) => 'sound-db-${now.toIso8601String().substring(0, 10)}.tsubak';

  /// Xuất `.tsubak`: mục Sao lưu và hộp thoại bắt buộc cập nhật dùng chung.
  static Future<void> export(BuildContext context) async {
    final backup = AppScope.of(context).backup;
    final password = await showDialog<_ExportChoice>(
      context: context,
      builder: (_) => _ExportDialog(minLength: backup.archive.minPasswordLength),
    );
    if (password == null || !context.mounted) return;
    final name = backupFileName(DateTime.now());
    String outPath;
    if (_mobile) {
      // Tệp tạm trong thư mục riêng của app rồi chia sẻ; dọn bản cũ để không đọng bản sao lưu.
      final dir = Directory(p.join((await getTemporaryDirectory()).path, 'tsubak'));
      if (await dir.exists()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
      outPath = p.join(dir.path, name);
    } else {
      final location = await getSaveLocation(suggestedName: name, acceptedTypeGroups: const [_tsubakGroup]);
      if (location == null) return;
      outPath = location.path.endsWith('.tsubak') ? location.path : '${location.path}.tsubak';
    }
    if (!context.mounted) return;
    final count = await _withProgress(context, () => backup.export(outPath, password: password.password));
    if (count == null || !context.mounted) return;
    if (_mobile) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(outPath, name: name, mimeType: 'application/octet-stream')],
          fileNameOverrides: [name],
        ),
      );
      if (!context.mounted) return;
    }
    showMessage(context, context.l10n.backupExported(count));
  }

  Future<void> _import(BuildContext context) async {
    final backup = AppScope.of(context).backup;
    // Android/iOS: bộ chọn tệp hệ thống không biết đuôi `.tsubak` (không có kiểu MIME) - không lọc, lõi tự kiểm khuôn.
    final file = await openFile(acceptedTypeGroups: _mobile ? const [] : const [_tsubakGroup]);
    if (file == null || !context.mounted) return;
    final encrypted = await _withProgress(context, () => backup.isEncrypted(file.path));
    if (encrypted == null || !context.mounted) return;
    String? password;
    String? error;
    while (true) {
      if (!context.mounted) return;
      if (encrypted) {
        password = await showDialog<String>(
          context: context,
          builder: (_) => _PasswordDialog(error: error),
        );
        if (password == null || !context.mounted) return;
      }
      try {
        final r = await _withProgress(
          context,
          () => backup.import(file.path, password: password),
          rethrowWrongPassword: true,
        );
        if (r != null && context.mounted) {
          showMessage(context, context.l10n.backupImported(r.sessions, r.calibrations, r.skipped));
        }
        return;
      } on BackupException catch (e) {
        if (!context.mounted) return;
        error = failureText(context.l10n, e.failure);
      }
    }
  }

  /// Chạy [work] dưới hộp chờ không đóng được. Lỗi ⇒ báo và trả `null`; riêng sai mật khẩu ném lại khi
  /// [rethrowWrongPassword] để hỏi lại.
  static Future<T?> _withProgress<T>(
    BuildContext context,
    Future<T> Function() work, {
    bool rethrowWrongPassword = false,
  }) async {
    final nav = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Expanded(child: Text(context.l10n.backupWorking)),
            ],
          ),
        ),
      ),
    );
    var open = true;
    void close() {
      if (open) nav.pop();
      open = false;
    }

    try {
      return await work();
    } on BackupException catch (e) {
      close();
      if (rethrowWrongPassword && e.failure == BackupFailure.wrongPassword) rethrow;
      if (context.mounted) showMessage(context, failureText(context.l10n, e.failure));
      return null;
    } finally {
      close();
    }
  }

  static String failureText(AppLocalizations l, BackupFailure f) => switch (f) {
    BackupFailure.wrongPassword => l.backupErrWrongPassword,
    BackupFailure.passwordTooShort => l.backupErrPasswordTooShort,
    BackupFailure.notBackup => l.backupErrNotBackup,
    BackupFailure.otherApp => l.backupErrOtherApp,
    BackupFailure.newerVersion => l.backupErrNewer,
    BackupFailure.io => l.backupErrIo,
  };
}

const _tsubakGroup = XTypeGroup(label: 'TsuMIND backup', extensions: ['tsubak']);

typedef _ExportChoice = ({String? password});

class _ExportDialog extends StatefulWidget {
  const _ExportDialog({required this.minLength});

  final int minLength;

  @override
  State<_ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<_ExportDialog> {
  final _form = GlobalKey<FormState>();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  bool _encrypt = true;
  bool _show = false;

  @override
  void dispose() {
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  void _submit() {
    if (_encrypt && !_form.currentState!.validate()) return;
    Navigator.pop<_ExportChoice>(context, (password: _encrypt ? _pw.text : null));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.backupExport),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                key: const Key('backup-encrypt'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.backupEncrypt),
                value: _encrypt,
                onChanged: (v) => setState(() => _encrypt = v),
              ),
              if (_encrypt) ...[
                TextFormField(
                  key: const Key('backup-password'),
                  controller: _pw,
                  obscureText: !_show,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: InputDecoration(
                    labelText: l.backupPassword,
                    helperText: l.backupPasswordHint(widget.minLength),
                    helperMaxLines: 3,
                    suffixIcon: IconButton(
                      tooltip: l.backupPassword,
                      icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _show = !_show),
                    ),
                  ),
                  // Lõi đếm sau NFKC; đếm theo điểm mã ở đây chỉ để báo sớm, lõi vẫn là bên quyết định.
                  validator: (v) =>
                      (v ?? '').runes.length < widget.minLength ? l.backupPasswordTooShort(widget.minLength) : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('backup-password-confirm'),
                  controller: _pw2,
                  obscureText: !_show,
                  decoration: InputDecoration(labelText: l.backupPasswordConfirm),
                  validator: (v) => v != _pw.text ? l.backupPasswordMismatch : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ] else
                Text(l.backupEncryptOffWarning, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(key: const Key('backup-export-go'), onPressed: _submit, child: Text(l.backupExportAction)),
      ],
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({this.error});

  final String? error;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _pw = TextEditingController();

  @override
  void dispose() {
    _pw.dispose();
    super.dispose();
  }

  void _submit() {
    if (_pw.text.isNotEmpty) Navigator.pop(context, _pw.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.backupPasswordTitle),
      content: TextField(
        key: const Key('backup-import-password'),
        controller: _pw,
        autofocus: true,
        obscureText: true,
        autofillHints: const [AutofillHints.password],
        decoration: InputDecoration(labelText: l.backupPassword, errorText: widget.error, errorMaxLines: 3),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(key: const Key('backup-import-go'), onPressed: _submit, child: Text(l.backupImportAction)),
      ],
    );
  }
}
