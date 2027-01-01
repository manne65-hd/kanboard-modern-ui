import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanboard_modern_ui/app.dart';
import 'package:kanboard_modern_ui/l10n/generated/app_localizations.dart';
import 'package:kanboard_modern_ui/main.dart' as app;
import 'package:kanboard_modern_ui/services/settings_storage_service.dart';
import 'package:material_ui/material_ui.dart';

class _Store implements SettingsStorageService {
  String? record;
  bool failRead = false;
  bool failWrite = false;

  @override
  Future<String?> read() async {
    if (failRead) throw StateError('read');
    return record;
  }

  @override
  Future<void> write(String value) async {
    if (failWrite) throw StateError('write');
    record = value;
  }
}

void main() {
  const de = Locale('de');
  const en = Locale('en');
  final german = lookupAppLocalizations(de);
  final english = lookupAppLocalizations(en);
  late _Store store;
  setUp(() => store = _Store());

  Future<void> start(
    WidgetTester tester, [
    List<Locale> locales = const [en],
  ]) async {
    final device = tester.binding.platformDispatcher;
    addTearDown(device.clearLocalesTestValue);
    device.localesTestValue = locales;
    await tester.pumpWidget(KanboardApp(storage: store));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> picker(WidgetTester tester, AppLocalizations strings) async {
    await tap(tester, '☰');
    await tap(tester, strings.language);
    expect(find.byType(SimpleDialog), findsOneWidget);
    final labels = [strings.systemDefault, 'Deutsch', 'English'];
    final positions = labels
        .map((label) => tester.getTopLeft(find.text(label)).dy)
        .toList();
    expect(positions, orderedEquals(positions.toList()..sort()));
    for (final emoji in ['📱', '🇩🇪', '🇬🇧']) {
      expect(
        find.ancestor(
          of: find.text(emoji),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
    }
  }

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold))).brightness;

  Future<void> themePicker(
    WidgetTester tester,
    AppLocalizations strings,
    String current,
  ) async {
    await tap(tester, '☰');
    expect(find.text('🎨'), findsOneWidget);
    await tap(tester, strings.theme);
    final choices = tester.widgetList<ListTile>(find.byType(ListTile));
    expect(choices.map((tile) => (tile.title as Text).data), [
      strings.systemDefault,
      strings.lightTheme,
      strings.darkTheme,
    ]);
    expect(
      (choices.singleWhere((tile) => tile.selected).title as Text).data,
      current,
    );
    expect(find.text('✓'), findsOneWidget);
  }

  testWidgets(
    'system brightness changes never overwrite the automatic choice',
    (tester) async {
      final device = tester.binding.platformDispatcher;
      addTearDown(device.clearPlatformBrightnessTestValue);
      device.platformBrightnessTestValue = Brightness.dark;
      await start(tester);
      expect(brightness(tester), Brightness.dark);
      device.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(brightness(tester), Brightness.light);
      expect(store.record, isNull);
      await themePicker(tester, english, english.systemDefault);
      await tap(tester, english.cancel);
      expect(store.record, isNull);
    },
  );

  testWidgets(
    'overrides survive restarts independently of language and device',
    (tester) async {
      final device = tester.binding.platformDispatcher;
      addTearDown(device.clearPlatformBrightnessTestValue);
      device.platformBrightnessTestValue = Brightness.light;
      store.record = '{"schemaVersion":1,"language":"de","theme":"system"}';
      await start(tester);
      await themePicker(tester, german, 'Systemstandard');
      await tap(tester, 'Dunkel');
      expect(brightness(tester), Brightness.dark);
      expect(jsonDecode(store.record!)['language'], 'de');
      await tester.pumpWidget(const SizedBox());
      await start(tester);
      expect(brightness(tester), Brightness.dark);
      await picker(tester, german);
      await tap(tester, 'English');
      expect(brightness(tester), Brightness.dark);
      await themePicker(tester, english, 'Dark');
      await tap(tester, 'Light');
      device.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(brightness(tester), Brightness.light);
      await tester.pumpWidget(const SizedBox());
      await start(tester);
      expect(brightness(tester), Brightness.light);
      await themePicker(tester, english, 'Light');
      await tap(tester, 'System default');
      expect(brightness(tester), Brightness.dark);
      expect(jsonDecode(store.record!)['theme'], 'system');
      expect(jsonDecode(store.record!)['language'], 'en');
    },
  );

  testWidgets(
    'a failed theme write keeps the confirmed mode and allows retry',
    (tester) async {
      store.record = '{"schemaVersion":1,"theme":"dark"}';
      store.failWrite = true;
      await start(tester);
      await themePicker(tester, english, 'Dark');
      await tap(tester, 'Light');
      expect(find.text(english.writeError), findsOneWidget);
      expect(brightness(tester), Brightness.dark);
      store.failWrite = false;
      await themePicker(tester, english, 'Dark');
      await tap(tester, 'Light');
      expect(brightness(tester), Brightness.light);
      expect(find.text(english.writeError), findsNothing);
    },
  );

  testWidgets('large German text stays operable in portrait and landscape', (
    tester,
  ) async {
    final device = tester.binding.platformDispatcher;
    addTearDown(device.clearTextScaleFactorTestValue);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    device.textScaleFactorTestValue = 2;
    await tester.binding.setSurfaceSize(const Size(360, 800));
    await start(tester, [de]);
    await themePicker(tester, german, 'Systemstandard');
    await tap(tester, 'Dunkel');
    await tester.binding.setSurfaceSize(const Size(800, 360));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(german.roadmap));
    await tester.pumpAndSettle();
    expect(find.text(german.roadmap).hitTestable(), findsOneWidget);
    await themePicker(tester, german, 'Dunkel');
    await tap(tester, 'Hell');
    expect(brightness(tester), Brightness.light);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets(
      'theme picker has accessible Android targets in ${mode.name} mode',
      (tester) async {
        store.record = '{"schemaVersion":1,"theme":"${mode.name}"}';
        await start(tester);
        await themePicker(
          tester,
          english,
          mode == ThemeMode.dark ? 'Dark' : 'Light',
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await tap(tester, english.cancel);
      },
      semanticsEnabled: true,
    );
  }

  testWidgets('the entry point starts the application shell', (tester) async {
    app.main(storage: store);
    await tester.pumpAndSettle();
    expect(find.byType(KanboardApp), findsOneWidget);
    expect(find.text('Kanboard Modern-UI'), findsOneWidget);
  });

  testWidgets('Material 3 overview scrolls after rotation', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(360, 800));
    await start(tester, [de]);
    final name = find.text('Kanboard Modern-UI');
    expect(Theme.of(tester.element(name)).useMaterial3, isTrue);
    await tester.binding.setSurfaceSize(const Size(800, 360));
    await tester.pumpAndSettle();
    expect(name, findsOneWidget);
    await tester.ensureVisible(find.text(german.roadmap));
    await tester.pumpAndSettle();
    expect(find.text(german.roadmap).hitTestable(), findsOneWidget);
    await picker(tester, german);
    await tap(tester, german.cancel);
    expect(store.record, isNull);
  });

  testWidgets(
    'system follows ordered preferences, region and English fallback',
    (tester) async {
      await start(tester, [const Locale('fr'), const Locale('de', 'AT')]);
      expect(find.text(german.welcome), findsOneWidget);
      tester.binding.platformDispatcher.localesTestValue = [const Locale('ja')];
      await tester.pumpAndSettle();
      expect(find.text(english.welcome), findsOneWidget);
      expect(store.record, isNull);
    },
  );

  testWidgets(
    'override survives restart, preserves theme and can return to automatic',
    (tester) async {
      store.record = '{"schemaVersion":1,"theme":"dark"}';
      await start(tester);
      await picker(tester, english);
      await tap(tester, 'Deutsch');
      expect(find.text(german.welcome), findsOneWidget);
      expect(jsonDecode(store.record!)['theme'], 'dark');
      await tester.pumpWidget(const SizedBox());
      await start(tester);
      expect(find.text(german.welcome), findsOneWidget);
      await picker(tester, german);
      await tap(tester, 'English');
      tester.binding.platformDispatcher.localesTestValue = [de];
      await tester.pumpAndSettle();
      expect(find.text(english.welcome), findsOneWidget);
      await picker(tester, english);
      await tap(tester, english.systemDefault);
      expect(find.text(german.welcome), findsOneWidget);
      expect(jsonDecode(store.record!)['language'], isNull);
    },
  );

  testWidgets('failed reads can be retried and newer records stay protected', (
    tester,
  ) async {
    store.failRead = true;
    await start(tester);
    expect(find.text(english.readError), findsOneWidget);
    store.failRead = false;
    store.record = '{"schemaVersion":2}';
    await tap(tester, english.retry);
    expect(find.text(english.schemaError), findsOneWidget);
    await tap(tester, '☰');
    final controls = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .where((tile) => tile.subtitle != null);
    expect(controls, hasLength(2));
    expect(controls.every((tile) => !tile.enabled), isTrue);
  });

  testWidgets('failed writes retain the last confirmed language', (
    tester,
  ) async {
    store.failWrite = true;
    await start(tester);
    await picker(tester, english);
    await tap(tester, 'Deutsch');
    expect(find.text(english.writeError), findsOneWidget);
    expect(find.text(english.welcome), findsOneWidget);
    expect(store.record, isNull);
  });

  for (final strings in [german, english]) {
    testWidgets('opens localized project documents in ${strings.localeName}', (
      tester,
    ) async {
      final files = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('kb_mui/documents'),
        (call) async {
          expect(call.method, 'open');
          files.add(call.arguments as String);
          return files.length == 1;
        },
      );
      await start(tester, [Locale(strings.localeName)]);
      await tap(tester, strings.readme);
      await tap(tester, strings.roadmap);
      final suffix = strings == german ? '.de' : '';
      expect(files, ['README$suffix.md', 'ROADMAP$suffix.md']);
      expect(find.text(strings.linkError), findsOneWidget);
    });
  }
}
