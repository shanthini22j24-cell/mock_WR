import 'package:uuid/uuid.dart';

import '../constants/app_constants.dart';

enum UserRole { user, admin }

class AppUser {
  AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    required this.role,
    required this.createdAt,
    this.mobileNumber,
  }) {
    if (id.trim().isEmpty) {
      throw ArgumentError('User ID must not be empty.');
    }
    if (fullName.trim().isEmpty) {
      throw ArgumentError('Full name must not be empty.');
    }
    if (email.trim().isEmpty) {
      throw ArgumentError('Email must not be empty.');
    }
    if (!passwordHash.startsWith(AppConstants.passwordHashAlgorithmPrefix)) {
      throw ArgumentError(
        'Password must be an encoded Argon2id hash, not plain text.',
      );
    }
  }

  final String id;
  final String fullName;
  final String email;
  final String? mobileNumber;
  final String passwordHash;
  final UserRole role;
  final DateTime createdAt;

  factory AppUser.create({
    required String fullName,
    required String email,
    String? mobileNumber,
    required String passwordHash,
    UserRole role = UserRole.user,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: const Uuid().v4(),
      fullName: fullName,
      email: email,
      mobileNumber: mobileNumber,
      passwordHash: passwordHash,
      role: role,
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'mobileNumber': mobileNumber,
    'passwordHash': passwordHash,
    'role': role.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final mobileNumber = json['mobileNumber'];
    if (mobileNumber != null && mobileNumber is! String) {
      throw const FormatException('User mobile number must be a string.');
    }

    final roleName = json['role'];
    if (roleName is! String) {
      throw const FormatException('User role must be a string.');
    }
    final role = UserRole.values.where((value) => value.name == roleName);
    if (role.isEmpty) {
      throw const FormatException('User role is not supported.');
    }

    final createdAtValue = json['createdAt'];
    if (createdAtValue is! String) {
      throw const FormatException('User creation date must be a string.');
    }
    final createdAt = DateTime.tryParse(createdAtValue);
    if (createdAt == null) {
      throw const FormatException('User creation date is invalid.');
    }

    return AppUser(
      id: _requiredString(json, 'id'),
      fullName: _requiredString(json, 'fullName'),
      email: _requiredString(json, 'email'),
      mobileNumber: mobileNumber,
      passwordHash: _requiredString(json, 'passwordHash'),
      role: role.first,
      createdAt: createdAt,
    );
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('User $key must be a non-empty string.');
    }
    return value;
  }
}
