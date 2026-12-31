# Application settings implementation report

Branch `scaffold/setup-application-settings` · M0 · Submitted for maintainer acceptance

## Contract and independent review

The [contract](../../../../contracts/scaffold/CONTRACT-application-settings.md) established the public API, defaults and schema 1 in revision 1. Revision 2 clarified decoded integer types and the priority of a newer-schema lock across subsequent read errors. Revision 3 moved ThemeMode to material_ui 1.14.0 to resolve the Lab deprecation diagnostic and specified the report path. All three revisions received maintainer approval.

The [workflow](../../../../SPECIFICATION-TESTING-WORKFLOW.md), setup guide, template and contributor instructions now describe direct, maintainer-controlled handoff for product features. Contracts and reports use stable CONTRACT- and HANDOFF-REPORT- prefixes. Only the maintainer edits GDW configuration and branch rules. Both repositories reuse the same registered module key. The [Lab report](HANDOFF-REPORT-application-settings.md) records the organizational isolation exception. Technical isolation remains unverified.

## Branch acceptance evidence

| [Starter kit criterion](../bootstrap-flutter-app_2026-12-28_23-16/ACCEPTANCE-CRITERIA.md#4-scaffoldsetup-application-settings) | Result and evidence |
|---|---|
| Approved contract before independent test authoring | Passed. The final delivery targets approved revision 3. |
| Independent tests and implementation tests | Passed. The maintainer approved the tests and report. See the RED and GREEN results below. |
| Versioned global storage | Passed. Schema 1 is independent of the app version. The record contains only the schema, language and theme. |
| Safe recovery | Passed. R3–R8 cover malformed data, unsupported values, read failures and newer schemas. No earlier schema has shipped, so no migration applies. |
| Independent preferences | Passed. The Redmi restored both choices and retained dark mode after a language-only change. |
| Storage boundary and package review | Passed locally. Controller, adapter and device checks complement the dependency review and two build-only approvals. |

## Revision 3 controller and storage boundary

The immutable AppSettings model preserves language and theme intent. SettingsController serializes loads and changes, validates against a snapshot of supported locales and publishes confirmed changes through ChangeNotifier. It reads and writes schema 1 JSON through SettingsStorageService. A read failure preserves any existing newer-schema lock until a successful recovery load.

## Verification

- The approved 66 specification tests were committed before implementation in c2a5558 and remain unchanged.
- RED: With a working model and a defaults-only controller with no-op methods, 1 case passed and 65 failed. For example, a pre-load setter completed normally instead of failing with StateError.
- GREEN: All 66 passed with the implemented controller and the independent in-memory store.
- The full Flutter suite passed 71 tests, including a new implementation test verifying that updates submitted by a listener remain behind previously queued calls.

Before adding the adapter, the full local quality script passed, including formatting, strict analysis, API documentation, tests, debug APK build and license checks. LCOV recorded 52/52 controller lines. Gradle emitted a non-fatal Java native-access warning.

## Device storage adapter

The maintainer approved shared_preferences for non-confidential preferences. SharedPreferencesSettingsStorageService delegates reads and writes to SharedPreferencesAsync using the default Android DataStore backend and the stable key kanboard_modern_ui.application_settings. It adds no Dart cache, parsing or retries. Three implementation tests cover fresh reads, unrelated keys, pending writes and error propagation with an injected fake.

See the [dependency review](DEPENDENCY-LICENSE-REVIEW.md) for the debug build and the two scope-B approvals.

After installing the adapter, formatting, strict analysis, documentation generation, all 74 Flutter tests and seven Python tests passed. LCOV recorded 61/62 lines. The host tests use an injected client. The device probe exercises the default platform client. The quality script stopped on the two pending Gradle coordinates. The standalone APK check passed on the rebuilt artifact (315 entries).

## Approved build tools and final local checks

On 2026-12-31 the maintainer approved the two exact build-only versions in the dependency review. The full local quality script then passed formatting, strict analysis, documentation lint probes, 74 Flutter tests, API documentation, seven Python tests, Dart package checks (56 app and 79 audit packages), 340 Gradle coordinates and scopes and 315 debug APK entries. Coverage remained 61/62 lines. The two intentional documentation lint diagnostics belong to the isolated negative test.

## Redmi A5 integration test — passed on 2026-12-31

The maintainer confirmed all four on-screen results in order. ADB confirmed process termination before each of the three restarts and reported a cold start each time. The same probe installation used the production controller and SharedPreferencesAsync adapter with Android DataStore throughout.

| Stage | Process ID | Observed result |
|---|---|---|
| 1/4 | 6952 | Loaded system defaults from an empty store and saved German and dark mode. |
| 2/4 | 7157 | Restored German and dark mode and changed only the language to English. |
| 3/4 | 7351 | Restored English with dark mode intact and saved both system selections. |
| 4/4 | 7505 | Read the persisted record and restored both system selections. |

This verifies persistence across process restarts and independent updates. The probe did not test language or theme rendering. After the final confirmation, ADB removed the probe and verified that the normal app remained installed.

### Reproduction procedure

Run `./tool/build_settings_probe.sh` from the repository root after resolving the locked app dependencies. The script creates an isolated debug project with backup disabled and a separate application ID. Only the temporary copy has a probe entry point. The probe uses the production storage adapter and controller with German and English. It adds no dependency or production UI.

Select the Redmi explicitly with `adb -s SERIAL`. Check that the probe package is absent before installing `build/settings-probe/probe.apk` with `adb -s SERIAL install build/settings-probe/probe.apk`. Use a fresh probe installation for each run. Never clear or replace the normal app. Launch with the following command and wait for each result before continuing.

```sh
adb -s SERIAL shell am start -W -n io.github.manne65_hd.kanboardmodernui.settingsprobe/io.github.manne65_hd.kanboardmodernui.MainActivity
```

Between stages, stop only the probe with `adb -s SERIAL shell am force-stop io.github.manne65_hd.kanboardmodernui.settingsprobe`. Confirm `adb -s SERIAL shell pidof io.github.manne65_hd.kanboardmodernui.settingsprobe` returns no PID before launching again. Keep the installation intact throughout.

1. Expect 1/4 on an empty store. Save German and dark.
2. Expect 2/4 after restoring both. Change only the language to English.
3. Expect 3/4 after restoring English and dark. Reset both to system.
4. Expect 4/4 after reading the explicit system record.

Any missing, repeated or out-of-order stage, FAIL or timeout fails the run. Record the observed results before removing only the test installation.

## Scope and next steps

The adapter has not been wired into the visible application shell. Localization and theme controls belong to later branches.

The local review covers the active GDW guide, implementation, tests, notices, license inventories and roadmap. The maintainer accepted the feature and d0a355a was pushed. The first Linux pull request run failed the APK check on three JNI hashes. The subsequent [JNI review](DEPENDENCY-LICENSE-REVIEW.md#jni-reproducibility-review) documents the Gradle debug path mapping and the three verified full-file baseline updates. The full local quality script passed again after the correction, including 74 Flutter tests, seven Python tests, 340 Gradle coordinates and 315 APK entries.

The Linux rerun reproduced the same three Linux hashes. A [comparison of the runner artifact](DEPENDENCY-LICENSE-REVIEW.md#linux-artifact-verification) accounted for all differences from macOS. The checker now selects a reviewed full-file digest by build host for each JNI target ABI. Tests cover host selection, unknown hosts, mismatched hashes and single-byte changes. The temporary artifact upload has been removed. The full local quality script passed with 74 Flutter tests, nine Python tests, 98.4% Dart line coverage, 340 Gradle coordinates and 315 APK entries. The next pull request run must confirm the complete Linux check.

No strategy documents changed. No deviations from the Branch Guide.
