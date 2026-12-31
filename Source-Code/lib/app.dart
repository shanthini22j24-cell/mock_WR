import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'constants/app_constants.dart';
import 'constants/app_routes.dart';
import 'providers/auth_provider.dart';
import 'providers/journey_provider.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_settings_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/registration_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/journeys/journey_list_screen.dart';
import 'screens/journeys/journey_form_screen.dart';
import 'models/journey.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/authorization_service.dart';
import 'services/journey_service.dart';
import 'services/local_auth_service.dart';
import 'services/notification_service.dart';
import 'services/password_hash_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class TransportScheduleNotebookApp extends StatelessWidget {
  const TransportScheduleNotebookApp({
    super.key,
    this.journeyService,
    this.authService,
  });

  final JourneyService? journeyService;
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthorizationService>(create: (_) => AuthorizationService()),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            authService ??
                LocalAuthService(
                  StorageService(),
                  SecureStorageService(),
                  passwordHashService: PasswordHashService(),
                ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => JourneyProvider(
            journeyService ?? LocalJourneyService(StorageService()),
          )..loadJourneys(),
        ),
        Provider<NotificationService>(create: (_) => NotificationService()),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: const SplashScreen(),
          onGenerateRoute: (settings) => _generateRoute(context, settings),
        ),
      ),
    );
  }

  Route<void> _generateRoute(BuildContext context, RouteSettings settings) {
    final user = context.read<AuthProvider>().user;
    final authorization = context.read<AuthorizationService>();
    final Widget page;

    switch (settings.name) {
      case AppRoutes.login:
        page = user == null ? const LoginScreen() : const DashboardScreen();
      case AppRoutes.register:
        page = user == null
            ? const RegistrationScreen()
            : const DashboardScreen();
      case AppRoutes.dashboard:
        page = const DashboardScreen();
      case AppRoutes.journeys:
        page = const JourneyListScreen();
      case AppRoutes.journeyForm:
        final arguments = settings.arguments;
        if (arguments != null && arguments is! Journey) {
          page = const _UnknownRouteScreen();
        } else {
          page = JourneyFormScreen(journey: arguments as Journey?);
        }
      case AppRoutes.profile:
        page = const ProfileScreen();
      case AppRoutes.adminDashboard:
        page = const AdminDashboardScreen();
      case AppRoutes.adminSettings:
        page = const AdminSettingsScreen();
      default:
        page = const _UnknownRouteScreen();
    }

    final permission = switch (settings.name) {
      AppRoutes.dashboard => AppPermission.viewDashboard,
      AppRoutes.journeys ||
      AppRoutes.journeyForm => AppPermission.manageJourneys,
      AppRoutes.profile => AppPermission.manageProfile,
      AppRoutes.adminDashboard => AppPermission.accessAdminDashboard,
      AppRoutes.adminSettings => AppPermission.manageAppSettings,
      _ => null,
    };
    final routedPage = switch (settings.name) {
      AppRoutes.login ||
      AppRoutes.register when user != null => const DashboardScreen(),
      _
          when permission != null &&
              !authorization.canAccess(user?.role, permission) =>
        const _AccessDeniedRouteScreen(),
      _ => page,
    };

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => routedPage,
    );
  }
}

class _AccessDeniedRouteScreen extends StatelessWidget {
  const _AccessDeniedRouteScreen();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(title: const Text('Access restricted')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              user == null
                  ? 'Sign in to continue.'
                  : 'Your account does not have access to this screen.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                user == null ? AppRoutes.login : AppRoutes.dashboard,
                (_) => false,
              ),
              child: Text(user == null ? 'Go to login' : 'Back to dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnknownRouteScreen extends StatelessWidget {
  const _UnknownRouteScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Page not found')),
    body: const Center(child: Text('This page is not available.')),
  );
}
