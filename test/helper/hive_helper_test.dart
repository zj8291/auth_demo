import 'package:auth_demo/helper/hive_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  group('HiveHelper', () {
    setUpAll(() async {
      await HiveHelper.instance.init(boxName: 'auth_demo_test');
    });

    tearDownAll(() async {
      await Hive.deleteBoxFromDisk('auth_demo_test');
      await Hive.close();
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
