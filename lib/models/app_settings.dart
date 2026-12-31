import 'dart:ui' show Locale;

import 'package:material_ui/material_ui.dart' show ThemeMode;

/// Immutable global preferences, independent of any Kanboard connection.
class AppSettings {
  /// Defaults to following the device for both preferences.
  const AppSettings({this.localeOverride, this.themeMode = ThemeMode.system});

  /// Explicit language choice, or null to follow the device.
  final Locale? localeOverride;

  /// Preferred brightness mode, including the system selection.
  final ThemeMode themeMode;
}
