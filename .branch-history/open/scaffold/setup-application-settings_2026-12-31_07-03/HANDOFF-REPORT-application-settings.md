# Global application settings — independent test handoff

[scaffold/application-settings](../../../../contracts/scaffold/CONTRACT-application-settings.md), approved revision 3, storage schema 1. After separate approval of both files, the maintainer copies [the specification test](../../../../test/specification/scaffold/application_settings_test.dart) to the same relative path in the active development branch and places this report beside the matching `BRANCH_GUIDE.md` as `HANDOFF-REPORT-application-settings.md`. Leave both files unstaged for development review and a separate pre-implementation commit. The relative links in this copy refer to the development repository layout.

## Revision 3 review

Revision 3 replaces the deprecated Flutter material import with `import 'package:material_ui/material_ui.dart' show ThemeMode;` in the test and both Lab stubs that use the type. The test diff against revision 2 contains only this import change and its placement. R1–R15, public signatures, schema 1, all 66 cases and their expectations are unchanged. The Lab workflow requires review and approval of the report alongside the tests.

## Coverage

Test names include requirement IDs. The model case covers the public constructor independently of locale availability. The 66 cases include parameterized inputs. Rows below overlap.

| Requirement | Cases and observable expectations |
| --- | --- |
| R1 | Construction exposes system choices immediately without storage access. |
| R2 | Repeated loads read once each, never repair records and publish complete snapshots by completion. |
| R3 | Absent, malformed and non-object records, missing version, zero, negative, wrong types, integral doubles, exponent notation and integer overflow recover to writable defaults. |
| R4 | Missing, invalid and valid fields restore independently. A later real change drops extra keys. |
| R5 | Exact tags including pt-BR and zh-Hans, rejected partial, case and whitespace variants, removed locales, empty and mutated lists. |
| R6 | Version 2 and maximum signed 64-bit integer lock setters. A changed snapshot resets once. Repeated read errors preserve priority until R3 or R4. |
| R7 | Initial and subsequent read errors retain choices, block writes and allow recovery. Both failure orders are covered. |
| R8 | Both blocked setters avoid storage, including unchanged, reset and unsupported choices. |
| R9 | Equal locales, duplicates, construction-time list snapshot, unsupported variants and system selection. |
| R10 | Exact decoded three-key records with integer version, retained sibling choice, confirmation gates, immutable prior snapshots and fresh-controller reloads. |
| R11 | Equal selections after restore, recovery and queued changes cause no writes or notifications. |
| R12 | Either write can fail without publication or automatic retry. An explicit retry works without reload. |
| R13 | Pending reads and writes gate later operations. Interleaved changes use confirmed values after success or failure. Queued validation respects preceding loads. |
| R14 | Listener traces capture both fields together at notification time and are checked at Future completion, including unchanged and failed operations. |
| R15 | Failure checks take returned Futures directly. Synchronous throws fail the case. Checks cover exception type, failure kind, eligibility priority and synthetic marker leakage in reported settings errors. |

## Environment and verification

Flutter 3.50.4 stable, Dart 3.14.4, Flutter SDK libraries, SDK flutter_test and material_ui pinned to 1.14.0. All synthetic JSON and controllable in-memory storage are inline. Completers hold operations pending without wall-clock timing thresholds. The fake replaces its record only on success. No platform adapter, device, plugin or network is needed.

The temporary Lab package used the approved imports and minimal declarations with throwing getters and methods. Dependencies resolved offline. The following commands ran against the final test file.

```sh
flutter pub get --offline
dart format lib test
flutter analyze --no-pub
flutter test --no-pub test/specification/scaffold/application_settings_test.dart --reporter expanded
flutter test --no-pub test/lab_test.dart --reporter expanded  # Lab only
```

- Formatting left the transferable test unchanged. Static analysis of the entire temporary package reported no issues. The revision 2 deprecation is gone without suppressing diagnostics.
- Compilation and discovery succeeded. The suite exited with status 1. All 66 cases ran, 0 passed, 66 failed with UnimplementedError from the stubs, 0 skipped. Most stop at the first getter. Later assertions, including ordering and recovery, remain unverified against working behavior. This run establishes no behavioral RED or GREEN.
- Two separate Lab-only checks passed. The VM decoded 9223372036854775807 as int and 9223372036854775808 and 1e0 as double. The gated fake retained the prior record on failure and replaced it on success. These checks and the harness are excluded from transfer.

No unresolved contract questions. The overflow fixture targets the specified Flutter VM. The concrete storage adapter, concurrent controllers writing together and device resolution are outside scope. Verify behavioral RED where practical and run the complete suite in the development branch after authorized transfer.

Organizational isolation applies under Strategy 00 §7.4. Technical isolation has not been verified. No production implementation, artifacts or history were accessed. No transfer occurred.
