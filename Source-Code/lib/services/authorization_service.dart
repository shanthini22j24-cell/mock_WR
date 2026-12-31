import '../models/app_user.dart';

enum AppPermission {
  viewDashboard,
  manageJourneys,
  manageFavourites,
  manageReminders,
  manageProfile,
  accessAdminDashboard,
  manageAppSettings,
}

class AuthorizationException implements Exception {
  const AuthorizationException(this.message);

  final String message;

  @override
  String toString() => 'AuthorizationException: $message';
}

class AuthorizationService {
  const AuthorizationService();

  static const _userPermissions = {
    AppPermission.viewDashboard,
    AppPermission.manageJourneys,
    AppPermission.manageFavourites,
    AppPermission.manageReminders,
    AppPermission.manageProfile,
  };
  static const _adminPermissions = {
    AppPermission.viewDashboard,
    AppPermission.accessAdminDashboard,
    AppPermission.manageAppSettings,
  };

  bool canAccess(UserRole? role, AppPermission permission) {
    if (role == null) {
      return false;
    }
    return switch (role) {
      UserRole.user => _userPermissions.contains(permission),
      UserRole.admin => _adminPermissions.contains(permission),
    };
  }

  void requireAccess(UserRole? role, AppPermission permission) {
    if (!canAccess(role, permission)) {
      throw const AuthorizationException(
        'Your account does not have permission to access this feature.',
      );
    }
  }
}
