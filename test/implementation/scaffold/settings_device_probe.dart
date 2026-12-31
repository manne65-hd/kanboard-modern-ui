import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:kanboard_modern_ui/controllers/settings_controller.dart';
import 'package:kanboard_modern_ui/services/shared_preferences_settings_storage_service.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

/// Runs one stage per Android process in the isolated debug package.
Future<void> runSettingsProbe() async {
  WidgetsFlutterBinding.ensureInitialized();
  String result;
  try {
    result = await _advance();
  } catch (_) {
    result = 'FAIL';
  }
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Text('KB-MUI settings probe: $result')),
    ),
  );
}

Future<String> _advance() async {
  const de = Locale('de');
  const en = Locale('en');
  final storage = SharedPreferencesSettingsStorageService();
  final controller = SettingsController(
    storage: storage,
    supportedLocales: const [de, en],
  );
  try {
    final raw = await storage.read();
    await controller.load();
    final current = controller.settings;
    if (raw == null) {
      if (current.localeOverride != null ||
          current.themeMode != ThemeMode.system) {
        return 'FAIL';
      }
      await controller.setLocaleOverride(de);
      await controller.setThemeMode(ThemeMode.dark);
      return '1/4 - Defaults loaded. Saved German and dark.';
    }
    final record = jsonDecode(raw) as Map<String, dynamic>;
    if (record.length != 3 ||
        record['schemaVersion'] is! int ||
        record['schemaVersion'] != 1 ||
        !record.containsKey('language') ||
        record['language'] != current.localeOverride?.toLanguageTag() ||
        record['theme'] != current.themeMode.name) {
      return 'FAIL';
    }
    if (current.localeOverride == de && current.themeMode == ThemeMode.dark) {
      await controller.setLocaleOverride(en);
      return '2/4 - German and dark restored. Saved English.';
    }
    if (current.localeOverride == en && current.themeMode == ThemeMode.dark) {
      await controller.setLocaleOverride(null);
      await controller.setThemeMode(ThemeMode.system);
      return '3/4 - English and dark restored. Saved system defaults.';
    }
    if (current.localeOverride == null &&
        current.themeMode == ThemeMode.system) {
      return '4/4 - System defaults restored.';
    }
    return 'FAIL';
  } finally {
    controller.dispose();
  }
}
