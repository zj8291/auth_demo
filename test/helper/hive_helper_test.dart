import 'dart:io';

import 'package:auth_demo/helper/hive_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HiveHelper', () {
    late Directory tempDir;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('auth_demo_hive_test_');
      await HiveHelper.instance.init(
        path: tempDir.path,
        boxName: 'auth_demo_test',
      );
    });

    tearDownAll(() async {
      await Hive.close();
      await tempDir.delete(recursive: true);
    });

    test('saves, gets, and deletes values by enum key', () async {
      await HiveHelper.instance.save(HiveStorageKey.totpSecret, 'secret');

      expect(
        HiveHelper.instance.get<String>(HiveStorageKey.totpSecret),
        'secret',
      );

      await HiveHelper.instance.delete(HiveStorageKey.totpSecret);

      expect(
        HiveHelper.instance.get<String>(HiveStorageKey.totpSecret),
        isNull,
      );
    });
  });
}
