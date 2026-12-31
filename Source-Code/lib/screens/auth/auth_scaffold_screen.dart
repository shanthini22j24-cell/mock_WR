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
        title: 'Local authentication is ready',
        message:
            'Accounts are stored on this device. Registration and sign-in forms '
            'have not been added yet.',
      ),
    );
  }
}
