import 'package:auth_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

void main() {
  testWidgets('generates and displays a TOTP secret', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('HomePage'), findsOneWidget);
    expect(find.text('生成TOTP随机密钥'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('生成TOTP随机密钥'));
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            RegExp(r'^[A-Z2-7]{32}$').hasMatch(widget.data ?? ''),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
