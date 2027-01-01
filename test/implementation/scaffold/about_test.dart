import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanboard_modern_ui/core/theme/app_theme.dart';
import 'package:kanboard_modern_ui/l10n/generated/app_localizations.dart';
import 'package:kanboard_modern_ui/models/app_settings.dart';
import 'package:kanboard_modern_ui/screens/about_screen.dart';
import 'package:kanboard_modern_ui/screens/license_text_screen.dart';
import 'package:kanboard_modern_ui/screens/licenses_screen.dart';
import 'package:kanboard_modern_ui/services/app_info_service.dart';
import 'package:kanboard_modern_ui/widgets/app_drawer.dart';
import 'package:kanboard_modern_ui/widgets/kanboard_acknowledgement.dart';
import 'package:material_ui/material_ui.dart';

// Keep decoding of large ICU/JPEG fixtures within the widget test clock.
class _Notices extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

const _channel = MethodChannel('kb_mui/documents');

Future<void> _tap(WidgetTester tester, String text) async {
  final target = find.text(text);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _start(WidgetTester tester, Locale locale, ThemeMode mode) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      builder: (context, child) =>
          DefaultAssetBundle(bundle: _Notices(), child: child!),
      home: const Scaffold(
        drawer: AppDrawer(
          settings: AppSettings(),
          onLanguage: null,
          onTheme: null,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
  await tester.pumpAndSettle();
}

void _checkNavigationMark(String label, String symbol) {
  final control = find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (w) => w is ListTile || w is ButtonStyleButton,
    ),
  );
  expect(
    find.descendant(of: control, matching: find.text(symbol)),
    findsOneWidget,
  );
}

void main() {
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });
  for (final (locale, mode) in [
    (const Locale('de'), ThemeMode.dark),
    (const Locale('en'), ThemeMode.light),
  ]) {
    final strings = lookupAppLocalizations(locale);
    testWidgets('credits, installed version and links in $locale', (
      tester,
    ) async {
      final links = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (
        call,
      ) async {
        if (call.method == 'version') return {'version': '1.2.3', 'build': 42};
        expect(call.method, 'open');
        links.add(call.arguments as String);
        return true;
      });
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(360, 800));
      final device = tester.binding.platformDispatcher;
      device.textScaleFactorTestValue = 1.3;
      addTearDown(device.clearTextScaleFactorTestValue);
      await _start(tester, locale, mode);
      _checkNavigationMark(strings.aboutApp, '›');
      _checkNavigationMark(strings.openLicenses, '›');
      await _tap(tester, strings.aboutApp);
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.textContaining('Frédéric Guillot'), findsOneWidget);
      expect(find.text('👍'), findsOneWidget);
      _checkNavigationMark(strings.appLicense, '›');
      _checkNavigationMark(strings.openLicenses, '›');
      expect(find.text(strings.notStandalone), findsOneWidget);
      expect(find.text(strings.serverRequirement), findsOneWidget);
      expect(find.text(strings.communityCredit), findsOneWidget);
      expect(find.text(strings.credit), findsNothing);
      final positions = [
        strings.notHeading,
        strings.purposeHeading,
        strings.thanks,
      ].map((label) => tester.getTopLeft(find.text(label)).dy).toList();
      expect(positions, orderedEquals(positions.toList()..sort()));
      expect(
        tester.getTopLeft(find.text(strings.thanks)).dy,
        lessThan(tester.getTopLeft(find.text('Kanboard Modern-UI')).dy),
      );
      expect(find.text('Version 1.2.3 · Build 42'), findsOneWidget);
      for (final label in [
        strings.website,
        strings.upstream,
        'Manfred (Manne) Hoffmann',
        strings.sourceCode,
        strings.issues,
        strings.privacyDraft,
      ]) {
        _checkNavigationMark(label, '↗');
        await _tap(tester, label);
      }
      expect(links, [
        'website',
        'upstream',
        'developer',
        'source',
        'issues',
        locale.languageCode == 'de' ? 'PRIVACY.de.md' : 'PRIVACY.md',
      ]);
      await tester.binding.setSurfaceSize(const Size(800, 360));
      await tester.pumpAndSettle();
      await _tap(tester, strings.openLicenses);
      expect(find.byType(LicensesScreen), findsOneWidget);
      expect(find.text('👍'), findsOneWidget);
      for (final label in [
        strings.appLicense,
        strings.thirdParty,
        strings.unicode,
        'libjpeg-turbo',
        strings.libraries,
      ]) {
        _checkNavigationMark(label, '›');
      }
      for (final symbol in ['👍', '›', '↗']) {
        for (final element in find.text(symbol).evaluate()) {
          expect(
            element
                .findAncestorWidgetOfExactType<ExcludeSemantics>()
                ?.excluding,
            isTrue,
          );
        }
      }
      expect(find.text(strings.notHeading), findsNothing);
      expect(find.text(strings.purposeHeading), findsNothing);
      expect(find.text(strings.credit), findsOneWidget);
      expect(find.text(strings.independent), findsOneWidget);
      expect(find.byType(KanboardAcknowledgement), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(strings.thanks)).dy,
        lessThan(tester.getTopLeft(find.text(strings.appLicense)).dy),
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget);
    });
  }

  testWidgets(
    'offline notices and built-in license navigation work with locked settings',
    (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _channel,
        (call) async => null,
      );
      final strings = lookupAppLocalizations(const Locale('en'));
      await _start(tester, const Locale('en'), ThemeMode.light);
      await _tap(tester, strings.openLicenses);
      for (final (title, path) in [
        (strings.appLicense, 'LICENSE'),
        (strings.thirdParty, 'THIRD_PARTY_NOTICES.md'),
        (strings.unicode, 'licenses/unicode-icu.txt'),
        ('libjpeg-turbo', 'licenses/libjpeg-turbo.txt'),
      ]) {
        final text = await tester.runAsync(() => rootBundle.loadString(path));
        expect(text, isNotEmpty);
        await _tap(tester, title);
        expect(find.byType(LicenseTextScreen), findsOneWidget);
        if (path == 'THIRD_PARTY_NOTICES.md') {
          expect(
            find.text('Flutter and Dart', findRichText: true),
            findsOneWidget,
          );
          await _tap(tester, strings.noticeSource);
          expect(find.text(text!), findsOneWidget);
          await _tap(tester, strings.noticeFormatted);
          expect(find.text(text), findsNothing);
        } else {
          expect(find.text(text!.split('\n\n').first), findsWidgets);
        }
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text(strings.libraries));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.libraries));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LicensePage), findsOneWidget);
      expect(
        tester.widget<LicensePage>(find.byType(LicensePage)).applicationVersion,
        strings.versionUnavailable,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(LicensesScreen), findsOneWidget);
    },
  );

  testWidgets(
    'missing or incomplete package metadata never creates a fictitious version',
    (tester) async {
      for (final result in [
        null,
        {'version': '1.0'},
        {'version': '', 'build': 1},
      ]) {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          _channel,
          (call) async => result,
        );
        expect(await AppInfoService.installedVersion(), isNull);
      }
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _channel,
        (call) async => throw PlatformException(code: 'unavailable'),
      );
      expect(await AppInfoService.installedVersion(), isNull);
    },
  );
}
