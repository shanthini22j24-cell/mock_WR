import 'package:flutter_test/flutter_test.dart';
import 'package:transport_schedule_notebook/services/password_hash_service.dart';
import 'package:transport_schedule_notebook/services/secure_storage_service.dart';

void main() {
  final passwordHashService = PasswordHashService();

  test('uses salted Argon2id hashes and verifies the password', () async {
    const password = 'correct horse battery staple';
    final firstHash = await passwordHashService.hashPassword(password);
    final secondHash = await passwordHashService.hashPassword(password);

    expect(firstHash, startsWith(PasswordHashService.encodedHashPrefix));
    expect(firstHash, isNot(contains(password)));
    expect(firstHash, isNot(secondHash));
    expect(
      await passwordHashService.verifyPassword(
        password: password,
        encodedHash: firstHash,
      ),
      isTrue,
    );
    expect(
      await passwordHashService.verifyPassword(
        password: 'incorrect password',
        encodedHash: firstHash,
      ),
      isFalse,
    );
  });

  test('rejects malformed hashes and empty passwords', () async {
    await expectLater(
      passwordHashService.hashPassword(''),
      throwsArgumentError,
    );
    await expectLater(
      passwordHashService.verifyPassword(
        password: 'candidate',
        encodedHash: 'not-a-password-hash',
      ),
      throwsFormatException,
    );
  });

  test('secure storage refuses unhashed credentials', () {
    final storage = SecureStorageService();

    expect(
      () => storage.writeUserPasswordHash(
        userId: 'user-123',
        passwordHash: 'plain-text-password',
      ),
      throwsArgumentError,
    );
  });
}
