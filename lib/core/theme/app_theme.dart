import 'package:material_ui/material_ui.dart';

/// Shared Material 3 themes for the application shell.
abstract final class AppTheme {
  /// Light surfaces with the app's blue accent.
  static final light = _build(Brightness.light, const Color(0xfff1f5f9));

  /// Dark slate surfaces with a lighter accent for contrast.
  static final dark = _build(Brightness.dark, const Color(0xff0f172a));

  static ThemeData _build(Brightness brightness, Color surface) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xff245cc2),
      brightness: brightness,
      surface: surface,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: surface,
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (context) => const ExcludeSemantics(
          child: Text('←', style: TextStyle(fontSize: 24)),
        ),
        closeButtonIconBuilder: (context) => const ExcludeSemantics(
          child: Text('×', style: TextStyle(fontSize: 24)),
        ),
      ),
    );
  }
}
