import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_routes.dart';
import '../../models/journey.dart';
import '../../providers/auth_provider.dart';
import '../../providers/journey_provider.dart';
import '../../services/authorization_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/authorization_guard.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/journey_card.dart';

class JourneyListScreen extends StatelessWidget {
  const JourneyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthorizationGuard(
      permission: AppPermission.manageJourneys,
      child: Consumer<JourneyProvider>(
        builder: (context, provider, _) => Scaffold(
          appBar: AppBar(
            title: const Text(AppConstants.appName),
            actions: [
              IconButton(
                tooltip: 'Profile',
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.profile),
                icon: const Icon(Icons.account_circle_outlined),
              ),
              IconButton(
                tooltip: 'Sign out',
                onPressed: () => _signOut(context),
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: _buildBody(context, provider),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: provider.isLoading || provider.loadError != null
                ? null
                : () => _openJourneyForm(context),
            icon: const Icon(Icons.add),
            label: const Text('Add journey'),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, JourneyProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.loadError case final error?) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load journeys',
        message: error.toString(),
        action: FilledButton.icon(
          onPressed: provider.loadJourneys,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      );
    }

    if (provider.journeys.isEmpty) {
      return EmptyState(
        icon: Icons.directions_transit_outlined,
        title: 'No journeys yet',
        message: 'Save your first trip to start your transport notebook.',
        action: FilledButton.icon(
          onPressed: () => _openJourneyForm(context),
          icon: const Icon(Icons.add),
          label: const Text('Add journey'),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppTheme.pagePadding),
      itemCount: provider.journeys.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppTheme.cardSpacing),
      itemBuilder: (context, index) {
        final journey = provider.journeys[index];
        return JourneyCard(
          journey: journey,
          onEdit: () => _openJourneyForm(context, journey: journey),
          onDelete: () => _confirmDelete(context, provider, journey),
        );
      },
    );
  }

  Future<void> _openJourneyForm(BuildContext context, {Journey? journey}) {
    return Navigator.of(context)
        .pushNamed<void>(AppRoutes.journeyForm, arguments: journey);
  }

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

  Future<void> _confirmDelete(
    BuildContext context,
    JourneyProvider provider,
    Journey journey,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete journey?'),
        content: Text(
          'Remove ${journey.origin} to ${journey.destination} from your notebook?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !context.mounted) {
      return;
    }

    try {
      await provider.deleteJourney(journey.id);
    } on Exception catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete journey: $error')),
      );
    }
  }
}
