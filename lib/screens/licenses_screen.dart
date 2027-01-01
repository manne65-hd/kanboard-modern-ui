import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/app_info_service.dart';
import '../widgets/information_page.dart';
import '../widgets/navigation_mark.dart';
import 'license_text_screen.dart';

/// Links the bundled original notices and Flutter's package registry.
class LicensesScreen extends StatelessWidget {
  /// Displays the license overview in the current locale.
  const LicensesScreen({super.key});

  Future<void> _showPackages(BuildContext context) async {
    final info = await AppInfoService.installedVersion();
    if (!context.mounted) return;
    final strings = AppLocalizations.of(context);
    showLicensePage(
      context: context,
      applicationName: 'Kanboard Modern-UI',
      applicationVersion: info == null
          ? strings.versionUnavailable
          : strings.versionLabel(info.version, info.build),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return InformationPage(
      title: strings.openLicenses,
      children: [
        Text(strings.originalTerms),
        const SizedBox(height: 12),
        for (final (title, asset) in [
          (strings.appLicense, 'LICENSE'),
          (strings.thirdParty, 'THIRD_PARTY_NOTICES.md'),
          (strings.unicode, 'licenses/unicode-icu.txt'),
          ('libjpeg-turbo', 'licenses/libjpeg-turbo.txt'),
        ])
          ListTile(
            title: Text(title),
            trailing: const NavigationMark.internal(),
            onTap: () => LicenseTextScreen.open(context, title, asset),
          ),
        const Divider(),
        FilledButton.tonal(
          onPressed: () => _showPackages(context),
          child: const NavigationMark.internal().beside(strings.libraries),
        ),
      ],
    );
  }
}
