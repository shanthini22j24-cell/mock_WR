import '../models/journey.dart';
import 'storage_service.dart';

abstract interface class JourneyService {
  Future<List<Journey>> loadJourneys();

  Future<void> saveJourneys(List<Journey> journeys);
}

class LocalJourneyService implements JourneyService {
  LocalJourneyService(this._storageService);

  final StorageService _storageService;

  @override
  Future<List<Journey>> loadJourneys() => _storageService.loadJourneys();

  @override
  Future<void> saveJourneys(List<Journey> journeys) =>
      _storageService.saveJourneys(journeys);
}
