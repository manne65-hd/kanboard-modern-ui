# Contributing to Kanboard Modern-UI

Thank you for your interest in improving Kanboard's mobile experience.

Kanboard Modern-UI is an independent Flutter client for [Kanboard](https://kanboard.org/) by Frédéric Guillot. It complements Kanboard rather than replacing it. Please respect upstream terminology, the server's business rules and permissions, and the project's privacy-first design.

The project is at its foundation stage. Some development tooling, workflows and checks described below will become available during M0. Do not assume that planned CI jobs, demo infrastructure or features are already implemented.

## 1. Before You Start

Read the [README](README.md), [Roadmap](ROADMAP.md) and relevant [strategy documents](.Strategy/README.md). The strategy contains the detailed decisions; this guide summarizes the everyday contribution workflow.

- For bugs, open an issue describing expected and observed behavior, app/server versions where known, device/platform and reproducible steps.
- For new functionality, API changes, dependencies, extensions or architecture changes, discuss the proposal before substantial implementation.
- Never include real credentials, API tokens, confidential board content, unredacted server responses, or sensitive logs in public issues or pull requests. Use synthetic examples.
- For a suspected security vulnerability, contact the maintainer privately through an appropriate verified reporting channel rather than posting exploit details publicly.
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

Follow the [official Flutter installation documentation](https://docs.flutter.dev/get-started/install) and the repository's actual SDK constraints and CI configuration. Exact pinned toolchain versions will be established during the scaffold; no unverified version numbers are prescribed here.

After the Flutter scaffold and repository are available, clone your fork or the project repository, enter its root and run:

```bash
flutter doctor
flutter pub get
flutter devices
flutter run
```

For local verification:

```bash
dart format .
flutter analyze
flutter test
```

Run the integration and additional quality checks documented in the repository as they become available. An Android release build requires an appropriate signing configuration; do not request or distribute the maintainer's signing keys.

### Connecting a test device

Use a dedicated non-production Kanboard server and a least-privilege normal user. Personal user API tokens are preferred. Do not use global application API credentials or administrator accounts.

USB port forwarding or emulator networking may help reach a local development server, but they do not enable an exception to HTTPS or certificate verification. Configure a properly trusted HTTPS endpoint accessible from the target device. Never add an insecure development-only authentication or certificate bypass.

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

Where AI assists with test design, use a separate Test Lab repository or appropriately isolated workspace with only the approved strategy, feature specifications, contracts, fixtures and minimal stubs. The specification-test authoring context must not have access to the production implementation under test or its Git history. Verify real isolation rather than depending on a prompt alone.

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
