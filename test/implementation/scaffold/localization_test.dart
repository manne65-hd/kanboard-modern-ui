import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanboard_modern_ui/l10n/generated/app_localizations.dart';

void main() {
  test(
    'English is the fallback and every translation contains all messages',
    () {
      final locales = AppLocalizations.supportedLocales;
      expect(locales.first.toLanguageTag(), 'en');
      expect(locales.map((locale) => locale.toLanguageTag()), contains('de'));

      Map<String, dynamic> messages(String tag) {
        final file = File('lib/l10n/app_$tag.arb');
        final data =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        expect(data['@@locale'], tag);
        return data..removeWhere((key, _) => key.startsWith('@'));
      }

      final keys = messages('en').keys;
      for (final locale in locales) {
        final tag = locale.toLanguageTag().replaceAll('-', '_');
        final entries = messages(tag);
        expect(entries.keys, unorderedEquals(keys), reason: tag);
        for (final entry in entries.entries) {
          expect(
            (entry.value as String).trim(),
            isNotEmpty,
            reason: '$tag: ${entry.key}',
          );
        }
      }
    },
  );
}
