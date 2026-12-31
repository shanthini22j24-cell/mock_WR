import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:transport_schedule_notebook/app.dart';
import 'package:transport_schedule_notebook/constants/app_routes.dart';
import 'package:transport_schedule_notebook/models/app_user.dart';
import 'package:transport_schedule_notebook/screens/auth/login_screen.dart';
import 'package:transport_schedule_notebook/screens/auth/registration_screen.dart';
import 'package:transport_schedule_notebook/screens/journeys/journey_list_screen.dart';
import 'package:transport_schedule_notebook/services/journey_service.dart';
import 'package:transport_schedule_notebook/models/journey.dart';

import 'support/memory_auth_service.dart';

void main() {
  testWidgets(
    'splash shows the app logo then sends signed-out users to login',
    (tester) async {
      final authService = MemoryAuthService();
      await tester.pumpWidget(_app(authService));

      expect(find.text('Transport Schedule Notebook'), findsOneWidget);
      expect(find.byIcon(Icons.directions_transit_rounded), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets('registration validates input and reaches dashboard on success', (
    tester,
  ) async {
    final authService = MemoryAuthService();
    await _pumpApp(tester, authService);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.byType(RegistrationScreen), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('register-password')));
    expect(
      _isPasswordObscured(tester, const ValueKey('register-password')),
      isTrue,
    );
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(
      _isPasswordObscured(tester, const ValueKey('register-password')),
      isFalse,
    );
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pumpAndSettle();
    await _tapRegister(tester);
    expect(find.text('Full name is required.'), findsOneWidget);
    expect(find.text('Email address is required.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('register-full-name')),
      'Taylor Morgan',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-email')),
      'invalid-email',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password')),
      'weak',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password')),
      'weak',
    );
    await _tapRegister(tester);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('register-email')),
      'taylor@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password')),
      'TrainPlan2026!',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password')),
      'TrainPlan2025!',
    );
    await _tapRegister(tester);
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password')),
      'TrainPlan2026!',
    );
    await _tapRegister(tester);

    expect(find.text('No journeys yet'), findsOneWidget);
    expect(authService.registeredEmails, contains('taylor@example.com'));
  });

  testWidgets('duplicate registration displays the AuthService error', (
    tester,
  ) async {
    final authService = MemoryAuthService()
      ..seedAccount(
        fullName: 'Existing Account',
        email: 'person@example.com',
        password: 'TrainPlan2026!',
      );
    await _pumpApp(tester, authService);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('register-full-name')),
      'New Person',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-email')),
      'PERSON@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password')),
      'TrainPlan2026!',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password')),
      'TrainPlan2026!',
    );
    await _tapRegister(tester);

    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );
    expect(find.byType(RegistrationScreen), findsOneWidget);
  });

  testWidgets('invalid login stays on login and valid login opens dashboard', (
    tester,
  ) async {
    final authService = MemoryAuthService()
      ..seedAccount(
        fullName: 'Taylor Morgan',
        email: 'taylor@example.com',
        password: 'TrainPlan2026!',
      );
    await _pumpApp(tester, authService);
    expect(
      _isPasswordObscured(tester, const ValueKey('login-password')),
      isTrue,
    );
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(
      _isPasswordObscured(tester, const ValueKey('login-password')),
      isFalse,
    );
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Password recovery'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'not-an-email',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'TrainPlan2026!',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'taylor@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'wrong-password',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email or password.'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'TrainPlan2026!',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('No journeys yet'), findsOneWidget);
  });

  testWidgets('remember me controls whether login survives app restart', (
    tester,
  ) async {
    final authService = MemoryAuthService()
      ..seedAccount(
        fullName: 'Taylor Morgan',
        email: 'taylor@example.com',
        password: 'TrainPlan2026!',
      );
    await _pumpApp(tester, authService);

    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'taylor@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'TrainPlan2026!',
    );
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('No journeys yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpApp(tester, authService);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('startup restores a session and logout returns to login', (
    tester,
  ) async {
    final authService = MemoryAuthService()
      ..seedAccount(
        fullName: 'Taylor Morgan',
        email: 'taylor@example.com',
        password: 'TrainPlan2026!',
        authenticated: true,
      );
    await _pumpApp(tester, authService);
    expect(find.text('No journeys yet'), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpApp(tester, authService);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('authenticated users cannot open admin routes by name', (
    tester,
  ) async {
    final authService = MemoryAuthService()
      ..seedAccount(
        fullName: 'Taylor Morgan',
        email: 'taylor@example.com',
        password: 'TrainPlan2026!',
        authenticated: true,
      );
    await _pumpApp(tester, authService);

    tester
        .state<NavigatorState>(find.byType(Navigator).last)
        .pushNamed(AppRoutes.adminDashboard);
    await tester.pumpAndSettle();

    expect(find.text('Access restricted'), findsOneWidget);
    expect(find.text('Local administration'), findsNothing);
  });

  testWidgets('protected dashboard routes and screens reject anonymous users', (
    tester,
  ) async {
    final authService = MemoryAuthService();
    await _pumpApp(tester, authService);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last);

    navigator.pushNamed(AppRoutes.dashboard);
    await tester.pumpAndSettle();
    expect(find.text('Access restricted'), findsOneWidget);
    expect(find.text('No journeys yet'), findsNothing);

    navigator.pop();
    await tester.pumpAndSettle();
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const JourneyListScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Access restricted'), findsOneWidget);
    expect(find.text('No journeys yet'), findsNothing);
  });

  testWidgets(
    'admin sessions land on the restricted administration dashboard',
    (tester) async {
      final authService = MemoryAuthService()
        ..seedAccount(
          fullName: 'Admin User',
          email: 'admin@example.com',
          password: 'TrainPlan2026!',
          role: UserRole.admin,
          authenticated: true,
        );
      await _pumpApp(tester, authService);

      expect(find.text('Local administration'), findsOneWidget);
      await tester.tap(find.text('Application settings'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('This area is restricted to administrators.'),
        findsOneWidget,
      );
    },
  );
}

TransportScheduleNotebookApp _app(MemoryAuthService authService) =>
    TransportScheduleNotebookApp(
      journeyService: _MemoryJourneyService(),
      authService: authService,
    );

Future<void> _pumpApp(
  WidgetTester tester,
  MemoryAuthService authService,
) async {
  await tester.pumpWidget(_app(authService));
  await tester.pumpAndSettle();
}

Future<void> _tapRegister(WidgetTester tester) async {
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
  final button = find.byKey(const ValueKey('register-submit'));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

bool _isPasswordObscured(WidgetTester tester, Key fieldKey) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(fieldKey),
        matching: find.byType(EditableText),
      ),
    )
    .obscureText;

class _MemoryJourneyService implements JourneyService {
  @override
  Future<List<Journey>> loadJourneys() async => const [];

  @override
  Future<void> saveJourneys(List<Journey> journeys) async {}
}
