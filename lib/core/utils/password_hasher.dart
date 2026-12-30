import 'dart:convert';

import 'package:crypto/crypto.dart';

abstract final class PasswordHasher {
  static String hash(String plainText) {
    final trimmed = plainText.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    return sha256.convert(utf8.encode(trimmed)).toString();
  }

  static bool verify(String plainText, String expectedHash) {
    if (expectedHash.isEmpty) {
      return true;
    }
    return hash(plainText) == expectedHash;
  }
}
