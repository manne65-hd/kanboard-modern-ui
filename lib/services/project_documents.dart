import 'dart:ui' show Locale;

import 'package:flutter/services.dart';

/// Project documents available on the main branch.
enum ProjectDocument {
  /// Introduction and project scope.
  readme,

  /// Current development milestones.
  roadmap;

  /// Opens the matching translation using Android's default link handler.
  Future<bool> open(Locale locale) async {
    const channel = MethodChannel('kb_mui/documents');
    final suffix = locale.languageCode == 'de' ? '.de' : '';
    try {
      return await channel.invokeMethod<bool>(
            'open',
            '${name.toUpperCase()}$suffix.md',
          ) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
