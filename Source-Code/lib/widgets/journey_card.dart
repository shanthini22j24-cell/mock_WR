import 'package:material_ui/material_ui.dart';

import '../models/journey.dart';
import '../theme/app_theme.dart';
import '../utils/date_time_formatters.dart';

class JourneyCard extends StatelessWidget {
  const JourneyCard({
    required this.journey,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Journey journey;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: AppTheme.cardContentPadding,
        leading: const CircleAvatar(child: Icon(Icons.train_outlined)),
        title: Text('${journey.origin} to ${journey.destination}'),
        subtitle: Text(
          [
            DateTimeFormatters.formatJourneyDeparture(journey.departureAt),
            if (journey.notes.isNotEmpty) journey.notes,
          ].join('\n'),
        ),
        isThreeLine: journey.notes.isNotEmpty,
        trailing: PopupMenuButton<String>(
          tooltip: 'Journey actions',
          onSelected: (action) {
            if (action == 'edit') {
              onEdit();
            } else if (action == 'delete') {
              onDelete();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
