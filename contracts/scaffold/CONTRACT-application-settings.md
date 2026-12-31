# Feature contract — Global application settings

| Field | Value |
|---|---|
| Contract ID | `scaffold/application-settings` |
| Relative path | `contracts/scaffold/CONTRACT-application-settings.md` |
| Revision | 3 |
| Status | Approved |
| Approval | Manfred (Manne) Hoffmann, maintainer, 2026-12-31 |
| Scope | Product feature, M0 |
| References | Strategy 00 §§4.3, 11–13, Strategy 02 §5 and Strategy 04 §5. This handoff is self-contained. |

**Revision 3 is approved for independent specification test authoring.** The resulting tests require separate maintainer approval before transfer.

## Purpose and boundaries

Remember the user's language and theme choices across restarts, independently of each other and of any Kanboard connection. A system selection remains a system selection even when the device configuration changes. Persist only the choices, never the resolved device language or brightness.

This contract covers the global model, controller and storage boundary. Later features will supply generated supported locales, resolve the device language with English fallback, apply themes and provide controls. No UI, translation files, device queries, general reset operation, connection settings, credentials, business data, export or speculative migration framework belong here.

## Public interface

Package: `kanboard_modern_ui`. The following Dart signatures describe the public surface. They are declarations for review, not a compilable library. Use Flutter's `Locale` from `dart:ui`, `ThemeMode` from `package:material_ui/material_ui.dart` and `ChangeNotifier` from `package:flutter/foundation.dart`.

### Model

Import `package:kanboard_modern_ui/models/app_settings.dart`.

```dart
class AppSettings {
  const AppSettings({Locale? localeOverride, ThemeMode themeMode = ThemeMode.system});
  Locale? get localeOverride;
  ThemeMode get themeMode;
}
```

The constructor retains the supplied choices. Snapshots are immutable. Compare their two fields, without assuming object identity or a custom equality operator. Locale availability is a controller concern.

### Storage boundary

Import `package:kanboard_modern_ui/services/settings_storage_service.dart`.

```dart
abstract interface class SettingsStorageService {
  Future<String?> read();
  Future<void> write(String value);
}
```

The service owns one global record. A read returns the stored JSON string or null when absent. A successful write replaces the record for subsequent reads, including by a new controller using the same store. An unsuccessful operation reports a failed Future. A failed write must leave the last confirmed record intact. The concrete adapter, platform keys and plugin API are outside the independent test surface.

### Controller and failures

Import `package:kanboard_modern_ui/controllers/settings_controller.dart`.

```dart
enum SettingsFailure { read, write, newerSchema }

class SettingsException implements Exception {
  SettingsFailure get failure;
}

class SettingsController extends ChangeNotifier {
  SettingsController({
    required SettingsStorageService storage,
    required List<Locale> supportedLocales,
  });

  AppSettings get settings;
  Future<void> load();
  Future<void> setLocaleOverride(Locale? locale);
  Future<void> setThemeMode(ThemeMode themeMode);
}
```

Callers inspect `SettingsException.failure`. They do not construct this exception. Error messages, stack traces and underlying storage errors are outside the contract. Do not include raw stored values in reported errors.

The supplied list represents the locales available in this build. Treat it as a snapshot at construction. An empty list permits only the system selection. Duplicate entries have no additional effect. The app supplies English and German initially. The controller must also accept other supplied locales, including script and region variants.

## Persisted format

Schema version 1 is independent of the app version. A record representing both system defaults has this shape:

```json
{
  "schemaVersion": 1,
  "language": null,
  "theme": "system"
}
```

| Field | Representation |
|---|---|
| `schemaVersion` | JSON integer 1 |
| `language` | JSON null for system, otherwise the exact string from a supported locale's `toLanguageTag()`, e.g. `de`, `pt-BR` or `zh-Hans` |
| `theme` | Exactly `system`, `light` or `dark`, corresponding to the three `ThemeMode` values |

Compare JSON by decoded content. Key order and whitespace have no significance. Each write contains exactly the three defined fields. Unknown fields in a version 1 record are ignored and discarded on the next write. No older application settings schema has shipped.

## Observable requirements and acceptance criteria

### Loading and recovery

| ID | Condition | Required outcome |
|---|---|---|
| R1 | New controller | Expose null and `ThemeMode.system` immediately. Construction performs no storage access. |
| R2 | Any call to `load()` | Read once, never write. On a successful read, publish the resulting snapshot before the Future completes. A later load reads again. |
| R3 | No record, invalid JSON, non-object JSON, missing `schemaVersion`, or a decoded version that is not a positive Dart `int` | Use both system defaults. Complete normally and permit subsequent explicit changes. No automatic repair. |
| R4 | Version 1 record | Restore each valid field independently. A missing, wrongly typed or unknown field value falls back to its own system default. Preserve the other valid choice. |
| R5 | Stored language tag | Match exactly against the supplied tags. No trimming, case folding, partial language matching or device fallback here. A removed locale resolves to null. |
| R6 | `schemaVersion` decodes to a Dart `int` greater than 1 | Publish system defaults, fail the load with `SettingsFailure.newerSchema` and prohibit writes, including attempts to reset a choice. Preserve the original record. Further loads are allowed. Only a successful R3 or R4 load clears this restriction. |
| R7 | Storage read fails | Fail this load with `SettingsFailure.read`, retain the current snapshot and prohibit writes until a successful R3 or R4 load. Preserve any active R6 restriction and its error priority. Never interpret a read failure as an absent record. |

#### Schema classification (R3, R4, R6)

