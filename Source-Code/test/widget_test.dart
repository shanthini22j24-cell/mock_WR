import 'package:flutter_test/flutter_test.dart';

import 'package:transport_schedule_notebook/app.dart';
import 'package:transport_schedule_notebook/models/journey.dart';
import 'package:transport_schedule_notebook/models/app_user.dart';
import 'package:transport_schedule_notebook/services/auth_service.dart';
import 'package:transport_schedule_notebook/services/journey_service.dart';

void main() {
  testWidgets('Journey notebook shows its empty state', (tester) async {
    await tester.pumpWidget(
      TransportScheduleNotebookApp(
        journeyService: _MemoryJourneyService(),
        authService: _MemoryAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Transport Schedule Notebook'), findsOneWidget);
    expect(find.text('No journeys yet'), findsOneWidget);
    expect(find.text('Add journey'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Authentication setup'));
    await tester.pumpAndSettle();
    expect(find.text('Local authentication is ready'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });
}

class _MemoryAuthService implements AuthService {
  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
    String? mobileNumber,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AppUser?> restoreSession() async => null;

  @override
  Future<AppUser> signIn({required String email, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}
}

class _MemoryJourneyService implements JourneyService {
  @override
  Future<List<Journey>> loadJourneys() async => const [];

  @override
  Future<void> saveJourneys(List<Journey> journeys) async {}
}
