import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sound_db/data/database.dart';
import 'package:sound_db/legacy_cleanup.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('lần chạy đầu xoá mọi khoá của gói Pro và quyền lợi cũ, giữ cài đặt khác (ADR-0012)', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final store = await LocalStore.openAt('${Directory.systemTemp.createTempSync('sounddb-legacy').path}/db.sqlite');
    expect(legacyProKeys, containsAll(['tsu.licenses', 'tsu.entitlements.jws', 'tsu.installation_id', 'setting.pro_theme']));
    for (final k in [...legacyProKeys, 'setting.theme']) {
      await store.setValue(k, '1');
    }
    await removeLegacyProKeys(store);
    await removeLegacyProKeys(store);
    for (final k in legacyProKeys) {
      expect(await store.getValue(k), isNull, reason: k);
    }
    expect(await store.getValue('setting.theme'), '1');
    expect(legacySecureKeys, contains('sounddb.refresh_token'));
  });

  test('số bản ghi đã nhớ ở khoá cũ chuyển sang khoá mới một lần', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final store = await LocalStore.openAt('${Directory.systemTemp.createTempSync('sounddb-pagesize').path}/db.sqlite');
    const cu = 'tsudev.pagesize.sessions'; // TMNC-EXCEPTION: khoá của bản đã phát hành
    expect(await readPageSize(store, 'sessions'), isNull);
    await store.setValue(cu, '50');
    expect(await readPageSize(store, 'sessions'), '50');
    expect(await store.getValue('tsumind.pagesize.sessions'), '50');
    expect(await store.getValue(cu), isNull);
    await store.setValue(cu, '100');
    expect(await readPageSize(store, 'sessions'), '50', reason: 'có cả hai thì khoá mới thắng');
    expect(await store.getValue(cu), isNull);
  });
}
