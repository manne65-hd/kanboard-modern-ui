import 'package:shared_preferences/shared_preferences.dart';

import 'settings_storage_service.dart';

/// Stores one non-confidential JSON record using the default platform backend.
class SharedPreferencesSettingsStorageService
    implements SettingsStorageService {
  /// Uses Android DataStore on Android unless a custom client is supplied.
  SharedPreferencesSettingsStorageService({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'kanboard_modern_ui.application_settings';
  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read() => _preferences.getString(_key);

  @override
  Future<void> write(String value) => _preferences.setString(_key, value);
}
