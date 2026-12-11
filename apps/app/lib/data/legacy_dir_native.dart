import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// `CompanyName` trong `windows/runner/Runner.rc` trước phiếu DP-0003 (đổi thành `TsuMIND`).
///
/// path_provider Windows đặt thư mục dữ liệu theo `%APPDATA%\<CompanyName>\<ProductName>`, nên bản có tên mới sẽ không
/// thấy CSDL + kho khoá của bản cũ nếu không chép (INSTALL_LOCATIONS.md mục 6, bẫy DL1).
const legacyWindowsCompany =
    'TsuDEV'; // TMNC-EXCEPTION: tên thư mục dữ liệu của bản đã cài

/// CSDL của app (`LocalStore.open`) và kho khoá của flutter_secure_storage_windows: có một trong hai ở thư mục cũ
/// nghĩa là có dữ liệu cần chuyển (người chưa dùng TsuLink không có kho khoá).
const legacyDbFile = 'sound_db.sqlite';
const secureStoreFile = 'flutter_secure_storage.dat';

/// Dấu hoàn tất, ghi CUỐI CÙNG: có dấu này ở thư mục mới nghĩa là việc chép đã xong ⇒ không chép lại.
const migratedMarker = '.tsumind-migrated';

const _tmpSuffix = '.tsumind-tmp';

enum LegacyDirResult { none, targetInUse, copied }

/// Lần chạy đầu sau khi đổi `CompanyName`: chép dữ liệu từ thư mục cũ sang thư mục mới.
///
/// Gọi TRƯỚC mọi truy cập CSDL / kho khoá. Lỗi ném ra ngoài: người gọi KHÔNG được chạy tiếp (chạy tiếp sẽ tạo
/// CSDL trống ở thư mục mới và bỏ rơi dữ liệu cũ).
Future<void> migrateLegacyAppDir() async {
  if (!Platform.isWindows) return;
  final dir = await getApplicationSupportDirectory();
  final sep = Platform.pathSeparator;
  final name = dir.path.split(sep).last;
  final old = Directory(
    '${dir.parent.parent.path}$sep$legacyWindowsCompany$sep$name',
  );
  copyLegacyAppDir(from: old, to: dir);
}

/// Chép toàn bộ [from] sang [to] (giữ nguyên [from] làm bản dự phòng). Chạy lại an toàn nếu bị ngắt giữa chừng:
/// [from] không đổi, [migratedMarker] chỉ xuất hiện ở [to] sau khi mọi tệp khác đã chép.
LegacyDirResult copyLegacyAppDir({
  required Directory from,
  required Directory to,
}) {
  if (_same(from, to) || !_hasData(from)) {
    return LegacyDirResult.none;
  }
  if (File(_join(to.path, migratedMarker)).existsSync()) {
    return LegacyDirResult.targetInUse;
  }
  to.createSync(recursive: true);
  _copyTree(from, to);
  File(_join(to.path, migratedMarker))
      .writeAsStringSync('${DateTime.now().toUtc().toIso8601String()}\n');
  return LegacyDirResult.copied;
}

bool _hasData(Directory d) =>
    File(_join(d.path, legacyDbFile)).existsSync() ||
    File(_join(d.path, secureStoreFile)).existsSync();

void _copyTree(Directory from, Directory to) {
  for (final e in from.listSync(followLinks: false)) {
    final name = e.path.split(Platform.pathSeparator).last;
    if (name == migratedMarker || name.endsWith(_tmpSuffix)) continue;
    final dest = _join(to.path, name);
    if (e is File) {
      _copyFile(e, dest);
    } else if (e is Directory) {
      _copyTree(e, Directory(dest)..createSync(recursive: true));
    }
    // Liên kết tượng trưng: bỏ qua (app không tạo; không đi theo ra ngoài thư mục dữ liệu).
  }
}

/// Chép qua tệp tạm rồi đổi tên đè (Windows: MoveFileEx thay thế) ⇒ không để lại tệp chép dở.
void _copyFile(File src, String dest) {
  final tmp = src.copySync('$dest$_tmpSuffix');
  tmp.renameSync(dest);
}

bool _same(Directory a, Directory b) =>
    a.absolute.path.toLowerCase() == b.absolute.path.toLowerCase();

String _join(String a, String b) => '$a${Platform.pathSeparator}$b';
