import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:transport_schedule_notebook/constants/app_constants.dart';
import 'package:transport_schedule_notebook/models/app_user.dart';
import 'package:transport_schedule_notebook/providers/auth_provider.dart';
import 'package:transport_schedule_notebook/services/auth_service.dart';
import 'package:transport_schedule_notebook/services/local_auth_service.dart';
import 'package:transport_schedule_notebook/services/password_hash_service.dart';
import 'package:transport_schedule_notebook/services/secure_storage_service.dart';
import 'package:transport_schedule_notebook/services/storage_service.dart';

const _password = 'correct horse battery staple';
const _encodedHash =
    r'$argon2id$v=19$m=19456,t=2,p=1$MDEyMzQ1Njc4OWFiY2RlZg$MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY';

void main() {
  late StorageService storage;
  late _MemorySecureStorage secureStorage;
  late LocalAuthService authService;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    storage = StorageService(preferences: SharedPreferencesAsync());
    secureStorage = _MemorySecureStorage();
    authService = _createAuthService(storage, secureStorage);
  });

  test(
    'registration stores metadata and hash separately without raw password',
    () async {
      final user = await authService.register(
        fullName: '  Riley Morgan ',
        email: ' RILEY@example.com ',
        password: _password,
        mobileNumber: ' +15551234567 ',
      );

      expect(user.fullName, 'Riley Morgan');
      expect(user.email, 'riley@example.com');
      expect(user.mobileNumber, '+15551234567');
      expect(secureStorage.passwordHashes[user.id], _encodedHash);
      expect(secureStorage.sessionUserId, user.id);

      final metadataJson = await storage.readData(AppConstants.usersStorageKey);
      expect(metadataJson, isNotNull);
      expect(metadataJson, isNot(contains(_password)));
      expect(metadataJson, isNot(contains('passwordHash')));
      final metadata = jsonDecode(metadataJson!) as List<dynamic>;
      expect(metadata.single, isNot(contains('password')));
    },
  );

  test('registration rejects duplicate emails regardless of case', () async {
    await authService.register(
      fullName: 'Riley Morgan',
      email: 'riley@example.com',
      password: _password,
    );

    await expectLater(
      authService.register(
        fullName: 'Another Person',
        email: 'RILEY@EXAMPLE.COM',
        password: _password,
      ),
      throwsA(isA<AuthException>()),
    );
  });

  test(
    'registration rejects empty passwords without storing account data',
    () async {
      await expectLater(
        authService.register(
          fullName: 'Riley Morgan',
          email: 'riley@example.com',
          password: '',
        ),
        throwsA(isA<AuthException>()),
      );

      expect(await storage.readData(AppConstants.usersStorageKey), isNull);
      expect(secureStorage.passwordHashes, isEmpty);
    },
  );

  test('login verifies credentials and persists the session', () async {
    final registered = await authService.register(
      fullName: 'Riley Morgan',
      email: 'riley@example.com',
      password: _password,
    );
    await authService.signOut();

    await expectLater(
      authService.signIn(email: 'riley@example.com', password: 'wrong'),
      throwsA(isA<AuthException>()),
    );
    expect(secureStorage.sessionUserId, isNull);

    final signedIn = await authService.signIn(
      email: ' RILEY@example.com ',
      password: _password,
    );
    expect(signedIn.id, registered.id);
    expect(secureStorage.sessionUserId, registered.id);
  });

  test('login without remember-me keeps the session only in memory', () async {
    await authService.register(
      fullName: 'Riley Morgan',
      email: 'riley@example.com',
      password: _password,
    );
    await authService.signOut();

    await authService.signIn(
      email: 'riley@example.com',
      password: _password,
      rememberMe: false,
    );

    expect(secureStorage.sessionUserId, isNull);
    expect(
      await _createAuthService(storage, secureStorage).restoreSession(),
      isNull,
    );
  });

  test('profile updates persist without changing the user role', () async {
    final user = await authService.register(
      fullName: 'Riley Morgan',
      email: 'riley@example.com',
      password: _password,
    );

    final updated = await authService.updateProfile(
      userId: user.id,
      fullName: 'Riley Taylor',
      mobileNumber: '+15551234567',
    );

    expect(updated.fullName, 'Riley Taylor');
    expect(updated.mobileNumber, '+15551234567');
    expect(updated.role, UserRole.user);
    expect((await authService.restoreSession())?.fullName, 'Riley Taylor');
  });

  test(
    'restores sessions after service recreation and clears them on logout',
    () async {
      final registered = await authService.register(
        fullName: 'Riley Morgan',
        email: 'riley@example.com',
        password: _password,
      );
      final restartedService = _createAuthService(storage, secureStorage);

      final restored = await restartedService.restoreSession();
      expect(restored?.id, registered.id);
      expect(restored?.passwordHash, _encodedHash);

      secureStorage.authToken = 'legacy-auth-token';
      await restartedService.signOut();
      expect(await authService.restoreSession(), isNull);
      expect(secureStorage.sessionUserId, isNull);
      expect(secureStorage.authToken, isNull);
    },
  );

  test('provider reports restored authentication status', () async {
    final registered = await authService.register(
      fullName: 'Riley Morgan',
      email: 'riley@example.com',
      password: _password,
    );
    final provider = AuthProvider(_createAuthService(storage, secureStorage));

    expect(await provider.checkAuthenticationStatus(), isTrue);
    expect(provider.user?.id, registered.id);

    await provider.signOut();
    expect(await provider.checkAuthenticationStatus(), isFalse);
  });

  test('clears a session whose account metadata no longer exists', () async {
    await secureStorage.writeSessionUserId('deleted-user');

    expect(await authService.restoreSession(), isNull);
    expect(secureStorage.sessionUserId, isNull);
  });
}

LocalAuthService _createAuthService(
  StorageService storage,
  _MemorySecureStorage secureStorage,
) => LocalAuthService(
  storage,
  secureStorage,
  passwordHashService: _TestPasswordHashService(),
);

class _TestPasswordHashService extends PasswordHashService {
  @override
  Future<String> hashPassword(String password) async {
    if (password.isEmpty) {
      throw ArgumentError('Password must not be empty.');
    }
    return _encodedHash;
  }

  @override
  Future<bool> verifyPassword({
    required String password,
    required String encodedHash,
  }) async => password == _password && encodedHash == _encodedHash;
}

class _MemorySecureStorage extends SecureStorageService {
  final Map<String, String> passwordHashes = {};
  String? sessionUserId;
  String? authToken;

  @override
  Future<String?> readAuthToken() async => authToken;

  @override
  Future<void> writeAuthToken(String token) async {
    authToken = token;
  }

  @override
  Future<void> deleteAuthToken() async {
    authToken = null;
  }

  @override
  Future<String?> readSessionUserId() async => sessionUserId;

  @override
  Future<void> writeSessionUserId(String userId) async {
    sessionUserId = userId;
  }

  @override
  Future<void> deleteSessionUserId() async {
    sessionUserId = null;
  }

  @override
  Future<String?> readUserPasswordHash(String userId) async =>
      passwordHashes[userId];

  @override
  Future<void> writeUserPasswordHash({
    required String userId,
    required String passwordHash,
  }) async {
    if (!PasswordHashService.isEncodedHash(passwordHash)) {
      throw ArgumentError('Invalid password hash.');
    }
    passwordHashes[userId] = passwordHash;
  }

  @override
  Future<void> deleteUserPasswordHash(String userId) async {
    passwordHashes.remove(userId);
  }
}
