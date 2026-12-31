/// Storage for a single global preferences record, never credentials.
abstract interface class SettingsStorageService {
  /// Returns the JSON record or null if absent. Access errors fail the Future.
  Future<String?> read();

  /// Replaces the record on success and preserves the prior record on failure.
  Future<void> write(String value);
}
