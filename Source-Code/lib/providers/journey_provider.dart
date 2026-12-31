import 'package:flutter/foundation.dart';

import '../models/journey.dart';
import '../services/journey_service.dart';

class JourneyProvider extends ChangeNotifier {
  JourneyProvider(this._journeyService);

  final JourneyService _journeyService;
  List<Journey> _journeys = const [];
  Object? _loadError;
  bool _isLoading = false;
  bool _hasLoaded = false;

  List<Journey> get journeys => List.unmodifiable(_journeys);
  Object? get loadError => _loadError;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;

  Future<void> loadJourneys() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      _journeys = await _journeyService.loadJourneys();
      _hasLoaded = true;
    } on Exception catch (error) {
      _loadError = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveJourney(Journey journey) async {
    if (!_hasLoaded || _loadError != null) {
      throw StateError('Load journeys successfully before saving changes.');
    }

    final updatedJourneys = [..._journeys];
    final existingIndex = updatedJourneys.indexWhere(
      (item) => item.id == journey.id,
    );
    if (existingIndex == -1) {
      updatedJourneys.add(journey);
    } else {
      updatedJourneys[existingIndex] = journey;
    }

    await _journeyService.saveJourneys(updatedJourneys);
    _journeys = updatedJourneys;
    notifyListeners();
  }

  Future<void> deleteJourney(String id) async {
    if (!_hasLoaded || _loadError != null) {
      throw StateError('Load journeys successfully before saving changes.');
    }

    final updatedJourneys = _journeys
        .where((journey) => journey.id != id)
        .toList();
    if (updatedJourneys.length == _journeys.length) {
      throw StateError('The selected journey no longer exists.');
    }

    await _journeyService.saveJourneys(updatedJourneys);
    _journeys = updatedJourneys;
    notifyListeners();
  }
}
