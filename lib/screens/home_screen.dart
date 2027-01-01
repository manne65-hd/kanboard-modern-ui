import 'package:material_ui/material_ui.dart';

import '../controllers/settings_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../services/project_documents.dart';
import '../widgets/language_menu.dart';
import '../widgets/theme_menu.dart';

/// Temporary introduction while the app foundations are under development.
class HomeScreen extends StatelessWidget {
  /// Displays the project overview and global settings.
  const HomeScreen({
    super.key,
    required this.settings,
    required this.failure,
    required this.onRetry,
    required this.onLanguage,
    required this.onTheme,
  });

  /// Confirmed global preferences.
  final AppSettings settings;

  /// Most recent settings error, if any.
  final SettingsFailure? failure;

  /// Attempts to reload preferences.
  final VoidCallback? onRetry;

  /// Saves the selected language when editing is available.
  final ValueChanged<Locale?>? onLanguage;

  /// Saves the selected theme when editing is available.
  final ValueChanged<ThemeMode>? onTheme;

  Future<void> _open(BuildContext context, ProjectDocument document) async {
    final opened = await document.open(Localizations.localeOf(context));
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).linkError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locked =
        failure == SettingsFailure.read ||
        failure == SettingsFailure.newerSchema;
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            onPressed: Scaffold.of(context).openDrawer,
            icon: const ExcludeSemantics(
              child: Text('☰', style: TextStyle(fontSize: 24)),
            ),
          ),
        ),
        title: const Text(
          'Kanboard Modern-UI',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            children: [
              LanguageMenu(
                selected: settings.localeOverride,
                onSelect: locked ? null : onLanguage,
              ),
              ThemeMenu(
                selected: settings.themeMode,
                onSelect: locked ? null : onTheme,
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (failure case final error?)
                    Card.filled(
                      color: colors.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                switch (error) {
                                  SettingsFailure.read => strings.readError,
                                  SettingsFailure.newerSchema =>
                                    strings.schemaError,
                                  SettingsFailure.write => strings.writeError,
                                },
                                style: TextStyle(
                                  color: colors.onErrorContainer,
                                ),
                              ),
                            ),
                            if (locked)
                              TextButton(
                                onPressed: onRetry,
                                child: Text(strings.retry),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
                      width: 88,
                      height: 88,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    strings.welcome,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(strings.intro, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 12),
                  Text(
                    strings.preview,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => _open(context, ProjectDocument.readme),
                    child: Text(strings.readme),
                  ),
                  const SizedBox(height: 24),
                  Card.filled(
                    margin: EdgeInsets.zero,
                    color: colors.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.milestone,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(strings.progress),
                          TextButton(
                            onPressed: () =>
                                _open(context, ProjectDocument.roadmap),
                            child: Text(strings.roadmap),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
