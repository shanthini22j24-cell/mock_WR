import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../models/journey.dart';

class StorageService {
  StorageService({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  Future<List<Journey>> loadJourneys() async {
    final storedJourneys = await _preferences.getString(
      AppConstants.journeysStorageKey,
    );
    if (storedJourneys == null) {
      return const [];
    }

    final decoded = jsonDecode(storedJourneys);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Saved journeys must be a JSON list.');
    }

    return decoded
        .map((entry) {
          if (entry is! Map<String, dynamic>) {
            throw const FormatException(
              'Each saved journey must be a JSON object.',
            );
          }
          return Journey.fromJson(entry);
        })
        .toList(growable: false);
  }

  Future<void> saveJourneys(List<Journey> journeys) {
    final encoded = jsonEncode(
      journeys.map((journey) => journey.toJson()).toList(),
    );
    return _preferences.setString(AppConstants.journeysStorageKey, encoded);
  }
}
