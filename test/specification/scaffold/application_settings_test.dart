import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:kanboard_modern_ui/controllers/settings_controller.dart';
import 'package:kanboard_modern_ui/models/app_settings.dart';
import 'package:kanboard_modern_ui/services/settings_storage_service.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

const de = Locale('de');
const en = Locale('en');
const br = Locale('pt', 'BR');
const hans = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
const unsupported = Locale('fr');
const system = ThemeMode.system;
const dark = ThemeMode.dark;
const light = ThemeMode.light;
const marker = 'synthetic-private-marker';
const saved = '{"theme":"dark", "language":"de", "schemaVersion":1}';
const newer = '{"schemaVersion":2,"language":"de","extra":"$marker"}';

typedef Choices = (Locale?, ThemeMode);
const defaults = (null, system);
Choices fields(AppSettings value) => (value.localeOverride, value.themeMode);

Matcher failure(SettingsFailure kind) => isA<SettingsException>()
    .having((e) => e.failure, 'failure', kind)
    .having((e) => e.toString(), 'reported error', isNot(contains(marker)));

// Pass the returned Future directly so a synchronous throw fails the test.
Future<void> rejects(Future<void> operation, Matcher error) =>
    expectLater(operation, throwsA(error));

class Gate {
  final started = Completer<void>();
  final release = Completer<void>();
}

class Store implements SettingsStorageService {
  String? record;
  int reads = 0;
  final writes = <String>[];
  final operations = <String>[];
  bool failRead = false;
  bool failWrite = false;
  Gate? nextGate;

  Future<void> wait(String kind) async {
    operations.add(kind);
    final gate = nextGate;
    nextGate = null;
    if (gate != null) {
      gate.started.complete();
      await gate.release.future;
    }
  }

  @override
  Future<String?> read() async {
    reads++;
    await wait('read');
    if (failRead) throw StateError(marker);
    return record;
  }

  @override
  Future<void> write(String value) async {
    writes.add(value);
    final shouldFail = failWrite;
    await wait('write');
    if (shouldFail) throw StateError(marker);
    record = value;
  }
}

void checkRecord(String? raw, String? language, String theme) {
  final data = jsonDecode(raw!) as Map<String, dynamic>;
  expect(data['schemaVersion'], isA<int>());
  expect(data, {'schemaVersion': 1, 'language': language, 'theme': theme});
}

