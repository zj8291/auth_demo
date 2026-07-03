import 'dart:io';

import 'package:auth_demo/helper/hive_helper.dart';
import 'package:auth_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('auth_demo_widget_test_');
    await HiveHelper.instance.init(
      path: tempDir.path,
      boxName: 'auth_demo_widget_test',
    );
  });

  tearDownAll(() {
    Get.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('generates and displays a TOTP secret', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('HomePage'), findsOneWidget);
    expect(find.text('生成TOTP随机密钥'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('生成TOTP随机密钥'));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(find.textContaining(RegExp(r'[A-Z2-7]{32}')), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
