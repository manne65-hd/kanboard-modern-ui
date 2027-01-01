import 'package:material_ui/material_ui.dart';

import 'controllers/settings_controller.dart';
import 'l10n/generated/app_localizations.dart';
import 'screens/home_screen.dart';
import 'services/settings_storage_service.dart';
import 'services/shared_preferences_settings_storage_service.dart';

/// The Material 3 application shell for Kanboard Modern-UI.
class KanboardApp extends StatefulWidget {
  /// Uses Android preferences unless a storage service is supplied at startup.
  const KanboardApp({super.key, this.storage});

  /// Optional storage for this application instance.
  final SettingsStorageService? storage;

  @override
  State<KanboardApp> createState() => _KanboardAppState();
}

class _KanboardAppState extends State<KanboardApp> {
  late final _controller = SettingsController(
    storage: widget.storage ?? SharedPreferencesSettingsStorageService(),
    supportedLocales: AppLocalizations.supportedLocales,
  );
  late Future<void> _pending;
  bool _ready = false;
  bool _busy = false;
  SettingsFailure? _failure;

  @override
  void initState() {
    super.initState();
    _pending = _apply(_controller.load());
  }

  Future<void> _apply(Future<void> operation) async {
    _busy = true;
    SettingsFailure? failure;
    try {
      await operation;
    } on SettingsException catch (error) {
      failure = error.failure;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _ready = true;
      _failure = failure;
    });
  }

  @override
  void dispose() {
    // Let the controller finish notifying listeners before disposal.
    _pending.whenComplete(_controller.dispose);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) => MaterialApp(
        title: 'Kanboard Modern-UI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xff245cc2)),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: _controller.settings.localeOverride,
        home: HomeScreen(
          selected: _controller.settings.localeOverride,
          failure: _failure,
          onRetry: () {
            if (_busy) return;
            setState(() {
              _pending = _apply(_controller.load());
            });
          },
          onSelect: _busy
              ? null
              : (locale) {
                  if (_busy) return;
                  setState(() {
                    _pending = _apply(_controller.setLocaleOverride(locale));
                  });
                },
        ),
      ),
    );
  }
}
