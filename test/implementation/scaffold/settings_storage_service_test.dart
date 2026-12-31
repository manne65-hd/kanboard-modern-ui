import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanboard_modern_ui/services/shared_preferences_settings_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Preferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  final confirmation = Completer<void>();
  _Preferences({this.readError});

  final Object? readError;

  @override
  Future<String?> getString(String key) async {
    if (readError case final error?) throw error;
    return values[key];
  }

  @override
  Future<void> setString(String key, String value) async {
    await confirmation.future;
    values[key] = value;
  }
}

void main() {
  const key = 'kanboard_modern_ui.application_settings';
  const record = '{"schemaVersion":1,"language":"de","theme":"dark"}';
  late _Preferences client;
  late SharedPreferencesSettingsStorageService storage;

  setUp(() {
    client = _Preferences();
    storage = SharedPreferencesSettingsStorageService(preferences: client);
  });

  test('reads fresh values and preserves unrelated keys', () async {
    client.values['other'] = 'untouched';
    expect(await storage.read(), isNull);
    final write = storage.write(record);
    expect(await storage.read(), isNull);
    client.confirmation.complete();
    await write;
    expect(client.values, {key: record, 'other': 'untouched'});
    expect(await storage.read(), record);
    client.values[key] = '{';
    expect(await storage.read(), '{');
  });

  test(
    'propagates read failures instead of reporting an absent record',
    () async {
      final error = StateError('read failed');
      storage = SharedPreferencesSettingsStorageService(
        preferences: _Preferences(readError: error),
      );
      await expectLater(storage.read(), throwsA(same(error)));
    },
  );

  test(
    'waits for platform confirmation and propagates write failures',
    () async {
      client.values[key] = record;
      final error = StateError('write failed');
      final failure = expectLater(storage.write('{}'), throwsA(same(error)));
      client.confirmation.completeError(error);
      await failure;
      expect(await storage.read(), record);
    },
  );
}
