import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import 'setting_menu.dart';

/// Opens the language picker from the navigation drawer.
class LanguageMenu extends StatelessWidget {
  /// A null selection follows device preferences.
  const LanguageMenu({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  /// The saved override, independent of the currently resolved locale.
  final Locale? selected;

  /// Applies a choice, or disables editing while storage is unavailable.
  final ValueChanged<Locale?>? onSelect;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final languages = {
      for (final locale in AppLocalizations.supportedLocales)
        locale: lookupAppLocalizations(locale),
    };
    final options = languages.keys.toList()
      ..sort(
        (a, b) =>
            languages[a]!.languageName.compareTo(languages[b]!.languageName),
      );
    return SettingMenu<Locale?>(
      title: strings.language,
      symbol: '🌐',
      selected: selected,
      onSelect: onSelect,
      options: {
        null: (symbol: '📱', label: strings.systemDefault),
        for (final locale in options)
          locale: (
            symbol: languages[locale]!.flag,
            label: languages[locale]!.languageName,
          ),
      },
    );
  }
}
