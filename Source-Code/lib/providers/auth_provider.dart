import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService);

  final AuthService _authService;
  AppUser? _user;
  Object? _error;
  bool _isLoading = false;

  AppUser? get user => _user;
  Object? get error => _error;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  Future<void> restoreSession() => _run(() async {
    _user = await _authService.restoreSession();
  });

  Future<bool> checkAuthenticationStatus() async {
    await restoreSession();
    return isAuthenticated;
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? mobileNumber,
  }) => _run(() async {
    _user = await _authService.register(
      fullName: fullName,
      email: email,
      password: password,
      mobileNumber: mobileNumber,
    );
  });

  Future<void> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) => _run(() async {
    _user = await _authService.signIn(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
  });

  Future<void> updateProfile({required String fullName, String? mobileNumber}) {
    final currentUser = _user;
    if (currentUser == null) {
      throw const AuthException('Sign in before updating your profile.');
    }

    return _run(() async {
      _user = await _authService.updateProfile(
        userId: currentUser.id,
        fullName: fullName,
        mobileNumber: mobileNumber,
      );
    });
  }

  Future<void> signOut() => _run(() async {
    await _authService.signOut();
    _user = null;
  });

  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } on Exception catch (error) {
      _error = error;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
