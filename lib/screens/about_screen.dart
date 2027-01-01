import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/app_info_service.dart';
import '../services/project_documents.dart';
import '../widgets/information_page.dart';
import '../widgets/navigation_mark.dart';
import '../widgets/project_link.dart';
import 'license_text_screen.dart';
import 'licenses_screen.dart';

/// Project identity, installed version and public resources.
class AboutScreen extends StatefulWidget {
  /// Opens the project information page.
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _info = AppInfoService.installedVersion();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return InformationPage(
      title: strings.aboutApp,
      showIntroduction: true,
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
              width: 72,
              height: 72,
              excludeFromSemantics: true,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Kanboard Modern-UI',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        FutureBuilder(
          future: _info,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(height: 24);
            }
            final info = snapshot.data;
            return Text(
              info == null
                  ? strings.versionUnavailable
                  : strings.versionLabel(info.version, info.build),
              textAlign: TextAlign.center,
            );
          },
        ),
        const SizedBox(height: 16),
        ListTile(
          title: Text(strings.developer),
          trailing: const NavigationMark.external(),
          subtitle: const Text('Manfred (Manne) Hoffmann'),
          onTap: () => openProjectLink(context, ProjectDocument.developer),
        ),
        ListTile(
          title: Text(strings.appLicense),
          trailing: const NavigationMark.internal(),
          onTap: () =>
              LicenseTextScreen.open(context, strings.appLicense, 'LICENSE'),
        ),
        const Divider(),
        for (final (title, target) in [
          (strings.sourceCode, ProjectDocument.source),
          (strings.issues, ProjectDocument.issues),
          (strings.privacyDraft, ProjectDocument.privacy),
        ])
          ListTile(
            title: Text(title),
            trailing: const NavigationMark.external(),
            onTap: () => openProjectLink(context, target),
          ),
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const LicensesScreen()),
          ),
          child: const NavigationMark.internal().beside(strings.openLicenses),
        ),
      ],
    );
  }
}
