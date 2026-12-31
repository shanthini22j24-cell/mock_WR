import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:transport_schedule_notebook/constants/app_constants.dart';
import 'package:transport_schedule_notebook/services/storage_service.dart';

void main() {
  late StorageService storage;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    storage = StorageService(preferences: SharedPreferencesAsync());
  });

  test('saves, reads, updates, and removes string data', () async {
    await storage.saveData('test.key', 'first');
    expect(await storage.readData('test.key'), 'first');

    await storage.updateData('test.key', 'updated');
    expect(await storage.readData('test.key'), 'updated');

    await storage.removeData('test.key');
    expect(await storage.readData('test.key'), isNull);
  });

  test('saves and reads JSON through a typed decoder', () async {
    await storage.saveJson('test.json', {'name': 'Trip', 'count': 2});

    final result = await storage.readJson<Map<String, dynamic>>(
      'test.json',
      decode: (value) => value! as Map<String, dynamic>,
    );

    expect(result, {'name': 'Trip', 'count': 2});
  });

  test('removes corrupted JSON and returns null', () async {
    await storage.saveData('test.corrupted', '{not valid json');

    final result = await storage.readJson<Object?>(
      'test.corrupted',
      decode: (value) => value,
    );

    expect(result, isNull);
    expect(await storage.readData('test.corrupted'), isNull);
  });

  test('journey loading safely clears corrupted stored data', () async {
    await storage.saveData(AppConstants.journeysStorageKey, 'not json');

    expect(await storage.loadJourneys(), isEmpty);
    expect(await storage.readData(AppConstants.journeysStorageKey), isNull);
  });

  test('defines independent keys for each stored data group', () {
    final keys = {
      AppConstants.usersStorageKey,
      AppConstants.journeysStorageKey,
      AppConstants.settingsStorageKey,
      AppConstants.favouritesStorageKey,
    };

    expect(keys, hasLength(4));
  });
}
