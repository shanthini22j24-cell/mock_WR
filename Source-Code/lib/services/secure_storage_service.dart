import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';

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
}
