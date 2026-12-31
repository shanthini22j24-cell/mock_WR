import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../constants/app_routes.dart';
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? _errorMessage;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkSession());
  }

  Future<void> _checkSession() async {
    if (_isChecking) {
      return;
    }
    setState(() {
      _isChecking = true;
      _errorMessage = null;
    });

    try {
      final isAuthenticated = await context
          .read<AuthProvider>()
          .checkAuthenticationStatus();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacementNamed(
        isAuthenticated ? AppRoutes.dashboard : AppRoutes.login,
      );
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage =
            'Could not verify your saved session. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.pagePadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(size: 96),
                const SizedBox(height: 24),
                Text(
                  AppConstants.appName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 32),
                if (_isChecking)
                  const CircularProgressIndicator()
                else if (_errorMessage case final message?)
                  Column(
                    children: [
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colorScheme.error),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _checkSession,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
