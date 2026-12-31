import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

class PasswordHashService {
  static const memoryCostKiB = 19 * 1024;
  static const iterations = 2;
  static const parallelism = 1;
  static const hashLength = 32;
  static const saltLength = 16;
  static const maxPasswordBytes = 1024;
  static const encodedHashPrefix = r'$argon2id$v=19$m=19456,t=2,p=1$';

  final Argon2id _algorithm = Argon2id(
    memory: memoryCostKiB,
    iterations: iterations,
    parallelism: parallelism,
    hashLength: hashLength,
  );

  Future<String> hashPassword(String password) async {
    final passwordBytes = _passwordBytes(password);

    final random = Random.secure();
    final salt = List<int>.generate(
      saltLength,
      (_) => random.nextInt(256),
      growable: false,
    );
    final hash = await _deriveHash(passwordBytes, salt);
    return '$encodedHashPrefix${_encode(salt)}\$${_encode(hash)}';
  }

  Future<bool> verifyPassword({
    required String password,
    required String encodedHash,
  }) async {
    if (password.isEmpty) {
      return false;
    }
    final passwordBytes = _passwordBytes(password);
    final parsed = _parseEncodedHash(encodedHash);
    final actualHash = await _deriveHash(passwordBytes, parsed.salt);
    return _constantTimeEquals(parsed.hash, actualHash);
  }

  static bool isEncodedHash(String value) {
    try {
      _parseEncodedHash(value);
      return true;
    } on FormatException {
      return false;
    }
  }

  Future<List<int>> _deriveHash(List<int> password, List<int> salt) async {
    final secretKey = await _algorithm.deriveKey(
      secretKey: SecretKey(password),
      nonce: salt,
    );
    return secretKey.extractBytes();
  }

  static _ParsedPasswordHash _parseEncodedHash(String encodedHash) {
    if (encodedHash.length > 256) {
      throw const FormatException('Argon2id password hash is too long.');
    }
    final parts = encodedHash.split(r'$');
    if (parts.length != 6 ||
        parts[0].isNotEmpty ||
        parts[1] != 'argon2id' ||
        parts[2] != 'v=19' ||
        parts[3] != 'm=$memoryCostKiB,t=$iterations,p=$parallelism') {
      throw const FormatException('Unsupported Argon2id password hash format.');
    }

    try {
      final salt = base64.decode(base64.normalize(parts[4]));
      final hash = base64.decode(base64.normalize(parts[5]));
      if (salt.length != saltLength || hash.length != hashLength) {
        throw const FormatException('Argon2id salt or hash length is invalid.');
      }
      return _ParsedPasswordHash(salt: salt, hash: hash);
    } on FormatException {
      throw const FormatException('Argon2id salt or hash encoding is invalid.');
    }
  }

  static String _encode(List<int> bytes) =>
      base64.encode(bytes).replaceAll('=', '');

  static List<int> _passwordBytes(String password) {
    final bytes = utf8.encode(password);
    if (bytes.isEmpty || bytes.length > maxPasswordBytes) {
      throw ArgumentError(
        'Password must contain 1 to $maxPasswordBytes UTF-8 bytes.',
      );
    }
    return bytes;
  }

  static bool _constantTimeEquals(List<int> expected, List<int> actual) {
    if (expected.length != actual.length) {
      return false;
    }
    var difference = 0;
    for (var index = 0; index < expected.length; index++) {
      difference |= expected[index] ^ actual[index];
    }
    return difference == 0;
  }
}

class _ParsedPasswordHash {
  const _ParsedPasswordHash({required this.salt, required this.hash});

  final List<int> salt;
  final List<int> hash;
}
