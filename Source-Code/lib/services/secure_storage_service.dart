import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';
import 'password_hash_service.dart';

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> readAuthToken() =>
      _storage.read(key: AppConstants.authTokenStorageKey);

  Future<void> writeAuthToken(String token) {
    if (token.isEmpty) {
      throw ArgumentError.value(token, 'token', 'Must not be empty.');
    }
    return _storage.write(key: AppConstants.authTokenStorageKey, value: token);
  }

  Future<void> deleteAuthToken() =>
      _storage.delete(key: AppConstants.authTokenStorageKey);

  Future<String?> readSessionUserId() =>
      _storage.read(key: AppConstants.authSessionUserIdStorageKey);

  Future<void> writeSessionUserId(String userId) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'Must not be empty.');
    }
    return _storage.write(
      key: AppConstants.authSessionUserIdStorageKey,
      value: userId,
    );
  }

  Future<void> deleteSessionUserId() =>
      _storage.delete(key: AppConstants.authSessionUserIdStorageKey);

  Future<String?> readUserPasswordHash(String userId) =>
      _storage.read(key: _passwordHashKey(userId));

  Future<void> writeUserPasswordHash({
    required String userId,
    required String passwordHash,
  }) {
    if (!PasswordHashService.isEncodedHash(passwordHash)) {
      throw ArgumentError('Only a valid Argon2id password hash can be stored.');
    }
    return _storage.write(key: _passwordHashKey(userId), value: passwordHash);
  }

  Future<void> deleteUserPasswordHash(String userId) =>
      _storage.delete(key: _passwordHashKey(userId));

  String _passwordHashKey(String userId) {
    if (userId.trim().isEmpty) {
      throw ArgumentError('User ID must not be empty.');
    }
    return 'auth.password_hash.$userId';
  }
}
