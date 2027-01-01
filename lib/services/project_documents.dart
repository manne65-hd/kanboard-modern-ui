import 'dart:ui' show Locale;

import 'package:flutter/services.dart';

/// Approved public destinations for project and license links.
enum ProjectDocument {
  /// Introduction and project scope.
  readme,

  /// Current development milestones.
  roadmap,

  /// Pre-release privacy draft.
  privacy,

  /// Official Kanboard website.
  website,

  /// Upstream Kanboard repository.
  upstream,

  /// Developer profile.
  developer,

  /// Client repository.
  source,

  /// Public issue tracker.
  issues,

  /// Official text of the Apache License, Version 2.0.
  apacheLicense;

  /// Opens the matching translation using Android's default link handler.
  Future<bool> open(Locale locale) async {
    const channel = MethodChannel('kb_mui/documents');
    final suffix = locale.languageCode == 'de' ? '.de' : '';
    final target = switch (this) {
      readme || roadmap || privacy => '${name.toUpperCase()}$suffix.md',
      _ => name,
    };
    try {
      return await channel.invokeMethod<bool>('open', target) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
