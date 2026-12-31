import 'dart:convert';

import '../constants/app_constants.dart';
import '../models/app_user.dart';
import 'auth_service.dart';
import 'password_hash_service.dart';
import 'secure_storage_service.dart';
import 'storage_service.dart';

class LocalAuthService implements AuthService {
  LocalAuthService(
    this._storageService,
    this._secureStorageService, {
    PasswordHashService? passwordHashService,
  }) : _passwordHashService = passwordHashService ?? PasswordHashService();

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const _minimumPasswordLength = 8;

  final StorageService _storageService;
  final SecureStorageService _secureStorageService;
  final PasswordHashService _passwordHashService;

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
    String? mobileNumber,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    if (!_emailPattern.hasMatch(normalizedEmail)) {
      throw const AuthException('Enter a valid email address.');
    }
    if (fullName.trim().isEmpty) {
      throw const AuthException('Full name must not be empty.');
    }
    if (password.length < _minimumPasswordLength ||
        !_isPasswordLengthValid(password)) {
      throw const AuthException(
        'Password must be at least 8 characters and no more than 1024 UTF-8 bytes.',
      );
    }

    final accounts = await _readAccounts();
    if (accounts.any((account) => account.email == normalizedEmail)) {
      throw const AuthException('An account with this email already exists.');
    }

    final passwordHash = await _passwordHashService.hashPassword(password);
    final user = AppUser.create(
      fullName: fullName.trim(),
      email: normalizedEmail,
      mobileNumber: _normalizeMobileNumber(mobileNumber),
      passwordHash: passwordHash,
    );
    final account = _LocalAccount.fromUser(user);

    await _secureStorageService.writeUserPasswordHash(
      userId: user.id,
      passwordHash: passwordHash,
    );
    accounts.add(account);
    await _writeAccounts(accounts);
    await _secureStorageService.writeSessionUserId(user.id);
    return user;
  }

  @override
  Future<AppUser?> restoreSession() async {
    final userId = await _secureStorageService.readSessionUserId();
    if (userId == null) {
      return null;
    }

    final accounts = await _readAccounts();
    final account = _findAccountById(accounts, userId);
    final passwordHash = await _secureStorageService.readUserPasswordHash(
      userId,
    );
    if (account == null ||
        passwordHash == null ||
        !PasswordHashService.isEncodedHash(passwordHash)) {
      await _secureStorageService.deleteSessionUserId();
      return null;
    }

    return account.toUser(passwordHash);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    if (!_isPasswordLengthValid(password)) {
      throw const AuthException('Invalid email or password.');
    }
    final account = _findAccountByEmail(await _readAccounts(), normalizedEmail);
    if (account == null) {
      throw const AuthException('Invalid email or password.');
    }

    final passwordHash = await _secureStorageService.readUserPasswordHash(
      account.id,
    );
    if (passwordHash == null ||
        !PasswordHashService.isEncodedHash(passwordHash)) {
      throw const AuthException('Invalid email or password.');
    }

    final isValid = await _passwordHashService.verifyPassword(
      password: password,
      encodedHash: passwordHash,
    );
    if (!isValid) {
      throw const AuthException('Invalid email or password.');
    }

    if (rememberMe) {
      await _secureStorageService.writeSessionUserId(account.id);
    } else {
      await _secureStorageService.deleteSessionUserId();
    }
    return account.toUser(passwordHash);
  }

  @override
  Future<AppUser> updateProfile({
    required String userId,
    required String fullName,
    String? mobileNumber,
  }) async {
    final normalizedName = fullName.trim();
    if (normalizedName.isEmpty) {
      throw const AuthException('Full name must not be empty.');
    }

    final accounts = await _readAccounts();
    final account = _findAccountById(accounts, userId);
    final passwordHash = await _secureStorageService.readUserPasswordHash(
      userId,
    );
    if (account == null ||
        passwordHash == null ||
        !PasswordHashService.isEncodedHash(passwordHash)) {
      throw const AuthException('The account could not be found.');
    }

    final updatedAccount = account.copyWith(
      fullName: normalizedName,
      mobileNumber: _normalizeMobileNumber(mobileNumber),
    );
    accounts[accounts.indexOf(account)] = updatedAccount;
    await _writeAccounts(accounts);
    return updatedAccount.toUser(passwordHash);
  }

  @override
  Future<void> signOut() async {
    await _secureStorageService.deleteAuthToken();
    await _secureStorageService.deleteSessionUserId();
  }

  Future<List<_LocalAccount>> _readAccounts() async =>
      await _storageService.readJson<List<_LocalAccount>>(
        AppConstants.usersStorageKey,
        decode: (value) {
          if (value is! List<dynamic>) {
            throw const FormatException('Saved accounts must be a JSON list.');
          }
          return value
              .map((entry) {
                if (entry is! Map<String, dynamic>) {
                  throw const FormatException(
                    'Each saved account must be a JSON object.',
                  );
                }
                return _LocalAccount.fromJson(entry);
              })
              .toList(growable: true);
        },
      ) ??
      [];

  Future<void> _writeAccounts(List<_LocalAccount> accounts) =>
      _storageService.saveJson(
        AppConstants.usersStorageKey,
        accounts.map((account) => account.toJson()).toList(),
      );

  static _LocalAccount? _findAccountById(
    List<_LocalAccount> accounts,
    String userId,
  ) {
    for (final account in accounts) {
      if (account.id == userId) {
        return account;
      }
    }
    return null;
  }

  static _LocalAccount? _findAccountByEmail(
    List<_LocalAccount> accounts,
    String email,
  ) {
    for (final account in accounts) {
      if (account.email == email) {
        return account;
      }
    }
    return null;
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  static bool _isPasswordLengthValid(String password) {
    final length = utf8.encode(password).length;
    return length > 0 && length <= PasswordHashService.maxPasswordBytes;
  }

  static String? _normalizeMobileNumber(String? mobileNumber) {
    final normalized = mobileNumber?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }
}

