import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sound_db/data/legacy_dir_native.dart';

void main() {
  late Directory root;
  late Directory oldDir;
  late Directory newDir;

  setUp(() {
    root = Directory.systemTemp.createTempSync('legacy_dir_');
    oldDir = Directory('${root.path}/$legacyWindowsCompany/Sound Db')
      ..createSync(recursive: true);
    newDir = Directory('${root.path}/TsuMIND/Sound Db');
  });
  tearDown(() => root.deleteSync(recursive: true));

  void seedOld({bool secure = true}) {
    File('${oldDir.path}/$legacyDbFile').writeAsBytesSync(List.filled(4096, 7));
    File('${oldDir.path}/$legacyDbFile-wal').writeAsBytesSync([9, 9]);
    if (secure) {
      File('${oldDir.path}/$secureStoreFile').writeAsBytesSync([1, 2, 3]);
    }
    Directory('${oldDir.path}/sub').createSync();
    File('${oldDir.path}/sub/a.bin').writeAsBytesSync([5]);
  }

  test(
    'chép mọi tệp (CSDL, -wal, kho khoá, thư mục con), giữ nguyên thư mục cũ',
    () {
      seedOld();
      expect(
        copyLegacyAppDir(from: oldDir, to: newDir),
        LegacyDirResult.copied,
      );
      for (final f in [
        legacyDbFile,
        '$legacyDbFile-wal',
        secureStoreFile,
        'sub/a.bin',
      ]) {
        expect(
          File('${newDir.path}/$f').readAsBytesSync(),
          File('${oldDir.path}/$f').readAsBytesSync(),
          reason: f,
        );
      }
      expect(File('${oldDir.path}/$legacyDbFile').existsSync(), isTrue);
      expect(File('${newDir.path}/$migratedMarker').existsSync(), isTrue);
      expect(
        newDir
            .listSync(recursive: true)
            .where((e) => e.path.endsWith('.tsumind-tmp')),
        isEmpty,
      );
    },
  );

  test('người chưa dùng TsuLink (không có kho khoá) vẫn được chép CSDL', () {
    seedOld(secure: false);
    expect(copyLegacyAppDir(from: oldDir, to: newDir), LegacyDirResult.copied);
    expect(File('${newDir.path}/$legacyDbFile').lengthSync(), 4096);
    expect(File('${newDir.path}/$secureStoreFile').existsSync(), isFalse);
  });

  test('đã có dấu hoàn tất ở thư mục mới ⇒ không chép đè', () {
    seedOld();
    newDir.createSync(recursive: true);
    File('${newDir.path}/$migratedMarker').writeAsStringSync('x');
    File('${newDir.path}/$legacyDbFile').writeAsBytesSync([42]);
    expect(
      copyLegacyAppDir(from: oldDir, to: newDir),
      LegacyDirResult.targetInUse,
    );
    expect(File('${newDir.path}/$legacyDbFile').readAsBytesSync(), [42]);
  });

  test('chạy lần hai sau khi đã chép ⇒ không làm gì', () {
    seedOld();
    copyLegacyAppDir(from: oldDir, to: newDir);
    File('${newDir.path}/$legacyDbFile')
        .writeAsBytesSync([1]); // dữ liệu mới sau khi chuyển
    expect(
      copyLegacyAppDir(from: oldDir, to: newDir),
      LegacyDirResult.targetInUse,
    );
    expect(File('${newDir.path}/$legacyDbFile').readAsBytesSync(), [1]);
  });

  test('bị ngắt giữa chừng (chưa có dấu hoàn tất) ⇒ chép lại đè tệp dở', () {
    seedOld();
    newDir.createSync(recursive: true);
    File('${newDir.path}/$legacyDbFile').writeAsBytesSync([0]);
    File('${newDir.path}/$legacyDbFile.tsumind-tmp').writeAsBytesSync([0]);
    expect(copyLegacyAppDir(from: oldDir, to: newDir), LegacyDirResult.copied);
    expect(File('${newDir.path}/$legacyDbFile').lengthSync(), 4096);
  });

  test('không có thư mục cũ, hoặc thư mục cũ không có CSDL/kho khoá ⇒ không làm gì', () {
    oldDir.deleteSync(recursive: true);
    expect(copyLegacyAppDir(from: oldDir, to: newDir), LegacyDirResult.none);
    oldDir.createSync(recursive: true);
    File('${oldDir.path}/other.json').writeAsStringSync('{}');
    expect(copyLegacyAppDir(from: oldDir, to: newDir), LegacyDirResult.none);
    expect(newDir.existsSync(), isFalse);
  });

  test('cùng một thư mục ⇒ không làm gì', () {
    seedOld();
    expect(
      copyLegacyAppDir(from: oldDir, to: Directory(oldDir.path.toUpperCase())),
      LegacyDirResult.none,
    );
  });
}
