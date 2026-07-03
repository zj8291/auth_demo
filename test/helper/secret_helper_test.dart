import 'package:flutter_test/flutter_test.dart';
import 'package:auth_demo/helper/secret_helper.dart';

void main() {
  group('SecretHelper', () {
    test('generates a base32 encoded TOTP secret', () {
      final secret = SecretHelper.instance.generateTOTPSecret();

      expect(secret, hasLength(32));
      expect(secret, matches(RegExp(r'^[A-Z2-7]+$')));
    });

    test('generates different secrets', () {
      final secrets = List.generate(
        5,
        (_) => SecretHelper.instance.generateTOTPSecret(),
      ).toSet();

      expect(secrets.length, greaterThan(1));
    });

    test('generates and verifies an RFC 6238 TOTP code', () {
      const secret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
      final dateTime = DateTime.fromMillisecondsSinceEpoch(59000, isUtc: true);

      expect(
        SecretHelper.instance.generateTOTPCode(
          secret: secret,
          dateTime: dateTime,
          digits: 8,
        ),
        '94287082',
      );
      expect(
        SecretHelper.instance.verifyTOTPCode(
          secret: secret,
          code: '287082',
          dateTime: dateTime,
        ),
        isTrue,
      );
      expect(
        SecretHelper.instance.verifyTOTPCode(
          secret: secret,
          code: '000000',
          dateTime: dateTime,
        ),
        isFalse,
      );
    });
  });
}
