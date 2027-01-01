import 'package:flutter/services.dart';

/// Reads the installed package rather than guessing from source metadata.
abstract final class AppInfoService {
  /// Returns null if the platform cannot supply both version fields.
  static Future<({String version, int build})?> installedVersion() async {
    const channel = MethodChannel('kb_mui/documents');
    try {
      final info = await channel.invokeMethod<Object?>('version');
      if (info case {'version': String version, 'build': int build}) {
        if (version.isNotEmpty) return (version: version, build: build);
      }
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
    return null;
  }
}
