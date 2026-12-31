import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../constants/app_routes.dart';
import '../providers/auth_provider.dart';
import '../services/authorization_service.dart';

class AuthorizationGuard extends StatelessWidget {
  const AuthorizationGuard({
    required this.permission,
    required this.child,
    super.key,
  });

  final AppPermission permission;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final authorization = context.read<AuthorizationService>();
    if (authorization.canAccess(user?.role, permission)) {
      return child;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Access restricted')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 44),
              const SizedBox(height: 12),
              Text(
                user == null
                    ? 'Sign in to continue.'
                    : 'Your account does not have access to this screen.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  final route = user == null
                      ? AppRoutes.login
                      : AppRoutes.dashboard;
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil(route, (_) => false);
                },
                child: Text(user == null ? 'Go to login' : 'Back to dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
