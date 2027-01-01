import 'package:flutter/widgets.dart';

import 'app.dart';
import 'services/settings_storage_service.dart';

/// Starts Kanboard Modern-UI.
void main({SettingsStorageService? storage}) =>
    runApp(KanboardApp(storage: storage));
