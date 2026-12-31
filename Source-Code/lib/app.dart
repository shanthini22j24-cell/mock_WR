import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'constants/app_constants.dart';
import 'providers/journey_provider.dart';
import 'screens/journeys/journey_list_screen.dart';
import 'services/journey_service.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class TransportScheduleNotebookApp extends StatelessWidget {
  const TransportScheduleNotebookApp({super.key, this.journeyService});

  final JourneyService? journeyService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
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