class _LocalAccount {
  const _LocalAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.createdAt,
    this.mobileNumber,
  });

  final String id;
  final String fullName;
  final String email;
  final String? mobileNumber;
  final UserRole role;
  final DateTime createdAt;

  factory _LocalAccount.fromUser(AppUser user) => _LocalAccount(
    id: user.id,
    fullName: user.fullName,
    email: user.email,
    mobileNumber: user.mobileNumber,
    role: user.role,
    createdAt: user.createdAt,
  );

  _LocalAccount copyWith({
    required String fullName,
    required String? mobileNumber,
  }) => _LocalAccount(
    id: id,
    fullName: fullName,
    email: email,
    mobileNumber: mobileNumber,
    role: role,
    createdAt: createdAt,
  );

  factory _LocalAccount.fromJson(Map<String, dynamic> json) {
    final id = _requiredString(json, 'id');
    final fullName = _requiredString(json, 'fullName');
    final email = _requiredString(json, 'email');
    if (email != email.trim().toLowerCase() ||
        !LocalAuthService._emailPattern.hasMatch(email)) {
      throw const FormatException('Account email address is invalid.');
    }
    final mobileNumber = json['mobileNumber'];
    if (mobileNumber != null && mobileNumber is! String) {
      throw const FormatException('Account mobile number must be a string.');
    }

    final roleName = _requiredString(json, 'role');
    final matchingRoles = UserRole.values.where(
      (role) => role.name == roleName,
    );
    if (matchingRoles.isEmpty) {
      throw const FormatException('Account role is not supported.');
    }

    final createdAtValue = _requiredString(json, 'createdAt');
    final createdAt = DateTime.tryParse(createdAtValue);
    if (createdAt == null) {
      throw const FormatException('Account creation date is invalid.');
    }

    return _LocalAccount(
      id: id,
      fullName: fullName,
      email: email,
      mobileNumber: mobileNumber,
      role: matchingRoles.first,
      createdAt: createdAt,
    );
  }

  AppUser toUser(String passwordHash) => AppUser(
    id: id,
    fullName: fullName,
    email: email,
    mobileNumber: mobileNumber,
    passwordHash: passwordHash,
    role: role,
    createdAt: createdAt,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'mobileNumber': mobileNumber,
    'role': role.name,
    'createdAt': createdAt.toIso8601String(),
  };

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Account $key must be a non-empty string.');
    }
    return value;
  }
}