void main() {
  late Store store;
  late SettingsController controller;
  late List<Choices> events;
  SettingsController create(List<Locale> locales) {
    final c = SettingsController(storage: store, supportedLocales: locales);
    addTearDown(c.dispose);
    return c;
  }

  void observe([List<Locale> locales = const [en, de, br, hans]]) {
    controller = create(locales);
    events = [];
    controller.addListener(() => events.add(fields(controller.settings)));
  }

  setUp(() {
    store = Store();
    observe();
  });

  Future<void> load(String? raw, Choices expected) async {
    final before = fields(controller.settings);
    final count = store.reads;
    final writes = store.writes.length;
    final index = events.length;
    store.record = raw;
    await controller.load();
    expect(fields(controller.settings), expected);
    expect(events.skip(index), [if (before != expected) expected]);
    expect(store.reads, count + 1);
    expect(store.writes, hasLength(writes));
    expect(store.record, raw);
  }

  Future<void> blocked(Matcher error) async {
    final count = store.operations.length;
    final before = fields(controller.settings);
    final index = events.length;
    await rejects(controller.setLocaleOverride(unsupported), error);
    await rejects(controller.setLocaleOverride(null), error);
    await rejects(controller.setThemeMode(system), error);
    await rejects(controller.setThemeMode(light), error);
    expect(store.operations, hasLength(count));
    expect(fields(controller.settings), before);
    expect(events, hasLength(index));
  }

  test('Model retains choices without controller validation', () {
    expect(fields(const AppSettings()), defaults);
    expect(
      fields(const AppSettings(localeOverride: unsupported, themeMode: light)),
      (unsupported, light),
    );
  });

  test('R1 R8 R15 construction and pre-load restrictions', () async {
    expect(fields(controller.settings), defaults);
    await blocked(isA<StateError>());
    expect(store.operations, isEmpty);
    await load(null, defaults);
    await controller.setThemeMode(light);
    checkRecord(store.record, null, 'light');
  });

  test('R2 R14 reload replaces both fields atomically and leaves old snapshots intact', () async {
    await load(saved, (de, dark));
    final prior = controller.settings;
    await load(saved, (de, dark));
    await load('{"schemaVersion":1,"language":"en","theme":"light"}', (
      en,
      light,
    ));
    await load(null, defaults);
    expect(fields(prior), (de, dark));
    expect(events, [(de, dark), (en, light), defaults]);
  });

  final invalid = <String, String?>{
    'absent': null,
    'broken': '{',
    'list': '[]',
    'null': 'null',
    'number': '1',
    'boolean': 'true',
    'string': '"de"',
    'missing version': '{"language":"de","theme":"dark"}',
    for (final token in [
      '0',
      '-1',
      '1.0',
      '2.0',
      '1e0',
      '"1"',
      '"2"',
      'true',
      'null',
      '[]',
      '{}',
      '9223372036854775808',
    ])
      'version $token':
          '{"schemaVersion":$token,"language":"de","theme":"dark"}',
  };
  for (final entry in invalid.entries) {
    test('R2 R3 R11 R14 recover from ${entry.key} without repair', () async {
      if (entry.key == 'version 9223372036854775808') {
        expect(jsonDecode(entry.value!)['schemaVersion'], isA<double>());
      }
      await load(saved, (de, dark));
      await load(entry.value, defaults);
      await controller.setThemeMode(system);
      await controller.setLocaleOverride(null);
      expect(store.writes, isEmpty);
      expect(events, [(de, dark), defaults]);
      await controller.setThemeMode(light);
      checkRecord(store.writes.single, null, 'light');
    });
  }

  for (final tag in [
    null,
    1,
    false,
    [],
    {},
    '',
    'DE',
    ' de',
    'de ',
    'de-DE',
    'pt',
    'pt-br',
    'pt_BR',
    'zh',
    'zh-hans',
    'fr',
  ]) {
    test('R4 R5 language [$tag] falls back independently', () async {
      await load(saved, (de, dark));
      await load(
        jsonEncode({'schemaVersion': 1, 'language': tag, 'theme': 'light'}),
        (null, light),
      );
    });
  }
  for (final theme in [
    null,
    1,
    true,
    [],
    {},
    '',
    'Dark',
    'light ',
    'unknown',
  ]) {
    test('R4 invalid theme [$theme] preserves language', () async {
      await load(saved, (de, dark));
      await load(
        jsonEncode({'schemaVersion': 1, 'language': 'pt-BR', 'theme': theme}),
        (br, system),
      );
    });
  }
  test('R4 R5 missing choices, explicit defaults and removed locale', () async {
    await load('{"schemaVersion":1,"language":"zh-Hans"}', (hans, system));
    await load('{"schemaVersion":1,"theme":"dark"}', (null, dark));
    await load('{"schemaVersion":1}', defaults);
    await load(saved, (de, dark));
    await load(
      '{"schemaVersion":1,"language":null,"theme":"system"}',
      defaults,
    );
    observe([en]);
    await load(saved, (null, dark));
  });
  for (final recovery in ['R3', 'R4']) {
    test(
      'R6 R7 R8 R14 R15 newer schema survives repeated read errors until $recovery',
      () async {
        await load(saved, (de, dark));
        store.record = newer;
        final locked = failure(SettingsFailure.newerSchema);
        for (var i = 0; i < 2; i++) {
          await rejects(controller.load(), locked);
          expect(fields(controller.settings), defaults);
          expect(events, [(de, dark), defaults]);
          await blocked(locked);
        }
        store.failRead = true;
        for (var i = 0; i < 2; i++) {
          await rejects(controller.load(), failure(SettingsFailure.read));
          await blocked(locked);
        }
        expect(store.reads, 5);
        expect(store.writes, isEmpty);
        expect(store.record, newer);
        expect(events, [(de, dark), defaults]);
        store.failRead = false;
        if (recovery == 'R3') {
          await load('{', defaults);
        } else {
          await load(saved, (de, dark));
        }
        await controller.setThemeMode(light);
        checkRecord(
          store.writes.single,
          recovery == 'R3' ? null : 'de',
          'light',
        );
      },
    );

    test(
      'R7 R8 R15 read failure retains confirmed choices until $recovery',
      () async {
        await load(saved, (de, dark));
        store.failRead = true;
        await rejects(controller.load(), failure(SettingsFailure.read));
        expect(store.reads, 2);
        expect(fields(controller.settings), (de, dark));
        expect(events, [(de, dark)]);
        await blocked(isA<StateError>());
        expect(store.writes, isEmpty);
        store.failRead = false;
        if (recovery == 'R3') {
          await load(null, defaults);
        } else {
          await load(saved, (de, dark));
        }
        await controller.setLocaleOverride(en);
        checkRecord(
          store.writes.single,
          'en',
          recovery == 'R3' ? 'system' : 'dark',
        );
      },
    );
  }

  test(
    'R6 R8 R14 R15 large positive int locks an unchanged default snapshot',
    () async {
      store.record = '{"schemaVersion":9223372036854775807}';
      final locked = failure(SettingsFailure.newerSchema);
      await rejects(controller.load(), locked);
      await blocked(locked);
      expect(store.operations, ['read']);
      expect(events, isEmpty);
      expect(fields(controller.settings), defaults);
    },
  );

  test(
    'R5 R9 R11 R15 supported locales are a snapshot with duplicates',
    () async {
      final list = [de, de, br];
      observe(list);
      list
        ..clear()
        ..add(unsupported);
      await load(saved, (de, dark));
      await controller.setLocaleOverride(Locale('de'));
      for (final locale in [
        unsupported,
        const Locale('pt'),
        const Locale('pt', 'PT'),
        const Locale('de', 'DE'),
      ]) {
        await rejects(
          controller.setLocaleOverride(locale),
          isA<ArgumentError>(),
        );
      }
      expect(store.writes, isEmpty);
      expect(fields(controller.settings), (de, dark));
      expect(events, [(de, dark)]);
      await controller.setLocaleOverride(Locale('pt', 'BR'));
      checkRecord(store.writes.single, 'pt-BR', 'dark');
    },
  );

  test(
    'R5 R9 R11 empty locale list permits system and independent theme changes',
    () async {
      observe([]);
      await load(saved, (null, dark));
      await rejects(controller.setLocaleOverride(de), isA<ArgumentError>());
      await controller.setLocaleOverride(null);
      expect(events, [(null, dark)]);
      await controller.setThemeMode(light);
      checkRecord(store.writes.single, null, 'light');
    },
  );

  test(
    'R4 R9 R10 R11 R14 exact records and fresh controllers after each change',
    () async {
      await load(
        '{"schemaVersion":1,"language":"en","theme":"light","extra":42}',
        (en, light),
      );
      await controller.setThemeMode(light);
      await controller.setLocaleOverride(en);
      expect(store.writes, isEmpty);
      expect(events, [(en, light)]);
      Future<void> change(
        Future<void> Function() action,
        Choices expected,
        String? tag,
        String theme,
      ) async {
        final old = controller.settings;
        final previous = fields(old);
        final count = store.writes.length;
        events.clear();
        await action();
        expect(fields(old), previous);
        expect(fields(controller.settings), expected);
        expect(events, [expected]);
        expect(store.writes, hasLength(count + 1));
        checkRecord(store.writes.last, tag, theme);
        final fresh = create(const [en, de, hans, br]);
        await fresh.load();
        expect(fields(fresh.settings), expected);
        expect(store.writes, hasLength(count + 1));
      }

      await change(
        () => controller.setLocaleOverride(hans),
        (hans, light),
        'zh-Hans',
        'light',
      );
      await change(
        () => controller.setThemeMode(dark),
        (hans, dark),
        'zh-Hans',
        'dark',
      );
      await change(
        () => controller.setLocaleOverride(br),
        (br, dark),
        'pt-BR',
        'dark',
      );
      await change(
        () => controller.setLocaleOverride(null),
        (null, dark),
        null,
        'dark',
      );
      await change(
        () => controller.setThemeMode(system),
        defaults,
        null,
        'system',
      );
    },
  );

  for (final localeFirst in [true, false]) {
    test(
      'R12 R14 R15 failed ${localeFirst ? "locale" : "theme"} write allows retry without reload',
      () async {
        await load(saved, (de, dark));
        store.failWrite = true;
        Future<void> change() => localeFirst
            ? controller.setLocaleOverride(null)
            : controller.setThemeMode(system);
        await rejects(change(), failure(SettingsFailure.write));
        expect(store.record, saved);
        expect(store.writes, hasLength(1));
        expect(fields(controller.settings), (de, dark));
        expect(events, [(de, dark)]);
        store.failWrite = false;
        await change();
        expect(store.writes, hasLength(2));
        checkRecord(
          store.record,
          localeFirst ? null : 'de',
          localeFirst ? 'dark' : 'system',
        );
        expect(events, [
          (de, dark),
          if (localeFirst) (null, dark) else (de, system),
        ]);
      },
    );
  }
  test(
    'R7 R8 R15 initial read failure blocks even unchanged setters',
    () async {
      store.failRead = true;
      await rejects(controller.load(), failure(SettingsFailure.read));
      await blocked(isA<StateError>());
      expect(store.operations, ['read']);
      expect(fields(controller.settings), defaults);
      expect(events, isEmpty);
      store.failRead = false;
      await load(saved, (de, dark));
      await controller.setLocaleOverride(null);
      checkRecord(store.writes.single, null, 'dark');
    },
  );

  test('R6 R7 R8 R15 newer schema supersedes an earlier read error', () async {
    store.failRead = true;
    await rejects(controller.load(), failure(SettingsFailure.read));
    store.failRead = false;
    store.record = newer;
    final locked = failure(SettingsFailure.newerSchema);
    await rejects(controller.load(), locked);
    await blocked(locked);
    expect(store.operations, ['read', 'read']);
    expect(events, isEmpty);
  });

  // Keep the first storage Future pending through a microtask drain.
  // Always release it and settle all callers before controller disposal.
  Future<void> overlap(
    List<Future<void> Function()> calls,
    void Function() pending,
  ) async {
    final gate = Gate();
    store.nextGate = gate;
    var anyCompleted = false;
    final all = Future.wait([
      for (final call in calls)
        call().then((_) {
          anyCompleted = true;
        }),
    ]);
    try {
      await Future.any<void>([gate.started.future, all.then<void>((_) {})]);
      await Future<void>.delayed(Duration.zero);
      expect(gate.started.isCompleted, isTrue);
      expect(anyCompleted, isFalse);
      pending();
    } finally {
      store.failWrite = false;
      gate.release.complete();
      await all;
    }
  }

  for (final fails in [false, true]) {
    test(
      'R10 R12 R13 R14 serialized writes use confirmed language (failure: $fails)',
      () async {
        await load(saved, (de, dark));
        store.failWrite = fails;
        await overlap(
          [
            () {
              final first = controller.setLocaleOverride(en);
              return fails
                  ? rejects(first, failure(SettingsFailure.write))
                  : first;
            },
            () => controller.setThemeMode(light),
            () => controller.setThemeMode(light),
          ],
          () {
            expect(store.operations, ['read', 'write']);
            checkRecord(store.writes.single, 'en', 'dark');
            expect(store.record, saved);
            expect(fields(controller.settings), (de, dark));
            expect(events, [(de, dark)]);
          },
        );
        final language = fails ? de : en;
        expect(store.writes, hasLength(2));
        checkRecord(store.writes.last, fails ? 'de' : 'en', 'light');
        expect(events, [(de, dark), if (!fails) (en, dark), (language, light)]);
        expect(fields(controller.settings), (language, light));
      },
    );
  }

  test('R2 R10 R13 R14 load precedes validation and a queued reset', () async {
    store.record = saved;
    await overlap(
      [
        controller.load,
        () => rejects(
          controller.setLocaleOverride(unsupported),
          isA<ArgumentError>(),
        ),
        () => controller.setThemeMode(system),
      ],
      () {
        expect(store.operations, ['read']);
        expect(fields(controller.settings), defaults);
        expect(events, isEmpty);
      },
    );
    checkRecord(store.writes.single, 'de', 'system');
    expect(events, [(de, dark), (de, system)]);
  });

  test(
    'R2 R10 R13 R14 pending theme write precedes reload and language change',
    () async {
      await load(saved, (de, dark));
      await overlap(
        [
          () => controller.setThemeMode(light),
          controller.load,
          () => controller.setLocaleOverride(null),
        ],
        () {
          expect(store.operations, ['read', 'write']);
          expect(fields(controller.settings), (de, dark));
          expect(events, [(de, dark)]);
        },
      );
      expect(store.operations, ['read', 'write', 'read', 'write']);
      checkRecord(store.writes.first, 'de', 'light');
      checkRecord(store.writes.last, null, 'light');
      expect(events, [(de, dark), (de, light), (null, light)]);
    },
  );

  test(
    'R6 R8 R13 R15 queued setters observe a failed load before validation',
    () async {
      await load(saved, (de, dark));
      store.record = newer;
      final locked = failure(SettingsFailure.newerSchema);
      await overlap(
        [
          () => rejects(controller.load(), locked),
          () => rejects(controller.setLocaleOverride(unsupported), locked),
          () => rejects(controller.setThemeMode(system), locked),
        ],
        () {
          expect(store.operations, ['read', 'read']);
          expect(fields(controller.settings), (de, dark));
        },
      );
      expect(store.operations, ['read', 'read']);
      expect(events, [(de, dark), defaults]);
      expect(store.record, newer);
    },
  );
}
