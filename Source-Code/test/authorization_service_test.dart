import 'package:flutter_test/flutter_test.dart';
import 'package:transport_schedule_notebook/models/app_user.dart';
import 'package:transport_schedule_notebook/services/authorization_service.dart';

void main() {
  const service = AuthorizationService();

  test('users receive personal application permissions', () {
    expect(
      service.canAccess(UserRole.user, AppPermission.manageJourneys),
      isTrue,
    );
    expect(
      service.canAccess(UserRole.user, AppPermission.manageFavourites),
      isTrue,
    );
    expect(
      service.canAccess(UserRole.user, AppPermission.manageReminders),
      isTrue,
    );
    expect(
      service.canAccess(UserRole.user, AppPermission.manageProfile),
      isTrue,
    );
    expect(
      service.canAccess(UserRole.user, AppPermission.accessAdminDashboard),
      isFalse,
    );
    expect(
      service.canAccess(UserRole.user, AppPermission.manageAppSettings),
      isFalse,
    );
  });

  test(
    'admins receive administration permissions without user permissions',
    () {
      expect(
        service.canAccess(UserRole.admin, AppPermission.accessAdminDashboard),
        isTrue,
      );
      expect(
        service.canAccess(UserRole.admin, AppPermission.manageAppSettings),
        isTrue,
      );
      expect(
        service.canAccess(UserRole.admin, AppPermission.manageJourneys),
        isFalse,
      );
    },
  );

  test('anonymous users cannot access protected permissions', () {
    expect(service.canAccess(null, AppPermission.viewDashboard), isFalse);
    expect(
      () => service.requireAccess(null, AppPermission.manageJourneys),
      throwsA(isA<AuthorizationException>()),
    );
  });
}
