# Independent testing setup

## Stage 1

The root setup guide and workflow adapt the original branch documents for PR-only CI. AGENTS.md, CONTRIBUTING.md and ROADMAP.md now distinguish organizational separation from verified technical isolation. The roadmap also records the existing CI and documentation checks. The agreed contract format uses templates/FEATURE-CONTRACT.md and a stable contracts/<module>/<feature>.md path in both repositories. The maintainer approved revision 2 of the disposable temperature converter exercise on 2026-12-30. It supersedes the draft after review identified physically invalid lower bounds. The maintainer subsequently approved all 37 independent tests unchanged.

## Strategy and limitations

Earlier in this branch the maintainer updated .Strategy/00-architecture-and-code-conventions.md §7.4 and .Strategy/04-release-and-store-checklist.md §3.2 to permit the private Lab remote and temporary organizational separation while working towards the first uploadable Android build. This qualifies the original technical isolation gate. Technical isolation is unverified and must remain disclosed in handoff reports. Review the exception after that build. Stage 1 updated only the documentation links in .Strategy/README.md within the strategy directory.

## Stage 1 verification

The full local quality script passed, including four Flutter tests, seven Python tests, API documentation, the debug build, both hosted license inventories, 193 Gradle coordinates and 80 APK entries. Gradle emitted a non-fatal Java native-access warning. Local Markdown targets and the contract module and filename were checked. Dart 3.14.4 resolved test 1.34.0 offline in a disposable package and the runner displayed help. No application changes, new tests or Lab access were needed for this documentation stage.

## Stage 2 — disposable rehearsal

The maintainer supplied the Lab report and tests for `scaffold/temperature-converter` revision 2. Review confirmed the public import and signatures, all 22 numeric examples, representable neighbors of all four input bounds, the R4/R5 error distinction and the stated limits of the R6 side-effect check. The Lab disclosed organizational isolation only. The development agent did not access the Lab.

Only `test/specification/temperature_converter_test.dart` was imported into a standalone local Git repository with no remote. The report, Lab stubs and harness were excluded. SHA-256 of the approved file and the imported Git blob: `2b72e0b4860991527660033b040179b338018e8753fd3f40fa33b5d1df6953cb`. A final byte comparison and Git diff confirmed no test changes.

| Phase | Local rehearsal commit | Observed result |
|---|---|---|
| Setup | `4d97b25` | Dart 3.14.4, package:test 1.34.0, offline dependency resolution |
| Transfer | `0ca495d` | Separate commit containing only the approved test file |
| Harness check | Temporary stubs | All 37 cases ran and failed with UnimplementedError. This only verified runner and import compatibility. |
| RED | `e588a04` | Conversion arithmetic passed 22 cases. Missing validation failed eight R4 cases, six R5 cases and one R6 case. R6 stopped when 1001 °C returned 1833.8 instead of throwing RangeError. |
| GREEN | `43d0044` | Added finite-value and scale-specific input validation. All 37 independent tests and two implementation tests passed. |
| REFACTOR | `665ead3` | Extracted shared input validation. The unchanged specification suite passed 37/37 and the full suite passed 39/39 again. |

The two implementation tests check diagnostic parameter names and rejected values, and round-trip arithmetic for 3,201 quarter-degree inputs. R6 samples interleaved calls and print output. It cannot prove the absence of all side effects.

To reproduce in the disposable package, run `dart pub get --offline` with the cached dependencies, then `dart test test/specification/temperature_converter_test.dart -r expanded` at each executable commit. At GREEN and REFACTOR also run `dart test -r expanded`. Analysis passed at RED, GREEN and REFACTOR. Final `dart format --output=none --set-exit-if-changed lib test` reported no changes.

## Acceptance and follow-up

The synthetic rehearsal is complete. Commit IDs above belong only to the disposable repository. No rehearsal code, test artifacts or dependencies entered the Flutter project. Stage 2 changed documentation only. No additional strategy changes or deviations were needed. Technical isolation remains unverified under the approved exception. The maintainer accepted the branch. The required PR check remains pending.
