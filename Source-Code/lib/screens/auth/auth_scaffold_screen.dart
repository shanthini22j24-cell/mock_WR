import 'package:material_ui/material_ui.dart';

import '../../widgets/empty_state.dart';

class AuthScaffoldScreen extends StatelessWidget {
  const AuthScaffoldScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: const EmptyState(
        icon: Icons.lock_outline,
        title: 'Authentication not configured',
        message:
            'This notebook works locally. Connect an AuthService implementation '
            'to enable sign-in; this scaffold does not accept or simulate credentials.',
      ),
    );
  }
}
