import 'dart:async';
import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'constants/app_constants.dart';
import 'providers/auth_provider.dart';
import 'providers/journey_provider.dart';
import 'screens/journeys/journey_list_screen.dart';
import 'services/auth_service.dart';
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
        ChangeNotifierProvider(
          create: (_) {
            final provider = AuthProvider(
              authService ??
                  LocalAuthService(
                    StorageService(),
                    SecureStorageService(),
                    passwordHashService: PasswordHashService(),
                  ),
            );
            unawaited(
              provider.restoreSession().then<void>(
                (_) {},
                onError: (Object error, StackTrace stackTrace) {
                  log(
                    'Unable to restore the authentication session.',
                    name: 'TransportScheduleNotebookApp',
                    error: error,
                    stackTrace: stackTrace,
                  );
                },
              ),
            );
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) => JourneyProvider(
            journeyService ?? LocalJourneyService(StorageService()),
          )..loadJourneys(),
        ),
        Provider<NotificationService>(create: (_) => NotificationService()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const JourneyListScreen(),
      ),
    );
  }
}
