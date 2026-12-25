import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salted SHA-256 password hashing helper (zero native dependencies).
class PasswordHelper {
  PasswordHelper._();

  static final Random _random = Random.secure();

  static bool isHashed(String stored) {
    final parts = stored.split(':');
    return parts.length == 2 && parts[0].length == 32 && parts[1].length == 64;
  }

  static String hash(String plain) {
    final saltBytes = List<int>.generate(16, (_) => _random.nextInt(256));
    final saltHex = saltBytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final digest = _computeDigest(saltHex, plain);
    return '$saltHex:$digest';
  }

  static bool verify(String plain, String stored) {
    if (!isHashed(stored)) {
      return plain == stored;
    }
    final parts = stored.split(':');
    final expected = parts[1];
    final actual = _computeDigest(parts[0], plain);
    return _constantTimeEquals(actual, expected);
  }

  static String _computeDigest(String saltHex, String plain) {
    return sha256.convert(utf8.encode('$saltHex:$plain')).toString();
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
