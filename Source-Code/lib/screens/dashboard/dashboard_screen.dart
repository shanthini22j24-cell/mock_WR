import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../services/authorization_service.dart';
import '../../widgets/authorization_guard.dart';
import '../admin/admin_dashboard_screen.dart';
import '../journeys/journey_list_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => AuthorizationGuard(
    permission: AppPermission.viewDashboard,
    child: Consumer<AuthProvider>(
      builder: (context, provider, _) => switch (provider.user!.role) {
        UserRole.user => const JourneyListScreen(),
        UserRole.admin => const AdminDashboardScreen(),
      },
    ),
  );
}
