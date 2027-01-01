import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import 'setting_menu.dart';

/// Opens the theme picker from the navigation drawer.
class ThemeMenu extends StatelessWidget {
  /// Shows the saved mode, including the option to follow the device.
  const ThemeMenu({super.key, required this.selected, required this.onSelect});

  /// The confirmed preference, independent of the current brightness.
  final ThemeMode selected;

  /// Applies a choice, or disables editing while storage is unavailable.
  final ValueChanged<ThemeMode>? onSelect;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SettingMenu<ThemeMode>(
      title: strings.theme,
      symbol: '🎨',
      selected: selected,
      onSelect: onSelect,
      options: {
        ThemeMode.system: (symbol: '📱', label: strings.systemDefault),
        ThemeMode.light: (symbol: '☀️', label: strings.lightTheme),
        ThemeMode.dark: (symbol: '🌙', label: strings.darkTheme),
      },
    );
  }
}
