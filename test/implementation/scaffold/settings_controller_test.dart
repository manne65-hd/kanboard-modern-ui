import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:kanboard_modern_ui/controllers/settings_controller.dart';
import 'package:kanboard_modern_ui/services/settings_storage_service.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

class _RecordingStore implements SettingsStorageService {
  final writes = <String>[];

  @override
  Future<String?> read() async => writes.lastOrNull;

  @override
  Future<void> write(String value) async => writes.add(value);
}

void main() {
  test(
    'a listener update joins the queue behind already submitted changes',
    () async {
      const de = Locale('de');
      final store = _RecordingStore();
      final controller = SettingsController(
        storage: store,
        supportedLocales: const [de],
      );
      addTearDown(controller.dispose);
      await controller.load();

      Future<void>? reset;
      controller.addListener(() {
        reset ??= controller.setLocaleOverride(null);
      });
      final language = controller.setLocaleOverride(de);
      final theme = controller.setThemeMode(ThemeMode.dark);
      await Future.wait([language, theme]);
      await reset!;

      expect(store.writes.map(jsonDecode), [
        {'schemaVersion': 1, 'language': 'de', 'theme': 'system'},
        {'schemaVersion': 1, 'language': 'de', 'theme': 'dark'},
        {'schemaVersion': 1, 'language': null, 'theme': 'dark'},
      ]);
    },
  );
}
