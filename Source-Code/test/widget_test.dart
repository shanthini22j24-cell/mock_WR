import 'package:flutter_test/flutter_test.dart';

import 'package:transport_schedule_notebook/app.dart';
import 'package:transport_schedule_notebook/models/journey.dart';
import 'package:transport_schedule_notebook/services/journey_service.dart';

void main() {
  testWidgets('Journey notebook shows its empty state', (tester) async {
    await tester.pumpWidget(
      TransportScheduleNotebookApp(journeyService: _MemoryJourneyService()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Transport Schedule Notebook'), findsOneWidget);
    expect(find.text('No journeys yet'), findsOneWidget);
    expect(find.text('Add journey'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Authentication setup'));
    await tester.pumpAndSettle();
    expect(find.text('Authentication not configured'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });
}

class _MemoryJourneyService implements JourneyService {
  @override
  Future<List<Journey>> loadJourneys() async => const [];

  @override
  Future<void> saveJourneys(List<Journey> journeys) async {}
}
