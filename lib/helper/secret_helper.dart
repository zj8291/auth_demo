import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class SecretHelper {
  static const int _secretByteLength = 20;
  static const String _base32Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

  /// 生成用于TOTP的随机密钥
  String generateTOTPSecret() {
    final random = Random.secure();
    final bytes = List<int>.generate(
      _secretByteLength,
      (_) => random.nextInt(256),
    );

    return _base32Encode(bytes);
  }

  String generateTOTPCode({
    required String secret,
    DateTime? dateTime,
    int digits = 6,
    int period = 30,
  }) {
    final currentTime = dateTime ?? DateTime.now();
    final counter =
        currentTime.toUtc().millisecondsSinceEpoch ~/ 1000 ~/ period;

    return _generateHOTPCode(secret: secret, counter: counter, digits: digits);
  }

  bool verifyTOTPCode({
    required String secret,
    required String code,
    DateTime? dateTime,
    int digits = 6,
    int period = 30,
    int allowedWindow = 1,
  }) {
    final normalizedCode = code.trim();
    if (!RegExp('^\\d{$digits}\$').hasMatch(normalizedCode)) {
      return false;
    }

    final normalizedSecret = secret.trim();
    if (normalizedSecret.isEmpty) {
      return false;
    }

    final currentTime = dateTime ?? DateTime.now();
    final currentCounter =
        currentTime.toUtc().millisecondsSinceEpoch ~/ 1000 ~/ period;

    try {
      for (var offset = -allowedWindow; offset <= allowedWindow; offset++) {
        final counter = currentCounter + offset;
        if (counter < 0) {
          continue;
        }

        final expectedCode = _generateHOTPCode(
          secret: normalizedSecret,
          counter: counter,
          digits: digits,
        );
        if (expectedCode == normalizedCode) {
          return true;
        }
      }
    } on FormatException {
      return false;
    }

    return false;
  }

  static SecretHelper? _instance;

  static SecretHelper get instance => _getInstance();

  SecretHelper._();

  static SecretHelper _getInstance() {
    _instance ??= SecretHelper._();
    return _instance!;
  }

  String _base32Encode(List<int> bytes) {
    final buffer = StringBuffer();
    var bits = 0;
    var value = 0;

    for (final byte in bytes) {
      value = (value << 8) | (byte & 0xff);
      bits += 8;

      while (bits >= 5) {
        buffer.write(_base32Alphabet[(value >> (bits - 5)) & 0x1f]);
        bits -= 5;
      }
    }

    if (bits > 0) {
      buffer.write(_base32Alphabet[(value << (5 - bits)) & 0x1f]);
    }

    return buffer.toString();
  }

  List<int> _base32Decode(String secret) {
    final normalizedSecret = secret.toUpperCase().replaceAll(
      RegExp(r'[\s=]'),
      '',
    );
    final bytes = <int>[];
    var bits = 0;
    var value = 0;

    for (final codeUnit in normalizedSecret.codeUnits) {
      final char = String.fromCharCode(codeUnit);
      final index = _base32Alphabet.indexOf(char);
      if (index == -1) {
        throw FormatException('Invalid base32 character: $char');
      }

      value = (value << 5) | index;
      bits += 5;

      if (bits >= 8) {
        bytes.add((value >> (bits - 8)) & 0xff);
        bits -= 8;
      }
    }

    return bytes;
  }

  String _generateHOTPCode({
    required String secret,
    required int counter,
    required int digits,
  }) {
    final key = _base32Decode(secret);
    final counterBytes = _counterBytes(counter);
    final hash = Hmac(sha1, key).convert(counterBytes).bytes;
    final offset = hash.last & 0x0f;
    final binaryCode =
        ((hash[offset] & 0x7f) << 24) |
        ((hash[offset + 1] & 0xff) << 16) |
        ((hash[offset + 2] & 0xff) << 8) |
        (hash[offset + 3] & 0xff);

    var modulus = 1;
    for (var i = 0; i < digits; i++) {
      modulus *= 10;
    }

    return (binaryCode % modulus).toString().padLeft(digits, '0');
  }

  Uint8List _counterBytes(int counter) {
    final data = ByteData(8);
    data.setUint32(0, counter ~/ 0x100000000, Endian.big);
    data.setUint32(4, counter & 0xffffffff, Endian.big);
    return data.buffer.asUint8List();
  }
}
