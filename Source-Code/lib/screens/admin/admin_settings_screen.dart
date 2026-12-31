import 'package:material_ui/material_ui.dart';

import '../../services/authorization_service.dart';
import '../../widgets/authorization_guard.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => AuthorizationGuard(
    permission: AppPermission.manageAppSettings,
    child: Scaffold(
      appBar: AppBar(title: const Text('Application settings')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'This area is restricted to administrators. Settings configured '
          'here apply only to this device.',
        ),
      ),
    ),
  );
}
