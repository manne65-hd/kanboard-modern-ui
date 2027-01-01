import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';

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
    return ListTile(
      enabled: onSelect != null,
      leading: const ExcludeSemantics(child: Text('🌐')),
      title: Text(strings.language),
      subtitle: Text(
        selected == null
            ? strings.systemDefault
            : lookupAppLocalizations(selected!).languageName,
      ),
      onTap: onSelect == null
          ? null
          : () {
              Scaffold.of(context).closeDrawer();
              showDialog<void>(
                context: context,
                builder: (context) => _dialog(context),
              );
            },
    );
  }

  Widget _dialog(BuildContext context) {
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
    return SimpleDialog(
      title: Text(strings.language),
      children: [
        for (final locale in <Locale?>[null, ...options])
          ListTile(
            leading: ExcludeSemantics(
              child: Text(languages[locale]?.flag ?? '📱'),
            ),
            title: Text(
              languages[locale]?.languageName ?? strings.systemDefault,
            ),
            selected: selected == locale,
            trailing: selected == locale
                ? const ExcludeSemantics(child: Text('✓'))
                : null,
            onTap: () {
              Navigator.of(context).pop();
              if (locale != selected) onSelect!(locale);
            },
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
        ),
      ],
    );
  }
}
