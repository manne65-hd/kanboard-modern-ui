import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../models/app_settings.dart';
import '../services/settings_storage_service.dart';

/// Failures while accessing global preferences.
enum SettingsFailure {
  /// The record could not be read.
  read,

  /// The new record could not be saved.
  write,

  /// A newer application wrote a schema this version cannot replace.
  newerSchema,
}

/// Reports a settings failure without exposing the underlying record.
class SettingsException implements Exception {
  const SettingsException._(this.failure);

  /// The reason the operation failed.
  final SettingsFailure failure;
}

enum _WriteAccess { requiresLoad, allowed, newerSchema }

/// Serializes access to the global preferences for one application instance.
class SettingsController extends ChangeNotifier {
  /// Captures the supported locales without accessing storage.
  SettingsController({
    required this._storage,
    required List<Locale> supportedLocales,
  }) : _locales = List.unmodifiable(supportedLocales);

  static const _schemaVersion = 1;
  final SettingsStorageService _storage;
  final List<Locale> _locales;
  Future<void> _tail = Future<void>.value();
  _WriteAccess _access = _WriteAccess.requiresLoad;
  AppSettings _settings = const AppSettings();

  /// Last confirmed choices, or system defaults before the first load.
  AppSettings get settings => _settings;

  Future<void> _enqueue(Future<void> Function() operation) {
    final result = _tail.then((_) => operation());
    // Propagate failure to this caller only. Later calls must still run.
    _tail = result.catchError((Object _) {});
    return result;
  }

  /// Reads the record without repairing it or overwriting newer schemas.
  Future<void> load() => _enqueue(() async {
    final String? raw;
    try {
      raw = await _storage.read();
    } catch (_) {
      // A read error cannot revoke a previously detected schema lock.
      if (_access == _WriteAccess.allowed) _access = _WriteAccess.requiresLoad;
      throw const SettingsException._(SettingsFailure.read);
    }

    final record = _decode(raw);
    final version = record?['schemaVersion'];
    _access = version is int && version > _schemaVersion
        ? _WriteAccess.newerSchema
        : _WriteAccess.allowed;
    if (version is int && version == _schemaVersion) {
      _publish(
        AppSettings(
          localeOverride: _locales
              .where((locale) => locale.toLanguageTag() == record?['language'])
              .firstOrNull,
          themeMode:
              ThemeMode.values
                  .where((mode) => mode.name == record?['theme'])
                  .firstOrNull ??
              ThemeMode.system,
        ),
      );
    } else {
      _publish(const AppSettings());
    }
    if (_access == _WriteAccess.newerSchema) {
      throw const SettingsException._(SettingsFailure.newerSchema);
    }
  });

  static Map<String, dynamic>? _decode(String? raw) {
    if (raw == null) return null;
    try {
      final value = jsonDecode(raw);
      return value is Map<String, dynamic> ? value : null;
    } on FormatException {
      return null;
    }
  }

  /// Selects a supported locale, or null to follow the device language.
  Future<void> setLocaleOverride(Locale? locale) => _change(() {
    if (locale != null && !_locales.contains(locale)) {
      throw ArgumentError('Unsupported locale');
    }
    return AppSettings(localeOverride: locale, themeMode: settings.themeMode);
  });

  /// Selects the brightness preference independently of language.
  Future<void> setThemeMode(ThemeMode themeMode) => _change(
    () => AppSettings(
      localeOverride: settings.localeOverride,
      themeMode: themeMode,
    ),
  );

  Future<void> _change(AppSettings Function() update) => _enqueue(() async {
    if (_access == _WriteAccess.newerSchema) {
      throw const SettingsException._(SettingsFailure.newerSchema);
    }
    if (_access == _WriteAccess.requiresLoad) {
      throw StateError('Load settings before making changes.');
    }
    final next = update();
    if (!_changed(next)) return;
    final record = jsonEncode({
      'schemaVersion': _schemaVersion,
      'language': next.localeOverride?.toLanguageTag(),
      'theme': next.themeMode.name,
    });
    try {
      await _storage.write(record);
    } catch (_) {
      throw const SettingsException._(SettingsFailure.write);
    }
    _publish(next);
  });

  bool _changed(AppSettings next) =>
      next.localeOverride != settings.localeOverride ||
      next.themeMode != settings.themeMode;

  void _publish(AppSettings next) {
    if (!_changed(next)) return;
    _settings = next;
    notifyListeners();
  }
}
