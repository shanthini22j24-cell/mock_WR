import 'package:flutter_test/flutter_test.dart';
import 'package:transport_schedule_notebook/models/journey.dart';
import 'package:transport_schedule_notebook/providers/journey_provider.dart';
import 'package:transport_schedule_notebook/services/journey_service.dart';

void main() {
  test('Journey JSON can be serialized and restored', () {
    final journey = Journey(
      id: 'journey-1',
      origin: 'Central Station',
      destination: 'Airport',
      departureAt: DateTime.utc(2027, 1, 2, 9),
      notes: 'Platform 3',
    );

    final restored = Journey.fromJson(journey.toJson());

    expect(restored.id, journey.id);
    expect(restored.origin, journey.origin);
    expect(restored.destination, journey.destination);
    expect(restored.departureAt, journey.departureAt);
    expect(restored.notes, journey.notes);
  });

  test('Journey provider saves updates and deletes', () async {
    final service = _MemoryJourneyService();
    final provider = JourneyProvider(service);
    final journey = Journey(
      id: 'journey-1',
      origin: 'Central Station',
      destination: 'Airport',
      departureAt: DateTime.utc(2027, 1, 2, 9),
      notes: '',
    );

    await provider.loadJourneys();
    await provider.saveJourney(journey);
    expect(provider.journeys, [journey]);

    final updatedJourney = Journey(
      id: journey.id,
      origin: journey.origin,
      destination: 'North Terminal',
      departureAt: journey.departureAt,
      notes: '',
    );
    await provider.saveJourney(updatedJourney);
    expect(provider.journeys.single.destination, 'North Terminal');

    await provider.deleteJourney(journey.id);
    expect(provider.journeys, isEmpty);
  });
}

class _MemoryJourneyService implements JourneyService {
  List<Journey> _journeys = [];

  @override
  Future<List<Journey>> loadJourneys() async => List.unmodifiable(_journeys);

  @override
  Future<void> saveJourneys(List<Journey> journeys) async {
    _journeys = List.of(journeys);
  }
}
