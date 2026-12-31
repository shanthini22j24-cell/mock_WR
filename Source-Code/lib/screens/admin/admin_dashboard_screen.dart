import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../constants/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../services/authorization_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/authorization_guard.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => AuthorizationGuard(
    permission: AppPermission.accessAdminDashboard,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => _signOut(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const AppLogo(size: 72),
          const SizedBox(height: 24),
          Text(
            'Local administration',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text('Signed in as ${context.watch<AuthProvider>().user!.fullName}.'),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('Application settings'),
              subtitle: const Text('Manage permitted local app settings'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.adminSettings),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Role checks are enforced inside this app only. They are not '
            'server-side security controls.',
          ),
        ],
      ),
    ),
  );

  Future<void> _signOut(BuildContext context) async {
    try {
      await context.read<AuthProvider>().signOut();
      if (context.mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
      }
    } on Exception catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not sign out: $error')));
      }
    }
  }
}
