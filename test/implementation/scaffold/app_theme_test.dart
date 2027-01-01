import 'package:flutter_test/flutter_test.dart';
import 'package:kanboard_modern_ui/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (theme, brightness, background) in [
    (AppTheme.light, Brightness.light, const Color(0xfff1f5f9)),
    (AppTheme.dark, Brightness.dark, const Color(0xff0f172a)),
  ]) {
    test('$brightness uses Material 3 and readable color pairs', () {
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, brightness);
      expect(theme.scaffoldBackgroundColor, background);
      final colors = theme.colorScheme;
      for (final (foreground, surface) in [
        (colors.onSurface, background),
        (colors.onSurfaceVariant, background),
        (colors.primary, background),
        (colors.primary, colors.surfaceContainerHigh),
        (colors.onPrimary, colors.primary),
        (colors.onSurface, colors.secondaryContainer),
        (colors.primary, colors.secondaryContainer),
        (colors.onErrorContainer, colors.errorContainer),
        (colors.primary, colors.errorContainer),
      ]) {
        final levels = [
          foreground.computeLuminance(),
          surface.computeLuminance(),
        ]..sort();
        expect(
          (levels.last + 0.05) / (levels.first + 0.05),
          greaterThanOrEqualTo(4.5),
          reason: '$foreground on $surface',
        );
      }
    });
  }
}
