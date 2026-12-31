import '../models/app_user.dart';

abstract interface class AuthService {
  Future<AppUser?> restoreSession();

  Future<AppUser> signIn({required String email, required String password});

  Future<void> signOut();
}
