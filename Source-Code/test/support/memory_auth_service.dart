import 'package:transport_schedule_notebook/models/app_user.dart';
import 'package:transport_schedule_notebook/services/auth_service.dart';

class MemoryAuthService implements AuthService {
  final Map<String, _MemoryAccount> _accounts = {};
  AppUser? _persistedUser;

  Set<String> get registeredEmails => _accounts.keys.toSet();

  AppUser seedAccount({
    required String fullName,
    required String email,
    required String password,
    UserRole role = UserRole.user,
    bool authenticated = false,
  }) {
    final user = AppUser.create(
      fullName: fullName,
      email: email.trim().toLowerCase(),
      passwordHash: r'$argon2id$test-hash',
      role: role,
    );
    _accounts[user.email] = _MemoryAccount(user, password);
    if (authenticated) {
      _persistedUser = user;
    }
    return user;
  }

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
    String? mobileNumber,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) {
      throw const AuthException('An account with this email already exists.');
    }
    final user = AppUser.create(
      fullName: fullName.trim(),
      email: normalizedEmail,
      mobileNumber: mobileNumber,
      passwordHash: r'$argon2id$test-hash',
    );
    _accounts[normalizedEmail] = _MemoryAccount(user, password);
    _persistedUser = user;
    return user;
  }

  @override
  Future<AppUser?> restoreSession() async => _persistedUser;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw const AuthException('Invalid email or password.');
    }
    _persistedUser = rememberMe ? account.user : null;
    return account.user;
  }

  @override
  Future<AppUser> updateProfile({
    required String userId,
    required String fullName,
    String? mobileNumber,
  }) async {
    final index = _accounts.entries.firstWhere(
      (entry) => entry.value.user.id == userId,
    );
    final updatedUser = AppUser(
      id: index.value.user.id,
      fullName: fullName.trim(),
      email: index.value.user.email,
      mobileNumber: mobileNumber,
      passwordHash: index.value.user.passwordHash,
      role: index.value.user.role,
      createdAt: index.value.user.createdAt,
    );
    _accounts[index.key] = _MemoryAccount(updatedUser, index.value.password);
    _persistedUser = updatedUser;
    return updatedUser;
  }

  @override
  Future<void> signOut() async {
    _persistedUser = null;
  }
}

class _MemoryAccount {
  const _MemoryAccount(this.user, this.password);

  final AppUser user;
  final String password;
}
