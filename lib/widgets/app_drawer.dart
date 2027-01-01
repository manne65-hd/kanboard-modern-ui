import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../screens/about_screen.dart';
import '../screens/licenses_screen.dart';
import 'language_menu.dart';
import 'navigation_mark.dart';
import 'theme_menu.dart';

/// Global settings and project information, available before connecting.
class AppDrawer extends StatelessWidget {
  /// Information pages remain available even if settings are locked.
  const AppDrawer({
    super.key,
    required this.settings,
    required this.onLanguage,
    required this.onTheme,
  });

  /// Last confirmed preferences.
  final AppSettings settings;

  /// Applies a language choice when storage is writable.
  final ValueChanged<Locale?>? onLanguage;

  /// Applies a theme choice when storage is writable.
  final ValueChanged<ThemeMode>? onTheme;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            LanguageMenu(
              selected: settings.localeOverride,
              onSelect: onLanguage,
            ),
            ThemeMenu(selected: settings.themeMode, onSelect: onTheme),
            const Divider(),
            for (final (symbol, title, page) in [
              ('ℹ️', strings.aboutApp, const AboutScreen()),
              ('📜', strings.openLicenses, const LicensesScreen()),
            ])
              ListTile(
                leading: ExcludeSemantics(child: Text(symbol)),
                title: Text(title),
                trailing: const NavigationMark.internal(),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => page));
                },
              ),
          ],
        ),
      ),
    );
  }
}