Classify `schemaVersion` solely by its Dart runtime type and value immediately after JSON decoding. Do not coerce, parse, round or convert it. A mathematically integral `double` is still a `double`. This also applies to JSON numbers outside the representable Dart integer range when decoded as `double`.

| Decoded value | Applicable rule |
|---|---|
| `int` equal to 1 | R4 |
| `int` greater than 1 | R6 |
| `int` less than or equal to 0 | R3 |
| Any `double`, including `1.0` and `2.0` | R3 |
| `String`, `bool`, null or any other type | R3 |

### Changes and persistence

| ID | Condition | Required outcome |
|---|---|---|
| R8 | Setter while writes are prohibited | Fail without storage access. An active R6 restriction takes precedence and yields `SettingsFailure.newerSchema` even after intervening read failures. Otherwise, before the first load or after a failed read, yield `StateError`. A successful R3 or R4 load clears the restriction. |
| R9 | New non-null locale | Require Flutter `Locale` equality with a supplied entry. Reject unsupported values with `ArgumentError` without writing or changing state. Null always selects system when writes are permitted. |
| R10 | Either choice changes | Write one complete version 1 record preserving the other current choice. Await confirmation before publishing. The new choice must survive a fresh controller and load against the same store. |
| R11 | A permitted setter selects the current value | Complete normally without writing or notifying. This also applies to defaults obtained through recovery. |
| R12 | Storage write fails | Fail with `SettingsFailure.write`. Preserve the previous snapshot, emit no notification and allow a later change without reloading. No automatic retry. |

### Ordering and observation

| ID | Condition | Required outcome |
|---|---|---|
| R13 | Overlapping calls on one controller | Process loads and setters in invocation order, including validation. Finish one storage operation before starting the next. Base each change on the latest confirmed state. A failed operation must not stall later calls. |
| R14 | A load or confirmed change alters either or both fields | Notify listeners exactly once with the complete new snapshot before completing the operation's Future. This includes a change to defaults under R6. No notification for unchanged choices. |
| R15 | Any operation fails | Report the specified error through the returned Future, never as a synchronous throw. A named `SettingsFailure` means a `SettingsException` carrying that value. Check write eligibility before validating a selection or treating it as unchanged. For setters, apply R8 priority regardless of the most recent load error. |

For example, a language change followed immediately by a theme change must retain both choices if both writes succeed. If the language write fails, the theme write must retain the previously confirmed language. Callers await outstanding operations before disposing the controller. Coordination between multiple simultaneous writers is outside scope.

#### Acceptance sequence for consecutive load failures (R6, R7, R8, R15)

On the same controller, in order:

1. A `load()` that detects a newer schema fails with `SettingsFailure.newerSchema`.
2. The next `load()` encounters a storage read error and fails with `SettingsFailure.read`.
3. Either setter still fails with `SettingsFailure.newerSchema` without accessing storage. Further read failures do not change this outcome.
4. Only a successful `load()` under R3 or R4 restores normal setter behavior.

## Test environment and delivery

- Flutter 3.50.4 stable, Dart 3.14.4, Flutter SDK libraries, `flutter_test` from the SDK and `material_ui` 1.14.0. Use this version in the Lab to match the application lockfile. No plugin, real device, network or additional test dependency is required to run the tests once dependencies are resolved.
- In the test and any Lab stubs that reference `ThemeMode`, use `import 'package:material_ui/material_ui.dart' show ThemeMode;`. Leave deprecation diagnostics enabled.
- Use only this approved contract, synthetic records, controllable in-memory storage and minimal contract-only stubs. Keep Lab-only scaffolding separate. Include any required fake in the transferable test file.
- Deliver `test/specification/scaffold/application_settings_test.dart`. Run `flutter test test/specification/scaffold/application_settings_test.dart` where available. Report compilation, execution and limitations accurately. A throwing stub alone does not demonstrate behavioral RED.
- Supply a separate English report at `handoff/scaffold/HANDOFF-REPORT-application-settings.md` with the contract ID and revision, requirement coverage, files, dependencies, assumptions, execution results, open issues and isolation status. Disclose that technical isolation has not been verified under the temporary organizational exception. Never retrieve implementation material.
- The maintainer reviews and approves the tests separately before transfer. The approved tests are committed separately before implementation in the development branch.

## Approved decisions

The maintainer approved the following decisions in revision 1. Revision 3 changes only the source of `ThemeMode` in decision 1.

1. Use the exact import paths and signatures above, including the name `SettingsController` for the application-wide settings controller.
2. Require an explicit load, exact locale matching and the three-field JSON format. Discard unknown version 1 fields on a later write.
3. Allow changes after recovering from malformed data. Block writes after a read failure or detection of a newer schema until a supported load succeeds.
4. Serialize calls, publish only confirmed changes, suppress redundant writes and report failures through Futures as specified above.

## Revision history

| Revision | Status | Changes |
|---|---|---|
| 1 | Approved by Manfred (Manne) Hoffmann on 2026-12-31 | Initial global settings contract with R1–R15 and storage schema version 1. |
| 2 | Approved by Manfred (Manne) Hoffmann on 2026-12-31 | Following independent Lab review, clarified the priority and lifetime of the newer-schema write restriction across read failures (R6, R7, R8, R15) and classification by decoded Dart type without coercion (R3, R6). Public interfaces and storage schema version 1 remain unchanged. |
| 3 | Approved by Manfred (Manne) Hoffmann on 2026-12-31 | Replace the deprecated `package:flutter/material.dart` import for `ThemeMode` with `package:material_ui/material_ui.dart` following the revision 2 Lab diagnostic. Specify the Lab dependency and handoff report path. R1–R15, method signatures and storage schema version 1 remain unchanged. |
