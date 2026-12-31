import '../models/app_user.dart';

abstract interface class AuthService {
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
    String? mobileNumber,
  });

  Future<AppUser?> restoreSession();

  Future<AppUser> signIn({required String email, required String password});

  Future<void> signOut();
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => 'AuthException: $message';
}
