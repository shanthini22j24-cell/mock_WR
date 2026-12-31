import 'dart:convert';
import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../models/journey.dart';

class StorageService {
  StorageService({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  Future<void> saveData(String key, String value) =>
      _preferences.setString(key, value);

  Future<String?> readData(String key) => _preferences.getString(key);

  Future<void> updateData(String key, String value) => saveData(key, value);

  Future<void> removeData(String key) => _preferences.remove(key);

  Future<void> saveJson(String key, Object? value) =>
      saveData(key, jsonEncode(value));

  Future<T?> readJson<T>(
    String key, {
    required T Function(Object? value) decode,
  }) async {
    try {
      final storedValue = await readData(key);
      if (storedValue == null) {
        return null;
      }
      return decode(jsonDecode(storedValue));
    } on FormatException catch (error, stackTrace) {
      await _removeCorruptedJson(key, error, stackTrace);
      return null;
    } on TypeError catch (error, stackTrace) {
      await _removeCorruptedJson(key, error, stackTrace);
      return null;
    }
  }

  Future<void> _removeCorruptedJson(
    String key,
    Object error,
    StackTrace stackTrace,
  ) async {
    log(
      'Removing corrupted JSON stored at "$key".',
      name: 'StorageService',
      error: error,
      stackTrace: stackTrace,
    );
    await removeData(key);
  }

  Future<void> updateJson(String key, Object? value) => saveJson(key, value);

  Future<List<Journey>> loadJourneys() async =>
      await readJson<List<Journey>>(
        AppConstants.journeysStorageKey,
        decode: (value) {
          if (value is! List<dynamic>) {
            throw const FormatException('Saved journeys must be a JSON list.');
          }

          return value
              .map((entry) {
                if (entry is! Map<String, dynamic>) {
                  throw const FormatException(
                    'Each saved journey must be a JSON object.',
                  );
                }
                return Journey.fromJson(entry);
              })
              .toList(growable: false);
        },
      ) ??
      const [];

  Future<void> saveJourneys(List<Journey> journeys) {
    return saveJson(
      AppConstants.journeysStorageKey,
      journeys.map((journey) => journey.toJson()).toList(),
    );
  }
}
