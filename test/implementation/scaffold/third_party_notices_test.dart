import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanboard_modern_ui/core/theme/app_theme.dart';
import 'package:kanboard_modern_ui/l10n/generated/app_localizations.dart';
import 'package:kanboard_modern_ui/widgets/third_party_notices.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const channel = MethodChannel('kb_mui/documents');
  final source = File('THIRD_PARTY_NOTICES.md').readAsStringSync();
  for (final (theme, locale) in [
    (AppTheme.light, const Locale('en')),
    (AppTheme.dark, const Locale('de')),
  ]) {
    testWidgets(
      'formatted notices in $locale preserve terms and restrict destinations',
      (tester) async {
        final calls = <String>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async {
            expect(call.method, 'open');
            calls.add(call.arguments as String);
            return true;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          ),
        );
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final device = tester.binding.platformDispatcher;
        device.textScaleFactorTestValue = 1.3;
        addTearDown(device.clearTextScaleFactorTestValue);
        await tester.binding.setSurfaceSize(const Size(360, 800));
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            theme: theme,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: ThirdPartyNotices(
                source:
                    '![fallback](https://example.invalid/a.png)\n\n![local](file:///example.png)\n\n$source',
                openLicense: (title, path) => calls.add(path),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(Image), findsNothing);
        expect(find.text('fallback'), findsOneWidget);
        expect(find.text('local'), findsOneWidget);
        expect(
          find.text(
            'Kanboard Modern-UI — Third-party notices',
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            source.substring(source.indexOf('Copyright 2008 Google Inc.')),
          ),
          findsOneWidget,
        );
        await tester.binding.setSurfaceSize(const Size(800, 360));
        await tester.pumpAndSettle();
        final follow = tester
            .widget<MarkdownBody>(find.byType(MarkdownBody))
            .onTapLink!;
        for (final url in [
          null,
          'file:///example',
          'https://kanboard.org/other',
          'https://example.invalid',
          '../LICENSE',
        ]) {
          follow('unknown', url, '');
        }
        expect(calls, isEmpty);
        final urls = RegExp(r'\]\(([^)]+)\)').allMatches(source);
        for (final url in urls) {
          follow('notice', url[1], '');
          await tester.pumpAndSettle();
        }
        expect(calls, [
          'website',
          'upstream',
          'licenses/libjpeg-turbo.txt',
          'licenses/unicode-icu.txt',
          'apacheLicense',
        ]);
      },
    );
  }
}
