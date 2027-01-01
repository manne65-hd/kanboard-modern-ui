# Contributing to Kanboard Modern-UI

Thank you for your interest in improving Kanboard's mobile experience.

Kanboard Modern-UI is an independent Flutter client for [Kanboard](https://kanboard.org/) by Frédéric Guillot. It complements Kanboard rather than replacing it. Please respect upstream terminology, the server's business rules and permissions, and the project's privacy-first design.

The project is at its foundation stage. Some development tooling, workflows and checks described below will become available during M0. Do not assume that planned CI jobs, demo infrastructure or features are already implemented.

## 1. Before You Start

Read the [README](README.md), [Roadmap](ROADMAP.md) and relevant [strategy documents](.Strategy/README.md). The strategy contains the detailed decisions; this guide summarizes the everyday contribution workflow.

- For bugs, open a [public issue](https://github.com/manne65-hd/kanboard-modern-ui/issues/new/choose) describing expected and observed behavior, app/server versions where known, device/platform and reproducible steps.
- For new functionality, API changes, dependencies, extensions or architecture changes, discuss the proposal before substantial implementation.
- Never include real credentials, API tokens, confidential board content, unredacted server responses, or sensitive logs in public issues or pull requests. Use synthetic examples.
- For a suspected security vulnerability, follow the [security policy](SECURITY.md) and [report it privately](https://github.com/manne65-hd/kanboard-modern-ui/security/advisories/new). Keep details out of public issues and pull requests.
- Keep technical communication, code identifiers, comments and documentation in English. User-interface strings must be localized.

## 2. Development Environment

Android is the initial target. A typical setup requires:

- Git and a GitHub account.
- Flutter SDK with its bundled Dart SDK.
- Android SDK/build tools and the JDK compatible with the project's Android build configuration.
- A supported editor, such as VS Code or Android Studio, with Flutter/Dart support.
- An Android emulator and/or a physical Android device.
- A non-production Kanboard instance for real API testing, served over HTTPS with a certificate trusted by the test device.
- Docker if working on the reproducible Kanboard integration-test environment.

Follow the [official Flutter installation documentation](https://docs.flutter.dev/get-started/install) and the repository's actual SDK constraints and CI configuration. The local checks were verified with Flutter 3.50.4 stable (fd84ba6db8) and its bundled Dart 3.14.4. Use this pair to reproduce the results. Check both versions before investigating differences.

Clone your fork or the project repository, enter its root and run:

```bash
flutter doctor
flutter pub get
flutter devices
flutter run
```

### Translating the app

Edit the English template in `lib/l10n/app_en.arb` and update each translation in the same change. Use the language's own name for `languageName` and qualify regional variants where necessary. Keep the flag separate from the label.

Run `flutter gen-l10n` after editing the resources. Flutter generates Dart accessors from the supplied translations in `lib/l10n/generated/`. Do not edit or commit that directory. The localization test checks message keys and nonempty values. Check both the system setting and manual selection on a device.

### Local quality checks

Run the following command from the repository root with Bash, awk, Python 3.9+ and the Flutter SDK on your PATH. Configure the Android SDK and a compatible JDK (set JAVA_HOME if necessary). No connected device is needed.

```bash
./tool/check_quality.sh
```

The script exits at the first failed step. It resolves packages with `flutter pub get --enforce-lockfile`. For intentional dependency updates, run `flutter pub get` separately and review the lockfile and license changes.

1. Check formatting with `dart format --output=none --set-exit-if-changed .`. To fix a formatting failure, run `dart format` on the affected files and review the diff.
2. Run `flutter analyze --no-pub --fatal-infos --fatal-warnings`. The Flutter lint baseline includes two additional documentation rules. An isolated probe in `test/implementation/check_documentation_lints.sh` checks a valid example and expects separate diagnostics for missing documentation and block comments. These two expected diagnostics are printed even on success.
3. Run `flutter test --no-pub --coverage` with automatic discovery under `test/`. This includes implementation tests and any transferred specification tests. The LCOV summary counts only executable lines reported in `coverage/lcov.info`. Review the source paths as well as the percentage. There is no minimum percentage.
4. Run `dart doc .` and open `doc/api/index.html` locally. Keep generated HTML and coverage reports out of Git.
5. Run the Python implementation tests and the three license checks below. These build a debug APK and require access to Pub and Gradle dependencies on the first run.

### GitHub Actions and required checks

Use `KB-MUI` as the technical abbreviation for Kanboard Modern-UI in CI. Prefix workflow and job display names with `KB-MUI – ` (en dash with spaces), followed by the purpose. Keep job names unique and stable because rulesets identify checks by name. Give individual steps descriptive names without the prefix.

Use lowercase hyphenated names for artifacts such as `kb-mui-line-coverage` and lowercase underscores for internal Dart tools such as `kb_mui_license_audit`. The app package remains `kanboard_modern_ui`.

The [KB-MUI – CI workflow](.github/workflows/quality.yml) runs `./tool/check_quality.sh` on the proposed merge when a pull request targeting `main` is opened, reopened or synchronized with new commits. A push to an open PR's source branch triggers a single PR run. A newer run cancels an older run for the same PR. There are no path filters.

Standalone pushes, merges into `main` and pull requests targeting other branches do not trigger this workflow. Run `./tool/check_quality.sh` locally for feedback before opening a PR. If you change an existing PR's target to `main`, reopen it or push a new commit to trigger the check.

The Ubuntu 24.04 job selects Java 25 and provisions Android API 36, Build Tools 36.0.0 and NDK 28.2.13676358. The Flutter Linux archive is checked against its SHA-256 before extraction. When updating Flutter, review the [official Linux release manifest](https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json), the workflow pin, and both dependency and APK baselines together. Do not accept platform-specific differences without review.

The workflow caches the compressed Flutter archive by SHA-256, hosted Pub downloads by Flutter version and both lockfiles, and Gradle wrapper and module downloads by toolchain and dependency inputs. The archive checksum is verified on every run. A cache miss triggers downloads. Build outputs, test results and license decisions are never restored from cache. All checks still run.

The job has read-only repository access. It uses no deployment credentials and uploads only the LCOV report as `kb-mui-line-coverage` for seven days after a successful run. If a check fails, inspect the first failing step and reproduce it with the local script.

The `main-requires-pr` ruleset requires a pull request and the **KB-MUI – Code Quality** check from GitHub Actions. Keep this job name unique across workflows. After changing CI triggers, verify that GitHub marks the PR check as required and that no separate push run starts. See [GitHub's ruleset documentation](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets#require-status-checks-to-pass-before-merging).

### Reviewing licenses

To run the checks separately from the repository root:

```bash
flutter pub get --enforce-lockfile
python3 -B -m unittest discover -s test/implementation -p 'test_*.py'
python3 -B -u tool/license_audit/check.py
```

- **Dart.** The checker has a separate manifest and lockfile in `tool/license_audit/`. It verifies hosted packages against the allowlist in [policy.json](config/licenses/policy.json). Its temporary HOME isolates shell completion. No global installation is needed.
- **Android.** Flutter prepares the wrapper and builds the debug APK. A Gradle init script reports resolved components for settings and project build classpaths (B), debug compile (C) and debug runtime (R). The [Android baseline](config/licenses/android-baseline.json) records the approved scope combination and reviewed license for each exact coordinate. A version bump appears as a removal and an addition. Check the changed POM, upstream terms, bundled files and tool usage. Keep the decision reference, date, approver, reason, version and scope for each special approval. Remove obsolete approvals.
- **APK.** The [APK baseline](config/licenses/apk-baseline.json) tracks native libraries, Flutter assets, fonts and selected Android resources by path and SHA-256. For the debug isolate snapshot and the three `libdartjni.so` entries, the checker selects the full SHA-256 digest for the build host (`darwin-x86_64` or `linux-x86_64`). The Android target ABI is part of the APK path. A missing host entry fails the check. Verify new snapshot hashes against the pinned engine's corresponding `isolate_snapshot.bin` before adding a hash. Hash the decompressed bytes for NOTICES.Z. The Dart kernel is checked for presence only because normal code changes alter it. The audit checks the three notice files against their repository originals. It does not scan all DEX or generated code for copied material.

Review failures under [Strategy 00 §6](.Strategy/00-architecture-and-code-conventions.md#6-third-party-dependencies--license-policy). Document findings and obtain the applicable approvals before editing reference files. Re-run the checks and review the policy diff. A changed native component requires review even when its license is already allowed. Verify recipient access and the actual distribution candidate separately. Never commit signing keys.

#### Reproducing the Android JNI libraries

The Android Gradle configuration limits debug path mapping to the `:jni` library project. Clang records `.` as its compilation directory and maps the JNI package and Android SDK roots to `/jni` and `/android-sdk`. Absolute paths in debug information can otherwise change the linker-generated GNU build ID even after stripping. The APK audit still hashes every byte of each `libdartjni.so`, including the build ID.

When reviewing a mismatch, compare the extracted libraries for each ABI across fresh builds with distinct project and Pub cache paths. Check the resolved JNI version, NDK, CMake, compiler flags and ELF metadata before accepting a new full-file hash. A match across two builds on one host does not establish a match on another host. For a new host, compare the packaged ELF sections against the reviewed build, explain every difference and record the evidence before adding a digest. The current Linux and macOS binaries differ in compiler metadata, build IDs and related ELF offsets. Never substitute a digest from another host or omit metadata from hashing.

### Connecting a test device

Use a dedicated non-production Kanboard server and a least-privilege normal user. Personal user API tokens are preferred. Do not use global application API credentials or administrator accounts.

USB port forwarding or emulator networking may help reach a local development server, but they do not enable an exception to HTTPS or certificate verification. Configure a properly trusted HTTPS endpoint accessible from the target device. Never add an insecure development-only authentication or certificate bypass.

For a cold start during Android device tests, use the same intent as the launcher. Mixing a bare component start with launcher starts can leave multiple entries for the app in Recents. Replace `SERIAL` with the test device ID.

```sh
adb -s SERIAL shell am force-stop io.github.manne65_hd.kanboardmodernui
adb -s SERIAL shell am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -f 0x10200000 -n io.github.manne65_hd.kanboardmodernui/.MainActivity
```

## 3. Development Workflow

1. Discuss or select an issue and clarify the feature requirements and acceptance criteria.
2. Fork or create a focused feature branch from the current main branch.
3. Use the project's Guided Development Workflow (GDW) feature guidance when available; follow the same approved requirements and acceptance workflow if the extension is not installed.
4. Identify affected strategy contracts, public interfaces and edge cases before implementation.
5. Where appropriate, create and review independent specification tests before implementing the feature.
6. Implement the smallest coherent change, add meaningful implementation tests, and update relevant documentation and localization resources.
7. Run applicable automated checks and perform feature-specific manual acceptance.
8. Open a pull request with a concise rationale, linked issue, test results, and remaining limitations.

Keep changes focused. Avoid unrelated refactors, unreviewed new dependencies and mixing multiple unrelated features in one pull request. Use descriptive commit messages in English.

The protected main branch and required status checks will be established during M0. Do not bypass established review gates. The maintainer approves feature acceptance and releases.

## 4. Coding Guidelines

Follow [Effective Dart](https://dart.dev/effective-dart/style), the Dart formatter, the configured Flutter lints and analyzer.

- Use meaningful identifiers, `snake_case` for Dart files, `UpperCamelCase` for types and `lowerCamelCase` for methods and variables.
- Prefer established Kanboard terms and corresponding upstream names where their meaning aligns; do not force the PHP server architecture onto the Dart client.
- Give public methods explicit return types and document non-obvious contracts or assumptions.
- Use English `///` documentation comments for public classes, interfaces, methods, functions, constructors and other public members, including extension points and hooks. Document responsibilities, contracts, relevant constraints and errors; avoid restating the signature. Document private non-trivial behavior and additional behavior of overrides where necessary. Generated code is exempt from manual documentation requirements.
- Follow [Effective Dart: Documentation](https://dart.dev/effective-dart/documentation) and keep source documentation current when changing contracts. The `slash_for_doc_comments` and `public_member_api_docs` lint rules are part of the analyzer quality gate from M0. Use only synthetic examples; never put secrets or confidential data in documentation.
- The native `dart doc .` command generates HTML reference documentation. Automated publication is a later Roadmap feature; do not commit generated output by default.
- Comments explain why, not simply what the code does.
- Prefer composition and focused responsibilities. Avoid spaghetti code, God Controllers and excessive atomization into unnecessary files.
- Keep widgets declarative. Pass data and callbacks into reusable widgets; no direct API or secure-storage calls from presentation widgets.
- Controllers orchestrate application state and use appropriate services. Services implement technical infrastructure; models represent typed data and normalization.
- Isolate genuinely platform-specific code behind focused interfaces or conditional imports when required. Keep Flutter's generated platform directories for native configuration.
- Reuse built-in Flutter capabilities before adding external dependencies or speculative abstractions.
- Localize user-facing strings in English and German; do not hard-code messages or translate user-authored board data.
- Respect both Light and Dark themes, Kanboard color semantics, accessibility and different viewport sizes.

The full architecture and naming conventions are in [Strategy 00-architecture-and-code-conventions](.Strategy/00-architecture-and-code-conventions.md).

## 5. API, State, Security and Privacy

- Kanboard remains authoritative for business data, ordering, permissions and server-side behavior.
- Use the shared JSON-RPC service; never implement separate ungoverned HTTP clients inside widgets or extensions.
- Accept valid, equivalent API value representations when specified, but reject malformed or missing required data. Classify errors centrally and show safe localized guidance rather than raw server responses.
- Keep data and request context scoped to the correct configured connection. Never let a late response from one connection overwrite another connection's state.
- Respect lifecycle invalidation, bounded in-memory drafts and the prohibition on persistent business-data caches.
- Reconcile mutations with actual server state, including automatic actions. Optimistic rollback is a local state operation, not a compensating mutation on the server. Do not automatically retry uncertain writes.
- Preserve the user's explicit intent in concurrent edits; submit only intended changed fields where supported and handle conflicts transparently.
- Enforce destructive-operation opt-ins and confirmations in application logic as well as presentation.
- Require HTTPS, normal user credentials, and server-side authorization. Never log credentials, request payloads containing business data, or sensitive error details.
- No analytics, telemetry, advertising, or external data collection.

See [Strategy 01-api-specification](.Strategy/01-api-specification.md) and [Strategy 02-state-and-data-architecture](.Strategy/02-state-and-data-architecture.md) for the actual contracts.

## 6. Testing and Acceptance

The project uses two complementary test groups:

| Directory | Purpose |
| --- | --- |
| `test/specification/` | Independently designed tests derived from approved behavior and public contracts |
| `test/implementation/` | Implementation-informed tests for meaningful functions, component boundaries, technical edge cases and regressions |

### Specification tests

Prefer a test-first workflow: approve requirements and public interfaces, design tests independently, observe an expected failure, implement the feature, and refactor while preserving the approved behavior.

Use the [setup guide](HOW-TO-INDEPENDENT-SPECIFICATION-TESTING.md) and [contract-to-merge workflow](SPECIFICATION-TESTING-WORKFLOW.md). Draft the [feature contract](templates/FEATURE-CONTRACT.md) under `contracts/<module>/CONTRACT-<feature>.md` using the [GDW module key](config/gdw/modules.jsonc). The maintainer approves the revision and transfers a reviewed copy to the same relative path in the Lab. Only approved inputs may accompany it. Keep prefixes and revision numbers out of the contract ID `<module>/<feature>`. Use the same feature name in `handoff/<module>/HANDOFF-REPORT-<feature>.md` in the Lab. Preserve the report filename when copying it beside the active `BRANCH_GUIDE.md`.

Under [Strategy 00 §7.4](.Strategy/00-architecture-and-code-conventions.md#74-independent-ai-assisted-test-development), the temporary exception permits a shared OS account with separate repositories, workspaces and fresh AI sessions. Never expose implementation material to the test author. Disclose unverified technical isolation in each handoff report. Review the exception after the first uploadable Android build.

Transfer reviewed tests into the implementation repository, ideally in a separate commit before implementing the feature. Both test groups run in CI.

**Do not change, delete, skip or weaken an approved specification test merely to make production code pass.** If the requirement or test appears incorrect, explain the conflict and obtain explicit maintainer approval with a documented justification before changing it.

### Implementation tests and integration tests

Add tests where a function, component, risk or edge case warrants them. Avoid rote tests of trivial helpers and avoid treating code coverage as proof of correctness.

Real Kanboard integration tests should use isolated, reproducible server environments and version-controlled synthetic fixtures. For database initialization, use a minimal bootstrap only where the API cannot yet be used; prefer the appropriate Kanboard APIs for the remaining seeding.

### Manual acceptance

Automated tests do not replace real-device usability testing.

For affected features, record the device, relevant server version and tested scenarios, including as applicable:

- Portrait and landscape; touch and gesture behavior.
- English and German; Light and Dark themes.
- Loading, empty and stale data states; slow and failed network requests.
- Concurrent server changes, automatic actions, reconciliation and context isolation.
- Permission boundaries and relevant security cases.

Complete the project's Feature Acceptance Checklist before requesting merge. Release Acceptance Checklists cover the wider milestone and regressions.

## 7. Dependencies, Licensing and Assets

The project's intended license is MIT. Prefer permissively licensed, maintained dependencies and use the smallest dependency set required.

- New direct dependencies require documented justification and maintainer approval.
- Review resolved versions, transitive licenses, compatibility, maintenance, security, privacy, platform support and replacement cost.
- Restrictive, ambiguous or unknown licenses require explicit review rather than automatic acceptance.
- Run the established dependency-license gate and preserve all legally required notices and attribution.
- Include upstream Kanboard and Frédéric Guillot prominently in the app's About/Licenses presentation.
- Do not assume that a source-code license grants permission to use logos, trademarks, fonts, or separately licensed assets. Document the provenance and applicable permission/license for contributed assets.

The precise dependency policy is defined in [Strategy 00-architecture-and-code-conventions, section 6](.Strategy/00-architecture-and-code-conventions.md#6-third-party-dependencies--license-policy).

## 8. Contributing Client Extensions

Client plugins are compiled, reviewed extensions, not downloadable runtime code. Contributions must use the documented extension contracts when available.

- Keep core functionality compatible with unmodified Kanboard.
- Scope extension activation and capability detection to the active connection.
- Verify plugin API availability, compatibility and server-side authorization.
- Reuse the shared transport, state ownership, mutation policy, localization, theming and error handling.
- Degrade gracefully if a plugin is missing or incompatible; do not expose irrelevant controls.
- Add a hook only when a concrete use case demonstrates the need.
- Use synthetic server/plugin fixtures and test both available and unavailable capability scenarios.

Discuss the server-side API contract with the relevant plugin maintainer if needed. The first planned reference extension is the Demo Reset Countdown.

## 9. Pull Request Checklist

- [ ] The feature or fix matches the agreed issue and requirements.
- [ ] Relevant strategy contracts and documentation are up to date.
- [ ] Formatting, analysis, automated tests and established license checks pass.
- [ ] Specification tests retain their approved expectations unless explicitly reviewed.
- [ ] Relevant new behavior and regressions are covered by tests.
- [ ] Feature-specific manual acceptance is recorded.
- [ ] Localization, theme, accessibility and security implications have been considered.
- [ ] No secrets, real business data or unapproved assets/dependencies are included.
- [ ] Remaining limitations and open decisions are disclosed.

Thank you for helping make Kanboard more accessible on mobile devices.
