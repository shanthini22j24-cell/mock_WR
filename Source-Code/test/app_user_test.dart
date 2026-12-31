import 'package:flutter_test/flutter_test.dart';
import 'package:transport_schedule_notebook/models/app_user.dart';

const _passwordHash =
    r'$argon2id$v=19$m=19456,t=2,p=1$c2FsdHNhbHQ$YW5vdGhlcmhhc2g';

void main() {
  test('serializes and restores the complete user model', () {
    final user = AppUser(
      id: 'user-123',
      fullName: 'Jordan Lee',
      email: 'jordan@example.com',
      mobileNumber: '+15551234567',
      passwordHash: _passwordHash,
      role: UserRole.admin,
      createdAt: DateTime.utc(2026, 12, 31, 12),
    );

    final json = user.toJson();
    final restored = AppUser.fromJson(json);

    expect(restored.id, user.id);
    expect(restored.fullName, user.fullName);
    expect(restored.email, user.email);
    expect(restored.mobileNumber, user.mobileNumber);
    expect(restored.passwordHash, user.passwordHash);
    expect(restored.role, user.role);
    expect(restored.createdAt, user.createdAt);
    expect(json, isNot(contains('password')));
  });

  test('generates unique IDs and defaults new accounts to user role', () {
    final first = AppUser.create(
      fullName: 'Jordan Lee',
      email: 'jordan@example.com',
      passwordHash: _passwordHash,
    );
    final second = AppUser.create(
      fullName: 'Jordan Lee',
      email: 'jordan@example.com',
      passwordHash: _passwordHash,
    );

    expect(first.id, isNot(second.id));
    expect(first.id, hasLength(36));
    expect(first.role, UserRole.user);
    expect(first.createdAt, isA<DateTime>());
  });

  test('rejects a plain-text password in the password hash field', () {
    expect(
      () => AppUser(
        id: 'user-123',
        fullName: 'Jordan Lee',
        email: 'jordan@example.com',
        passwordHash: 'plain-text-password',
        role: UserRole.user,
        createdAt: DateTime.utc(2026),
      ),
      throwsArgumentError,
    );
  });
}
