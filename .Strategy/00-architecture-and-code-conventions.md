# 00 – Architecture & Code Conventions

This document defines the architectural principles and development conventions for Kanboard Modern-UI. It describes the intended architecture, not a requirement to implement every planned feature during the initial scaffold. The implementation and release milestones (M0–M5) are defined in `04-release-and-store-checklist.md`.

Requirements expressed as "shall" or "must" are binding. Recommendations and illustrative examples guide implementation without prescribing unnecessary abstractions. Open technical questions shall be resolved in the relevant specification or feature development process before the affected functionality is released.

## 1. Architectural Philosophy

### 1.1 Project Identity & Relationship to Upstream Kanboard

Kanboard Modern-UI is an independent, complementary client for [Kanboard](https://kanboard.org/), the established open-source project created by Frédéric Guillot.

Its purpose is not to replace, fork, or reimplement Kanboard, but to complement its proven functionality with a modern, intuitive, and accessible user interface. The project respects Kanboard's architecture, established terminology, business logic, and plugin ecosystem.

Kanboard Modern-UI builds upon the foundation provided by Kanboard and acknowledges the work of its creator and contributors.

> **Bridging the gap between Kanboard's proven functionality and a modern user experience.**

Kanboard remains the backend and authoritative source of business data. The application does not introduce a competing backend or independent business data store. Its focus is the client-side user experience.

Android is the initial target platform. Flutter provides a possible path to iOS, macOS, Windows, Linux and Web in the future; tablets and larger displays are also relevant. Platform availability is not a commitment to a release. Keep Flutter's generated platform directories (`android/`, `ios/`, `macos/`, `windows/`, `linux/`, `web/`) for native build configuration and integration; isolate genuinely platform-specific Dart behavior behind focused adapters or conditional imports when required. Do not invent a parallel universal `target/` hierarchy or introduce platform dependencies before needed. Keep platform-independent logic separate from platform-specific presentation and infrastructure wherever practical; do not implement additional platform-specific features before there is a concrete requirement.

### 1.2 Dumb UI, Smart Controller

The application follows a pragmatic layered architecture with clear separation of concerns:

| Layer | Responsibility | Boundary |
| --- | --- | --- |
| Screens and Widgets | Declarative presentation, user input, navigation, and local UI state | No direct HTTP requests, JSON-RPC payload construction, or secure storage access |
| Controllers | Application state, orchestration, caching, optimistic updates, error handling, and reconciliation | No widget construction or low-level HTTP and storage implementation |
| Services | Technical infrastructure: API communication, authentication transport, credential/settings persistence, diagnostics | No UI state, navigation, or presentation logic |
| Models | Typed data representation, normalization, and validation according to the API contract | No network requests, storage access, or UI logic |

A controller is an orchestrator, not a place to accumulate unrelated responsibilities. A smart controller must not become a God Controller.

Models may be shared across layers. Controllers use injected services; services do not depend on controllers or the UI. Reusable presentation widgets should receive data and callbacks rather than initiate business operations themselves.

### 1.3 Server as Single Source of Truth

Kanboard is the authoritative source of projects, tasks, permissions, and server-side business rules. Client-side optimistic updates are provisional and must be reconciled with the actual server state (see section 10).

> **The client orchestrates. The server decides.**

Do not duplicate, override, or assume the effects of Kanboard automatic actions or server plugins. The client must respect the permissions and results returned by Kanboard.

### 1.4 Pragmatic Layered Architecture

Start with the four established layers. Introduce additional repositories, use cases, interactors, interfaces, or other architectural abstractions only when a concrete requirement justifies them.

Favor high cohesion, low coupling, testability, and clear responsibilities. Avoid both monolithic code and speculative abstractions. The architecture shall be extensible without implementing hypothetical features in advance.

### 1.5 Intended Scope and Least Privilege

The app is intended for everyday task and project management, including future project-level management permitted by Kanboard (e.g. permissions and automatic actions). It is not an instance administration client. Use the User API exclusively in the app; global Application API credentials and accounts with the application role `app-admin` are prohibited. The isolated test seeder is not subject to the client restriction. Validate the role on activation; suspend access if administrator privileges are detected later. See document 01.

### 1.6 Maximum Protection by Default

Destructive operations shall be disabled by default and require explicit, granular opt-in per configured connection and confirmation for each execution. Newly introduced destructive capabilities remain disabled after updates. Non-destructive alternatives (e.g. closing a task) are preferred. Enforce the policy in business logic as well as UI; server authorization remains mandatory. Apply the same rules to extensions.

## 2. Folder Structure

### 2.1 Application Source (`lib/`)

The following is an illustrative target structure that evolves with the implementation. It is not a list of files to generate during the initial scaffold.

```text
lib/
├── main.dart                         # Entry point and bootstrap
├── app.dart                          # Root widget, MaterialApp, localization, theme, global state
├── core/
│   ├── constants/
│   │   └── kanboard_colors.dart      # Upstream standard task color definitions
│   └── theme/
│       └── app_theme.dart            # Central Material 3 Light and Dark themes
├── l10n/
│   ├── app_en.arb
│   └── app_de.arb
├── models/
│   ├── auth_credentials.dart
│   ├── kanboard_instance.dart
│   ├── kanboard_project.dart
│   ├── kanboard_column.dart
│   ├── kanboard_task.dart
│   ├── kanboard_user.dart
│   └── app_settings.dart
├── services/
│   ├── auth_storage_service.dart
│   ├── kanboard_api_service.dart
│   ├── settings_storage_service.dart
│   └── diagnostic_log_service.dart
├── controllers/
│   ├── auth_controller.dart
│   ├── instances_controller.dart
│   ├── projects_controller.dart
│   ├── board_controller.dart
│   └── settings_controller.dart
├── screens/
│   ├── login_screen.dart
│   ├── projects_screen.dart
│   ├── board_screen.dart
│   └── settings_screen.dart
├── widgets/
│   ├── board_column_widget.dart
│   ├── task_card_widget.dart
│   ├── task_form_sheet.dart
│   └── error_banner_widget.dart
└── extensions/
    └── demo_countdown/               # First reference extension, planned for M4
```

The example names shall be refined where a clear upstream naming correspondence exists (see section 5.6). Additional models, screens, widgets, services, and extension files are introduced when needed by the actual feature specifications.

Keep `main.dart` focused on bootstrapping and initial dependency wiring. Keep the root application widget in `app.dart` so it can be instantiated in tests with controlled dependencies without executing the entire production bootstrap.

Global preferences (language and theme) are distinct from instance-specific configuration (connection details, credentials, and extension activation). State ownership and persistence are specified in document 02.

### 2.2 Test Structure

```text
test/
├── specification/                    # Independently designed requirement-based tests
├── implementation/                   # Implementation-informed tests
├── fixtures/                         # Shared synthetic test data where appropriate
└── integration/                      # Proposed organization for real Kanboard API tests
    ├── infrastructure/               # Container startup and seeding
    └── fixtures/                     # Versioned synthetic server fixtures
```

The `specification/` and `implementation/` directories are binding conventions. The exact organization and runner for real-server and device integration tests will be established when those tests are implemented (see section 7.9). A Flutter device-level integration suite may require a separate top-level `integration_test/` directory; technical conventions for each test type shall take precedence over the illustrative tree.

> **The directory structure evolves with the implementation.**

Do not create empty files, speculative interfaces, or unused directories merely to match the target structure.

## 3. File Size & Complexity Rules

Avoid monolithic files that mix responsibilities, but also avoid unnecessary fragmentation into tiny files.

| Layer | Indicative target size | Mandatory review threshold |
| --- | ---: | ---: |
| `models/` | 40–80 lines | 120 lines |
| `services/` | 100–200 lines | 250 lines |
| `controllers/` | 120–200 lines | 250 lines |
| `screens/` | 80–150 lines | 200 lines |
| `widgets/` | 80–160 lines | 220 lines |

These are guidelines, not minimum sizes or hard limits. Generated code is exempt. Crossing a review threshold requires examining whether the file contains unrelated responsibilities or excessive complexity. Keeping a larger cohesive file is acceptable if the decision is justified during feature acceptance or code review.

Prefer splitting by domain or responsibility when services grow substantially or controllers manage unrelated functions. Extract meaningful UI sections when layout becomes difficult to understand. Do not split working code solely to satisfy a numerical size limit.

Review the following qualities before deciding whether to split:

- Single responsibility and internal cohesion.
- Readability and complexity.
- Low coupling and clear interfaces.
- Testability.
- Avoidance of duplication.
- Meaningful reuse.

> **Split by responsibility, not by line count. Keep related code together. Separate unrelated responsibilities. File size is a review signal, not a quality metric.**

## 4. The Five Golden Rules of Flutter Coding

### 4.1 Strict Dependency Direction & Dependency Injection

Dependencies flow downward through the architecture. Models are shared data structures that can be imported directly by higher layers.

| Importing layer | Controllers | Services | Models |
| --- | --- | --- | --- |
| Screens / Widgets | Allowed | Not allowed | Allowed |
| Controllers | — | Allowed | Allowed |
| Services | Not allowed | — | Allowed |
| Models | Not allowed | Not allowed | — |

Components may use appropriate shared foundations in `core/` without introducing upward dependencies. Within a layer, keep dependencies focused and avoid cycles.

Prefer constructor-based dependency injection wherever practical. For example, a `BoardController` receives its API service rather than constructing it internally. This allows controlled test doubles and avoids unnecessary reliance on a global service locator or dependency injection framework. Introduce an explicit interface where it provides an actual benefit, not automatically for every class.

**Data Down, Events Up.** Reusable presentation widgets receive typed data through their constructors and report user interactions through callbacks. Prefer keeping these widgets independent of controllers and services; parent widgets or screens connect events to the appropriate action. Local visual actions and local form state may be handled in the UI itself.

Avoid excessive callback forwarding solely to satisfy a rule. The boundaries and direction of responsibility are more important than mechanical uniformity.

### 4.2 Readable Widget Composition & Nesting

A depth of three to four widget nesting levels inside a `build()` method is an orientation, not a hard limit. Avoid deeply nested layouts and long anonymous builders in widgets such as `ListView.builder`, `PageView.builder`, and `DragTarget`.

Extract substantial logical UI sections into clearly named components. Prefer private widget classes over extensive widget-builder helper methods where appropriate. Leave trivial standard widgets inline when doing so improves readability.

> **A build() method should describe the structure of the UI, not bury it in implementation details.**

### 4.3 State Management with Flutter Built-In Mechanisms

Start with Flutter's built-in state management facilities:

| State type | Examples | Ownership |
| --- | --- | --- |
| Local UI state | Form inputs, visual menu state, active drag interaction | Widget state, using `StatefulWidget` and `setState()` where appropriate |
| Application state | Projects, tasks, board state, loading and API errors | Responsible controller |
| Global application state | Theme, language, active Kanboard instance | Appropriate settings, authentication, or instance controller |

Use `ChangeNotifier` for reactive controllers and `ListenableBuilder` to connect relevant UI components to state changes. Controllers publish state changes without knowing which widgets display their state. Prefer targeted rebuilds; do not duplicate authoritative application state in multiple widgets.

Initially, do not introduce Provider, Riverpod, BLoC, a dependency injection framework, or state-management code generation such as `build_runner`. This does not prohibit standard Flutter tooling, including localization generation. Reevaluate the use of additional packages only when a concrete need arises and the decision has been documented and approved.

### 4.4 Defensive JSON Parsing

Normalize valid API representations according to the verified Kanboard API contract. For example, an integer field may need to accept both a JSON integer and a numeric string when the API supports both.

Distinguish between required, optional, and defaulted fields:

| Field category | Required behavior |
| --- | --- |
| Required | Validate; report invalid or missing values as controlled parsing failures |
| Optional | Accept absence or null only where the API contract allows it |
| Documented default | Apply a default only where the API contract defines it |

Never silently substitute arbitrary values, such as defaulting a missing or invalid required task ID to zero. A fabricated value can hide data corruption and lead to incorrect API operations.

Model parsing failures shall be handled in the service/controller flow and presented through an understandable, localized UI error (e.g. "The server response could not be processed"). Keep the application operational and prevent invalid data from becoming actionable state. Record only sanitized technical information (see section 8), never raw confidential payloads.

Add tests for valid alternative representations, missing fields, invalid values, and relevant boundary cases. The precise field contracts and handling of partially invalid collections are defined in documents 01 and 02.

> **Be tolerant about representation, but strict about meaning. Never silently replace invalid required data with fabricated values.**

### 4.5 Widget Extraction & Reuse

Widget composition is encouraged; a separate source file for each widget is not required.

Use existing Flutter widgets directly when possible. For a larger form or card, keep cohesive, private sub-widgets in the same file if that improves readability. Promote a component to its own file when its independent responsibility, complexity, testability, reuse, or architectural boundary justifies this decision.

For example, a simple user dropdown may remain part of the task form. A common user selector used by several features may justify a standalone widget. An extension-specific group selector belongs within its extension even if used only once.

> **Extract widgets based on responsibility, reusability, complexity, and architectural boundaries — not merely on size or nesting depth.**

## 5. Naming & Style Conventions

| Element | Convention | Example |
| --- | --- | --- |
| Files and directories | `snake_case` | `board_controller.dart`, `group_assign/` |
| Classes, enums, types | `PascalCase` | `BoardController`, `TaskPriority` |
| Enum values | `camelCase` | `highPriority` |
| Variables, methods, parameters | `camelCase` | `assignableUsers`, `moveTaskOptimistically()` |
| Constants | `camelCase` | `maxLogFileSize` |
| Private members and classes | Leading underscore | `_isLoading`, `_CardFooter` |
| Test files | `snake_case` with `_test.dart` suffix | `board_controller_test.dart` |

### 5.1 English as Development Language

Use English for identifiers, comments, technical documentation, and test descriptions. English is the preferred language for community development communication. User-facing text is localized as specified in section 11.

### 5.2 Automated Formatting & Linting

Follow the official [Effective Dart style guide](https://dart.dev/effective-dart/style). Use `flutter_lints`, the Dart formatter, and the Flutter analyzer. Use const constructors where appropriate. Do not introduce a competing custom formatting style.

Typical development checks:

```bash
dart format .
flutter analyze
flutter test
```

CI shall check formatting without silently rewriting submitted code.

### 5.3 Meaningful Naming

Choose descriptive identifiers that reflect responsibility. Prefer `selectedProject` over `selPrj`, `assignableUsers` over `usrArr`, and `refreshBoard()` over `doRefresh()`. Established technical abbreviations such as ID, URL, and API are acceptable in the appropriate Dart casing.

### 5.4 Meaningful Comments

Explain why a decision or non-obvious operation is necessary, rather than restating the code. Document relevant assumptions and public contracts.

Example:

```dart
// Refresh server state because Kanboard automatic actions
// may modify additional task properties after a move.
await refreshBoard();
```

### 5.5 Explicit Public Contracts

Public methods shall have explicit return types, and public interfaces shall make their expectations clear. Use local type inference where it improves readability.

### 5.6 Naming Alignment with Upstream Kanboard

Where a clear semantic correspondence exists between Kanboard Modern-UI and upstream Kanboard, prefer established Kanboard terminology for file names, class names, methods, and domain concepts, while respecting Dart naming conventions.

Naming alignment must not introduce artificial architectural dependencies or force a one-to-one mapping between the PHP server implementation and the Flutter client.

Retain established domain concepts such as task, project, column, swimlane, and assignee instead of inventing synonyms. Verify actual upstream names and responsibilities before adopting corresponding names. Client-specific concepts such as application settings, credential storage, diagnostics, and presentation widgets are named according to their own responsibilities.

### 5.7 Dart Documentation Comments & Generated Reference

Documentation comments are a binding code convention from M0. Follow [Effective Dart: Documentation](https://dart.dev/effective-dart/documentation) and use Dart's native `///` syntax for documentation comments. Use ordinary `//` comments to explain non-obvious implementation decisions (see section 5.4).

| Declaration | Documentation requirement |
| --- | --- |
| Public classes, types and interfaces | Required; explain their responsibility and relevant invariants |
| Public methods, functions, constructors and other public members | Required for non-overriding declarations; describe the contract and behavior |
| Extension points, hooks and their typed contracts | Required; explain inputs, outputs, constraints and lifecycle |
| Private classes and methods | Document when their behavior, complexity or contract is non-trivial |
| Overrides of documented members, including Flutter lifecycle methods | Inherit the existing contract; document additional behavior or deviations when relevant |
| Generated code | Exempt from manual documentation requirements; do not modify generated source solely to satisfy documentation lints |

Write documentation in English. Use a concise summary followed, where useful, by constraints, parameter semantics, return behavior, side effects, errors, asynchronous behavior and usage examples. Dart's typed declarations already convey types; avoid redundant type annotations in documentation and comments that merely repeat names or signatures. Use Markdown formatting and Dart documentation references such as `[taskId]` and `[KanboardTask]` when they resolve in context.

Illustrative example (not a prescribed class or API signature):

```dart
/// An operation that retrieves a task within one authenticated connection.
abstract class TaskReader {
  /// Retrieves the task identified by [taskId].
  ///
  /// The task must be accessible to the authenticated user. Server-side
  /// permissions remain authoritative.
  Future<KanboardTask> getTask(int taskId);
}
```

Never include actual credentials, confidential server data, personal information or private endpoint details in documentation or examples. Use synthetic data when illustrating a contract.

#### Documentation linting

During M0, augment the existing Flutter lint configuration in `analysis_options.yaml`:

```yaml
linter:
  rules:
    slash_for_doc_comments: true
    public_member_api_docs: true
```

Merge these settings into the existing configuration rather than replacing the Flutter lint baseline. Include these rules in the normal local and CI analyzer checks. Verify that missing or incorrectly formatted documentation produces an actionable finding and that the required quality gate rejects such findings. Do not blanket-disable these rules to obtain a passing analysis result. Any necessary narrow exception for generated or external code must be documented and reviewed.

#### Automated reference documentation

Use the Dart SDK's native [dart doc](https://dart.dev/tools/dart-doc) generator. No additional documentation-generator dependency is required. Once the scaffold and dependencies are available, verify the reference-generation workflow against the actual Flutter project.

```bash
flutter pub get
dart doc .
```

The default HTML output directory is `doc/api/`. Generated reference output is a derived artifact, not a second manually maintained source of truth. Do not commit generated output to the production source tree by default. Keep the source comments current when public contracts change.

Automated reference generation and publication (for example via GitHub Pages) are later Roadmap features. Prioritize a useful reference for community contributors and extension authors. Do not require a published HTML site for the first interactive board release; meaningful source documentation and its lint checks are mandatory from M0.

> **Document public contracts from day one. Explain behavior and constraints, not just syntax. Generate reference documentation from the source rather than maintaining a parallel manual API reference.**

## 6. Third-Party Dependencies & License Policy

### 6.1 License Preference Policy

The project is published under the MIT License and aims for free, open-source distribution across supported platforms. Prefer permissively licensed dependencies and minimize unnecessary dependencies, restrictive licensing obligations, and vendor lock-in.

| Category | Examples | Treatment |
| --- | --- | --- |
| Preferred | MIT, BSD-2-Clause, BSD-3-Clause, Apache-2.0, ISC, Zlib, CC0-1.0, Unlicense | Eligible after normal technical and license-compliance review |
| Component-specific permissive terms | Unicode, ICU and comparable notices | Document the applicable terms and how the project meets them before acceptance. |
| Copyleft review | LGPL, MPL, EPL and similar licenses | Require explicit maintainer approval for the specific use after reviewing compatibility and obligations. |
| Avoid where practical | GPL, AGPL | Prefer a suitable permissive alternative. Require explicit maintainer approval after a detailed compatibility and distribution review. |
| Unknown or ambiguous terms | Missing, conflicting or unclassified declarations | Resolve the terms and apply the relevant category before acceptance. |
| Excluded | Proprietary, non-commercial, SSPL, BSL, Commons Clause, and comparable restrictive terms | Not permitted under the current policy |

These categories express project policy, not a claim that every copyleft license is legally incompatible with an MIT-licensed application. Review the actual license terms, version, integration model, and distribution obligations, and ensure the project's licensing and distribution remain compliant. An approval does not override legal obligations.

Preserve the MIT license for project-authored code. Record third-party terms separately. Public source availability alone does not demonstrate compatibility or satisfy attribution, source or relinking obligations.

Review direct and transitive dependencies according to their actual use.

- **Build and development tools.** Document the version, license, permitted use and evidence for tool-only scope. Check whether the tool contributes code, runtime libraries, templates or assets to the distributed output. Assess the tool itself for its actual use and any redistribution of the toolchain. A build classpath entry alone does not determine the license of the application.
- **Distributed components.** Review everything delivered to users, including native and statically linked code, generated or copied material, fonts and other assets. Check the actual artifact and accompanying documentation for applicable notices, attribution, source and modification requirements. For mixed use, assess the tool and the material it contributes separately. Keep uncertain classifications open until verified.

A server-side Kanboard plugin accessed through an API is not automatically an incorporated client dependency; assess its licensing separately.

> **Permissive open-source licenses are preferred, but copyleft licenses are not categorically excluded. Dependencies must be evaluated based on technical merit, license compatibility, distribution requirements, and the long-term interests of the project.**

### 6.2 Initial Core Package Selection

The following packages are strategically selected candidates, not an unconditional approval of all current or future versions and their dependency trees:

| Package | Intended responsibility |
| --- | --- |
| [http](https://pub.dev/packages/http) | HTTP transport for the Kanboard JSON-RPC API |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) | Secure local credential storage |
| [intl](https://pub.dev/packages/intl) | Localization and date/number formatting |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | Persistent non-confidential app preferences |
| [path_provider](https://pub.dev/packages/path_provider) | Platform-appropriate local storage locations |
| [logging](https://pub.dev/packages/logging) | Central logging foundation |

Use Flutter's built-in facilities, including its localization and theming mechanisms, wherever they satisfy the requirements. Introduce each external package only when the feature needs it. Verify the resolved package version, license, transitive dependencies, platform suitability, maintenance, security, documentation, tests, privacy implications, and replacement cost. New direct dependencies require a documented justification and maintainer approval.

Infrastructure packages should be encapsulated behind the responsible services where practical:

- `http` → `KanboardApiService`
- `flutter_secure_storage` → `AuthStorageService`
- `shared_preferences` → `SettingsStorageService`
- `logging` → `DiagnosticLogService`

Do not create unnecessary wrappers for every package, especially for standard Flutter facilities or straightforward formatting functions. The logging service defines project-specific filtering, sanitization, storage, and rotation; the package alone does not establish compliance.

### 6.3 Automated License Verification Workflow

Run the three license checks through `tool/check_quality.sh` locally and in CI. Keep internal policy, approvals and reviewed inventories under `config/licenses/`. Only the separate root `licenses/` texts and `THIRD_PARTY_NOTICES.md` are Flutter notice assets.

1. **Dart packages.** Pin `very_good_cli` 1.8.0 and its lockfile in a separate tool package. Use its native license allowlist for hosted direct, development, overridden and transitive dependencies of the app and audit tool. Compare the results with the resolved inventory. Fail on missing results, retrieval errors, unapproved licenses or unsupported sources. Verify the Flutter and engine versions and SDK package inventory separately.
2. **Native dependencies.** Compare resolved Gradle component coordinates and build, compile and runtime scopes with the version-controlled Android inventory. Every addition, removal, version change or scope change blocks the check until reviewed, even for preferred licenses. Incomplete resolution must fail. Review the actual terms and affected material, record decisions under §6.1 and update only the approved entries. Never regenerate the baseline automatically to pass a build.
3. **Packaged components.** Inspect the built artifact for native libraries, fonts, bundled assets and notices. Compare the reviewed inventory and content hashes, preserve generated license notices and verify that supplementary notices match the repository. Review changes before updating the reference. The initial check covers the Android debug APK. Check the actual candidate and its applicable graph separately when the build variant or distribution format changes.

Automated comparisons support manual review of license terms, generated or embedded material and recipient access. While automation is being established, documented manual review is sufficient for early Internal App Sharing (IAS) under Strategy 04 §3.1. License compliance remains mandatory. No unresolved compliance issue may be waived by a successful inventory comparison.

The workflow must:

1. Resolve and inspect actual direct and transitive dependency versions, including development/build dependencies and relevant native libraries and bundled components. Document any necessary supplemental checks where a Dart tool cannot inspect native dependencies.
2. Apply the same policy locally and in GitHub Actions, including on dependency updates.
3. Accept preferred licenses only after applicable compliance checks.
4. Block excluded dependencies and unresolved terms. For review-required components, require the evidence and approvals specified in §6.1 for the actual use. Reassess when scope, integration or distribution changes.
5. Record any approved review-required exception narrowly against the verified package/version and license, with approver, date, reason, and decision reference. Reevaluate on version changes; do not globally authorize a whole license class because of one package exception.
6. Make the automated check a required merge status check for the protected `main` branch once established.

Verify the quality gate with controlled positive and negative cases, including a non-approved or unknown license that must cause a failing status. A green check alone is not evidence that the policy is enforced correctly.

### 6.4 In-App Attribution & Open-Source Licenses

Provide a basic, localized About section during M0. Include the app identity and version, project license, links to the source repository and issue tracker, privacy policy, and access to third-party license information as applicable.

**Upstream Kanboard and its creator, Frédéric Guillot, shall receive prominent acknowledgement at the top of both the About and Open-Source Licenses sections, before general third-party library attributions.**

Use a dedicated acknowledgement with links to [Kanboard](https://kanboard.org/) and its [upstream repository](https://github.com/kanboard/kanboard). Explain that this is an independent complementary client, not an official product, fork, or replacement. The source of inspiration and the community's work shall be acknowledged in the README, store listing, and future project website as well.

Provide a lightweight licenses overview that preserves the required order, with access to Flutter's built-in `showLicensePage()` for generated library license information. Do not assume that the automatic Flutter license display fulfills every obligation. Check native libraries, bundled fonts, graphics, other assets, additional attribution requirements, and applicable NOTICE files. Include all required notices.

Maintain the project's own MIT license in the repository. Localize the About section and the license navigation.

## 7. Testing & Quality Assurance Strategy

### 7.1 Testing Philosophy

Tests shall focus on specified behavior, critical paths, technical correctness, error handling, and meaningful edge cases. They must not merely reproduce assumptions present in the implementation.

Prefer independent test design and a test-first approach for specification tests. Test individual atomic functions where their responsibility, complexity, or risk justifies it, rather than mandating a test for every trivial helper. Both specification and implementation tests are complementary parts of the quality strategy.

### 7.2 Specification Tests

Location: `test/specification/`.

Specification tests derive expected behavior from approved requirements, feature specifications, and public contracts, not from the source code of the feature under test. Where practical, they should be created before the implementation.

Test the observable input-output relationship, state transitions, side effects, and expected error behavior at meaningful boundaries. Examples include rejecting insecure connections, correctly interpreting valid API data, and reconciling task movement with authoritative server changes.

Internal refactoring that preserves the specified behavior should not unnecessarily invalidate these tests.

### 7.3 Implementation Tests

Location: `test/implementation/`.

Implementation tests are authored with knowledge of the actual code, normally by the same developer or AI development context that implements it. Cover meaningful functions, component boundaries, technical edge cases, and regressions, including parsing helpers, services, controllers, and relevant widgets.

Maintain these tests as the implementation evolves, without losing relevant behavior or technical coverage.

### 7.4 Independent AI-Assisted Test Development

Use an independent Test Lab: a separate repository or isolated workspace dedicated to specification-test authoring. A dedicated private GitHub remote is permitted for version control, backup and cross-device work. It receives only:

- Approved strategy documents and feature specifications.
- Verified API contracts and agreed public class/method interfaces.
- Synthetic fixtures, necessary test dependencies, and minimal interface stubs.
- Test-authoring instructions (its own appropriate `AGENTS.md` or AI starter package).

The independent test-authoring AI context must not read the production implementation under test, its Git history, or any other material that would reveal implementation-specific expectations. The same AI product, such as Codex, may be used for both roles, provided their contexts are separated and the independence of the test authoring workspace is maintained.

A second repository alone does not guarantee isolation. Verify the actual filesystem and repository access restrictions, rather than relying solely on a prompt asking an agent not to inspect the code.

**Temporary maintainer-approved exception (initial development):** Organizational isolation is permitted to accelerate development towards the first uploadable Android build. The Test Lab may operate under the same OS user account as the development environment, provided separate repositories, workspaces and AI sessions are maintained and all handoffs remain under maintainer control. Technical accessibility alone does not require the test-authoring agent to stop; any inspection or retrieval of production implementation material remains prohibited. Disclose the absence of verified technical isolation in test handoff reports; do not claim technically verified independence. The maintainer will review this exception after the first uploadable Android build has been achieved. Technically enforced isolation remains the intended long-term setup.

Workflow:

1. Define and approve the feature requirements and public contracts.
2. Provide the required material to the independent test-authoring context.
3. Create and review the specification tests independently.
4. Transfer approved tests into the development feature branch under `test/specification/`, preferably in a separate commit before implementation.
5. Verify the expected failing behavior (RED), using minimal compilable stubs if necessary. A failure caused only by a missing import or non-compiling test is not sufficient.
6. Implement the functionality in the actual development repository and add implementation tests (GREEN).
7. Refactor as needed while preserving the approved behavior and maintaining passing tests (REFACTOR).
8. Run CI and perform human feature acceptance.

The independent design process reduces the risk of reproducing the same implementation mistake in code and tests, but does not guarantee that the specification or tests are correct.

The repository setup, AI-session isolation, test transfer process, and practical Git commands shall be described in a separate `HOW-TO-INDEPENDENT-SPECIFICATION-TESTING.md`. Both AI starter packages shall communicate the applicable responsibilities and change-control rules.

### 7.5 Test Integrity & Change Control

| Action | Rule |
| --- | --- |
| Correct production code | Normal development process |
| Extend implementation tests | Encouraged |
| Modify implementation tests during development/refactoring | Permitted if relevant test coverage is preserved |
| Change or remove specification tests | Documented justification and explicit human approval required |
| Change expected domain behavior | Update and approve the underlying specification first, then align tests and implementation |

If a specification test fails and an agent believes the test or specification is incorrect, the agent shall explain the conflict, alternatives, and consequences to the maintainer and await an explicit decision before changing the test or requirement. It must not independently rewrite expectations, delete, skip, weaken, or bypass a test to make the implementation appear correct.

These change-control rules are initially organizational, reinforced through the strategy documents, AI instructions, Git diffs, review, and feature acceptance. They are not a claim that CI automatically detects the validity or authorization of every test change. Additional technical protection of specification tests may be introduced later if justified.

> **Tests must never be modified merely to make a failing implementation pass. Specification tests represent approved requirements and may only be changed or removed with explicit human approval and documented justification.**

### 7.6 Code Coverage

Measure and monitor code coverage as a quality indicator. Do not impose an arbitrary minimum percentage in the initial architecture.

Cover meaningful business logic, critical flows, negative scenarios, and regression cases. A high coverage percentage is not proof of correct behavior.

### 7.7 Manual Acceptance Testing

Maintain two version-controlled checklist types:

- **Feature Acceptance Checklist:** requirements, tests, and manual verification of the implemented feature before merging its branch.
- **Release Acceptance Checklist:** the implemented milestone, cross-feature behavior, regressions, applicable release requirements, and physical-device verification before regular distribution.

The Xiaomi Redmi A5 is the initial physical Android test device. Manual acceptance shall include relevant portrait/landscape interaction, English/German localization, Light/Dark themes, security and network error behavior. The first interactive board release must validate the actual mobile drag-and-drop experience, persistence, rollback, and automatic-action reconciliation.

Automated tests complement, but do not replace, evaluation of usability and manual acceptance.

### 7.8 Continuous Integration & Quality Gates

Introduce GitHub Actions during M0 as early as practical. Set up Flutter, resolve dependencies, check formatting, run static analysis and all applicable automated tests, measure coverage, and execute the license audit as soon as the tooling is validated.

Protect `main` with the applicable required CI status checks and normal feature-branch/pull-request review. Expand build and integration verification as features become available. Regular Google Play releases remain manually approved and uploaded initially.

Maintain separate acceptance criteria for the early runnable scaffold upload through IAS and the subsequent regular releases, as defined in document 04. Do not delay the first IAS upload until all M0 automation is complete, but still apply its required local quality and license-compliance gates.

Typical commands:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

The verification configuration will define the exact commands for coverage and all real-server and device-level integration suites. CI must not silently omit a test group.

### 7.9 Integration Testing

Test types and test-authoring approaches are independent dimensions. Use unit tests, widget tests, and integration tests as appropriate. Independently designed expectations and implementation-informed tests may both contribute to integration coverage.

For true API integration tests, provide a temporary, isolated Kanboard Docker instance with a pinned Kanboard version and a reproducible SQLite test database in GitHub Actions. Use real JSON-RPC interactions and the same HTTPS-only security requirements as the application, with suitable trusted test TLS configuration. Never disable production certificate validation to make integration tests pass.

Use synthetic, version-controlled fixtures (projects, roles, columns, swimlanes, tasks, categories, automatic actions, etc.). Kanboard initializes its own database schema. Prefer a versioned seeder and inspectable fixtures instead of committing a populated binary SQLite database.

#### Two-stage database seeding

| Stage | Responsibility |
| --- | --- |
| 1 — Bootstrap Seeder | Create only the minimal predefined prerequisites for API access: initial administrator access, required API credentials, and essential configuration. Use Kanboard's own initialization mechanisms or direct database access where necessary. |
| 2 — API-Based Fixture Seeder | Populate synthetic accounts, permissions, projects, tasks, and other fixtures through the Kanboard Application API or User API wherever supported. Document exceptions where no suitable API operation exists. |

Bootstrap credentials are disposable, test-only values confined to isolated test infrastructure; they are not production or public demo administrator credentials. The exact bootstrap mechanism and available seeding methods must be verified against the supported Kanboard version.

> **Use Kanboard's Application API and User API wherever possible to populate integration test fixtures. Direct database manipulation shall be limited to essential bootstrap requirements and explicitly documented exceptions where no suitable API functionality exists.**

Each CI run shall have a reproducible initial state; tests shall not depend on unintended mutations by other tests. Discard the temporary container and data after use. The automated test environment must not depend on the public demo or production Kanboard instances.

Milestone scope:

- M0: Initial CI infrastructure and test organization.
- M1: Docker-based Kanboard test environment, two-stage seeding, and first real API integration tests.
- M2: Movement, persistence, failures, server reconciliation, and automatic-action integration tests (e.g. an automatic task color change after a move).
- M3 onward: Extend tests and fixtures with the actual implemented features.

The exact infrastructure layout, Docker configuration, seeder implementation, and test runners are implementation decisions. Keep reusable test setup and synthetic fixture definitions versioned.

## 8. Logging & Diagnostics Strategy

### 8.1 Logging Philosophy

Logging supports debugging, maintenance, and voluntary user-assisted error reporting. It is not a mechanism for observing user behavior.

Use a centralized, structured logging interface with consistent entries. Logs stay local. No external logging, automatic crash reporting, analytics, or automatic transmission.

### 8.2 Log Levels

| Level | Purpose |
| --- | --- |
| DEBUG | Technical details during development |
| INFO | Relevant application events |
| WARNING | Recoverable errors and unexpected conditions |
| ERROR | Failed operations and serious errors |

Persist only WARNING and ERROR entries by default in release builds. The strategically selected foundation is the Dart `logging` package, subject to the normal dependency review. Map these project-level severity conventions to the actual library levels.

### 8.3 Storage, Rotation & Retention

| Limit | Value |
| --- | --- |
| Maximum individual log file size | 256 KB |
| Maximum number of files, including active file | 4 |
| Maximum total log storage | 1 MB |
| Maximum retention | 7 days |

Rotate automatically on reaching the per-file size limit and remove the oldest data as necessary to enforce the total limit. Apply retention cleanup at application startup and during rotation; the implementation shall account for stale entries even when the size limit is not reached. Provide a manual deletion option.

Logs are stored locally in an appropriate app-private location, not in public shared storage. Retention and deletion operate within the limits of the application lifecycle; the app is not expected to run indefinitely in the background solely to clean its logs.

### 8.4 Privacy & Data Sanitization

Only allow the information necessary for technical diagnosis.

| Permitted examples | Prohibited examples |
| --- | --- |
| Timestamp, app version, severity | Passwords, tokens, authorization headers |
| API method name, HTTP status code | Server URLs, usernames |
| Error category, model type, field name | Task and project names, descriptions, comments, personal information |
| Expected/received data type | Complete API requests or responses |
| Sanitized technical details | Confidential user or business data |

Sanitize or construct safe diagnostic information **before writing or otherwise outputting it**, not only at export time. Apply the rule to all log levels and extensions. Avoid directly dumping untrusted exception messages or response payloads.

Example:

```text
[ERROR] JSON parsing failed
API method: getAllTasks
Model: KanboardTask
Field: id
Expected type: integer
Received type: null
```

Only predefined, developer-controlled technical identifiers may be
included in diagnostic logs.

User-defined or dynamically generated field names, metadata keys,
and labels must not be logged verbatim, as they may contain
personal or confidential information.

This restriction also applies to all client extensions and
plugin-specific API responses.

Example:

```text
[ERROR] Invalid plugin metadata
Field: <dynamic field omitted>
Expected type: integer
Received type: string
```


### 8.5 User-Facing Diagnostics

Provide a localized, theme-aware Diagnostics section as a later enhancement:

- **View diagnostic logs** — inspect locally stored diagnostic information.
- **Export diagnostic report** — preview the sanitized report before voluntarily sharing it.
- **Report an issue** — open the project's GitHub issue tracker.
- **Clear diagnostic logs** — delete local diagnostic logs.

The initial logging implementation does not require the entire diagnostics interface to be complete.

### 8.6 GitHub Issue Integration

Provide a suitable issue template in the repository, a link to the issue tracker, and a way for users to manually attach or paste the reviewed diagnostic report. Warn users that published GitHub issues are publicly visible and that they must not include confidential information.

No GitHub credentials inside the app, automatic issue creation, or automatic upload of diagnostic data.

### 8.7 Implementation Milestones

| Milestone | Scope |
| --- | --- |
| M0 | Central logging interface and privacy rules |
| M1 | Local persistence, rotation, retention, and cleanup |
| M2 | Diagnostics for optimistic updates, rollback, and server reconciliation |
| Later enhancement | Diagnostics UI, preview/export, and issue-reporting convenience |

### 8.8 Binding Architectural Principle

> **Diagnostics are local by default, privacy-preserving by design, bounded in size and retention, and shared only through explicit user action.**

## 9. Extension Architecture

### 9.1 Core Independence

Kanboard Modern-UI must operate against an unmodified standard Kanboard installation within its implemented feature scope. No client extension is a prerequisite for core functionality.

Distinguish between a **Kanboard plugin** (server-side extension) and a **client extension** (Flutter-side support for additional capabilities). Passive compatibility with server-side changes does not require a client extension (see section 10).

### 9.2 Compile-Time Integration, Runtime Activation

Community-contributed client extensions are integrated at compile time, reviewed, and shipped as part of normal application releases. The same application build may activate different extensions for different connected instances.

No separate plugin store, runtime download of executable code, or separately installed client-side plugins.

### 9.3 Extension Activation & Capability Detection

Activation is connection-specific, not global, including different accounts on the same server. Each extension defines read-only capability detection, compatibility requirements and feature availability. Prefer the conventional `get<PluginNamespace>Info` procedure (exact technical namespace), with API version and capabilities where available; existing read-only procedures may suffice. Manual activation is a fallback, not proof of compatibility. Do not require a plugin inventory API. Separate requested activation from runtime availability.

An installed plugin does not necessarily mean that its functionality is available to the authenticated user. Manual activation shall not override server permissions or cause core functionality to fail. The exact detection and activation mechanisms remain to be investigated against the API and actual server plugins.

### 9.4 Extension Isolation

Extensions shall respect the established architecture, and apply the same testing, review, security, privacy, localization, theme, and license requirements as the core.

Missing, unsupported, or failing extensions shall degrade gracefully without rendering the core application unusable. Inactive extensions do not expose irrelevant UI. Keep activation and state isolated by connected Kanboard instance.

### 9.5 Extension Points

Potential extension points include:

- Additional JSON-RPC methods and capability discovery.
- Extra information on task cards or in the board UI.
- Task editor inputs and user actions.
- Extension-specific instance settings.
- Additional data and synchronization hooks.

Provide a shared, typed hook registry architecture for UI contributions, action contributions and behavior policies. Define stable names, typed contexts/results and deterministic ordering/conflict handling as hooks are introduced. All extensions use the same JSON-RPC transport, authorization, privacy, mutation and reconciliation policies. Behavior hooks may adapt presentation and interaction to verified server rules, not replace those rules or override security-critical core services. Introduce concrete hooks incrementally; do not build a speculative framework or empty interfaces in advance.

### 9.6 Community Contributions

Developers may contribute client extensions through the normal GitHub issue, feature branch/fork, pull request, test, code review, and release process. The maintainer reviews integration into the official client, subject to the same quality gates as core changes.

### 9.7 First Reference Implementation — Demo Reset Countdown

The first reference extension will support the planned public Kanboard demonstration instance.

A dedicated server-side Kanboard plugin displays a countdown until the next reset and exposes the authoritative next-reset time through a minimal additional JSON-RPC method. The reset process, server UI, and Flutter extension use the same authoritative schedule. The client extension provides a localized, theme-aware countdown display and handles absent or unavailable capability gracefully.

This is a small, concrete first use case for compile-time integration, instance-specific activation, capability discovery, API extension, UI composition, and error isolation. Do not hard-code bespoke extension behavior into the core merely because it is the first reference implementation.

The future server plugin name, API method, response contract, reset interval, and infrastructure setup remain open. Document the demo setup separately in `SETUP-KANBOARD-DEMO.md`.

The public demo itself uses the standard secure Kanboard client flow. It offers an optional built-in demo entry point, with public Project Manager, Project Member, and Project Viewer accounts, a clear public-data/reset warning, and no public administrator access. Use real API calls, not mock or special demo business logic. Unavailability of the demo does not prevent use of private instances.

Later reference candidates include the maintainer's SortBoardByDates (behavior hooks and server-enforced sorting), DelegateTask (action hooks and explicitly verified server authorization), Group Assign and selected mobile-appropriate AdvancedCardOptions capabilities. These are Roadmap candidates, not initial implementation requirements.

### 9.8 Implementation Milestones

| Milestone | Scope |
| --- | --- |
| M0–M3 | Preserve extension readiness through clean architecture; no speculative full extension framework |
| M4 | Implement the extension framework based on the Demo Reset Countdown reference use case; demo infrastructure and entry point |
| M5 onward | Additional extensions such as Group Assign, subject to actual requirements |

The demo infrastructure may be prepared independently earlier. Neither the demo nor the extension framework is required for an early IAS scaffold or first interactive board release.

### 9.9 Binding Architectural Principle

> **Kanboard Modern-UI follows a compile-time integration and runtime activation model for client extensions. Extensions complement upstream Kanboard functionality without compromising core application independence, security, stability, or maintainability. Extension points shall be introduced based on concrete requirements rather than speculative future needs.**

## 10. Server Reconciliation

### 10.1 Server as Single Source of Truth

The server determines the authoritative data state, permissions, validation, business rules, and the effects of server-side plugins and automatic actions. The client shall not locally simulate these rules as a substitute for the server.

### 10.2 Optimistic Updates & Server Reconciliation

Keep the user experience responsive through optimistic updates where appropriate. After a user-initiated mutation (e.g. moving a task), send the real API request, handle the response, and reconcile the provisional local state against the authoritative server state.

```mermaid
flowchart TD
    A[User initiates task movement] --> B[Optimistic UI update]
    B --> C[Kanboard API request]
    C --> D{Server outcome known?}
    D -->|Confirmed success| E[Retrieve authoritative server state]
    D -->|Confirmed failure| F[Handle error and roll back as appropriate]
    D -->|Uncertain outcome| G[Reconcile before making assumptions]
    F --> E
    G --> E
    E --> H[Update local state]
    H --> I{Material deviation from expected outcome?}
    I -->|Yes| J[Provide actionable user feedback]
    I -->|No| K[Update silently]
```

A failed or ambiguous network request does not necessarily mean the server made no changes. Do not assume an unsuccessful response always permits a simple rollback or automatic repeat of a mutation. The precise failure, retry, concurrency, and reconciliation rules belong to documents 01 and 02.

After each successful mutation perform an obligatory read-only reconciliation; no unconditional third call or arbitrary fixed delay. Establish the timing and scope through real-server tests. Serialize conflicting writes per board through reconciliation. An uncertain outcome must not trigger a blind write retry. A local state rollback never means a compensating server mutation. Foreground polling is independent of post-mutation reconciliation; see documents 01 and 02.

### 10.3 Passive Plugin Compatibility

Out-of-the-box support for observed effects of server-side automatic actions and plugins shall be provided for data exposed by supported API fields, even when no corresponding client extension exists.

Examples include a change of task color, priority, assignee, category, column, swimlane, or project. Active support for plugin-specific functionality through dedicated client extensions is a separate concern (section 9).

### 10.4 Non-Disruptive UI Updates

Perform reconciliation in the background where appropriate. Preserve the current board context, focused column, and scroll position whenever practical, rather than visibly reloading the entire board or moving the user unexpectedly.

### 10.5 Testing Requirements

Include reconciliation in specification tests, implementation tests, and real-server integration tests from M2. A concrete test case must cover a task whose color is changed by a configured server-side automatic action after a move. Cover task relocation and ambiguous or failed request outcomes as their contracts are defined.

### 10.6 Actionable Reconciliation Feedback

When the actual state materially differs from the user's expected outcome, provide understandable, localized feedback rather than allowing a task to disappear without explanation.

For minor changes such as color, priority, category, or assignee, silent reconciliation is normally sufficient. When a task has landed in a different column, swimlane, or project, or is no longer retrievable, explain the observed outcome.

| Observed outcome | User feedback |
| --- | --- |
| Moved to a different column | Identify the verified destination and offer navigation to the task where accessible |
| Moved to a different swimlane | Identify the verified destination and offer navigation |
| Moved to a different accessible project | Offer to open the destination project and locate the task |
| Task no longer retrievable or accessible | Explain the known situation; do not speculate about its location or expose inaccessible data |

If possible, navigation takes the user to the task itself, not just the destination project. Never automatically switch the project or column without the user's choice.

Do not infer that a missing task is necessarily moved or deleted. Distinguish an observed state from a presumed cause. Do not attribute a change to an automatic action or plugin unless the available evidence supports that attribution; other concurrent server changes may produce the same result.

The concrete feedback component (e.g. snackbar or dialog), navigation behavior, and destination lookup are specified in documents 01–03.

> **Users must not lose track of a task due to unexpected server-side changes (e.g., triggered by Kanboard automatic actions or server-side plugins). When reconciliation reveals that a task has moved beyond the user's expected destination, the application shall provide actionable feedback and, wherever the destination is known and accessible, offer direct navigation to the task. Navigation shall remain under the user's control.**

### 10.7 Binding Architectural Principle

> **The client orchestrates. The server decides. Optimistic client-side updates shall always be reconciled with the authoritative server state. Server-side business logic, automatic actions, and plugin-induced data changes must not be duplicated or overridden by the client.**

## 11. Internationalization & Theming

### 11.1 Internationalization from Day One

Support English and German from M0 using Flutter localization with ARB resources (e.g. `app_en.arb` and `app_de.arb`).

- Use Flutter's standard locale resolution for System default. Respect the device's ordered language preferences. Keep English first in the generated supported locales so it is the fallback when no match is available.
- Offer a persistent global language selection. Show the localized System default option first, followed by the languages available in the generated supported locales. Sort a separate display list alphabetically by each language's native name (autonym), independently of the current UI language. Keep Flutter's resolution order unchanged.
- Distinguish regional variants when needed, for example Português (Brasil) and Português (Portugal), both under P. Ignore decorative flags when sorting.
- Use 🌐 for the language menu entry. The initial picker shows 📱 System default, 🇩🇪 Deutsch and 🇬🇧 English. Keep the text labels accessible and exclude decorative emoji from screen reader announcements.
- Apply language changes immediately, without restarting the application.
- Keep all translatable user-visible strings in localization resources, including errors, diagnostics navigation, About, and extension UI.
- Allow additional language resources through community contributions.
- Do not translate user-authored Kanboard content (task titles, descriptions, comments, project and column names, or categories).

Code and technical documentation remain in English. Include both languages in relevant manual acceptance; introduce an appropriate CI check for missing translation keys as the localization workflow matures.

### 11.2 Theming from Day One

Use Material 3 and centralized Light and Dark theme definitions from M0.

- Support System default / Light / Dark.
- Follow the device theme by default.
- Persist the selection as a global application setting, independent of the connected instance.
- Apply theme changes immediately without restarting.
- Use centralized theme values for app UI instead of scattered hard-coded UI colors.
- Test readability and interaction in both themes.

Keep language and theme settings independent of server-specific configuration.

### 11.3 Kanboard Task Colors & Visual Consistency

The Kanboard server is authoritative for task color assignments. Colors may carry meaning, especially when configured through automatic actions.

Use the original Kanboard standard color identifiers, established color names and translations, and corresponding upstream color values. Verify the actual palette, labels, and available color information against the upstream source/API before implementation. Apply consistent color names and values across task cards, dropdowns, and other color selectors.

The app's own design shall provide appropriate text, outline, background, and control contrast with Kanboard task colors in both Light and Dark themes. Full-card coloring is the default; an alternative accent-strip style shall be configurable per connection. Both preserve upstream color identity. Do not introduce a new arbitrary task palette or unnecessarily modify upstream colors. The exact representation and contrast rules belong to document 03.

Potential custom palettes or modified colors supplied by server plugins are outside the initial scope. Investigate actual support and API availability only when required.

> **Kanboard Modern-UI shall preserve upstream Kanboard's task color identifiers, established color names, and original color values. Color selection controls and task representations shall remain consistent with upstream Kanboard. The application's own visual elements shall ensure appropriate readability and contrast in both light and dark themes without unnecessarily altering the original task colors.**

### 11.4 Extension Compliance

Client extensions use the same localization architecture, global language selection, and centralized theme system as the core. They must not introduce independent theme settings or bypass localization.

### 11.5 Implementation Milestones

Internationalization, Material 3 themes, and persistent global language/theme settings are foundational M0 requirements. Complete them before accepting M0. A separately planned early Internal App Sharing scaffold may precede full M0 acceptance.

### 11.6 Binding Architectural Principle

> **Internationalization and theming are foundational architectural requirements, not optional enhancements. All user-facing application components, including client extensions, shall support localization and the application's centralized theme system from their initial implementation.**

## 12. Security & Privacy by Design

### 12.1 Secure by Default

The application enforces HTTPS-only communication, including local networks. It shall not provide an insecure compatibility mode or permit cleartext fallback.

- Require a valid, trusted TLS certificate and full certificate/hostname validation.
- Reject HTTP URLs before credentials or confidential information are transmitted.
- Reject HTTPS-to-HTTP redirects and prevent credentials from being exposed to unintended destinations.
- Do not allow the user to ignore certificate failures.
- Enforce these requirements in the API client, not only in the setup UI.

Support for trusted private CAs, if needed, remains a separate technical question; it must not weaken certificate validation.

### 12.2 Credential Management

Manage sensitive credentials through the designated `AuthStorageService`, using `flutter_secure_storage` subject to platform-specific verification.

- Store credentials and API tokens securely and separately from ordinary preferences.
- Scope credentials to the correct Kanboard connection/instance.
- Never commit confidential credentials or private keys to source control.
- Never expose credentials in log output, raw diagnostic reports, or error messages.
- Minimize unnecessary propagation and retention of credential material by application components.

Centrally configured public demo credentials are deliberately public and may be supplied by the app. They are not confidential credentials and must never include demo administrator access. Synthetic test credentials are confined to test infrastructure.

Document 02 defines the detailed storage and instance lifecycle rules.

### 12.3 Direct Communication & Data Sovereignty

Kanboard functionality communicates directly with the user's configured Kanboard instance via trusted HTTPS. There is no developer-operated intermediary backend, no additional developer-side user account, and no forwarding of business data to unrelated third parties.

The optional public demo is a normal Kanboard instance accessed by the same client, not a required application backend.

### 12.4 Local Data & Privacy

Minimize locally stored data and only retain what the application requires.

| Data category | Storage policy |
| --- | --- |
| Credentials and tokens | Secure storage as specified in section 12.2 |
| Global language/theme and non-confidential preferences | Local persistent settings |
| Instance configuration | Instance-specific storage; separate sensitive credential material |
| Projects, tasks, columns, swimlanes, categories, users, and other business data | Temporary, volatile in-memory state only |
| Diagnostics | Sanitized local logs, bounded by section 8 |

#### Volatile business data caching

Use in-memory caching and application state to avoid unnecessary repeated API calls while the app is actively used. Persistent caching of business data is not part of the initial architecture; secure storage is not a general-purpose business data cache. Initial offline functionality is out of scope.

Discard temporary project and task data when the application actually moves into the background or terminates, wherever technically possible. Narrow exceptions are temporary state required to finish already initiated operations and one active editing draft plus its necessary original snapshot, in RAM only; see document 02 for retention rules. Reload the needed authoritative state after returning to active use. Temporary UI interruptions must be distinguished from actual backgrounding according to the verified platform lifecycle. Keep the shortest practical cache lifetime.

The detailed cache invalidation, asynchronous request lifecycle, instance switching/removal, retention, and reload behavior belong to document 02. Do not allow an outdated request to unintentionally repopulate discarded or unrelated instance state.

Protect sensitive content from unintended exposure through operating system recent-apps previews when the application goes into the background. The platform-specific method shall be verified. Releasing objects in a managed runtime does not guarantee physical memory erasure, and abrupt process termination may prevent cleanup callbacks; the app shall not claim guarantees beyond what the platform actually provides.

> **Project and task data shall be cached exclusively in volatile memory for the shortest practical duration. Persistent caching of business data is not part of the initial architecture. Temporary business data shall be discarded when the application enters the background or terminates, wherever technically possible, subject only to the explicitly bounded exceptions in document 02. Sensitive application content shall also be protected from unintended exposure through operating system application previews.**

Any future persistent/offline business-data cache would require a separate, approved security and architecture decision.

### 12.5 No Tracking, Advertising or Telemetry

The app shall not contain advertising, tracking, external analytics, external telemetry, automatic crash-reporting services, or monetization of user data. It remains free and open source.

The same obligations apply to third-party dependencies and all future client extensions. Review actual data flows and any platform or store declarations before release. Voluntary manual diagnostic sharing follows section 8.

### 12.6 Security Communication

Proactively display the agreed localized HTTPS requirement when the user adds a Kanboard instance, before a connection attempt.

**English — Secure connection required**

> To protect your credentials and project data, Kanboard Modern-UI exclusively supports HTTPS connections with a valid, trusted certificate. This follows Kanboard's official security recommendations.

[Official Kanboard security recommendations](https://docs.kanboard.org/v1/api/#security)

**Deutsch — Sichere Verbindung erforderlich**

> Zum Schutz deiner Zugangsdaten und Projektdaten unterstützt Kanboard Modern-UI ausschließlich HTTPS-Verbindungen mit einem gültigen, vertrauenswürdigen Zertifikat. Dies entspricht den offiziellen Sicherheitsempfehlungen von Kanboard.

[Offizielle Kanboard-Sicherheitsempfehlungen](https://docs.kanboard.org/v1/api/#security)

Explain connection failures in understandable, localized messages, including HTTP URLs, expired or untrusted certificates, and hostname mismatches. Do not display secrets or raw confidential server responses.

### 12.7 Security Testing

Include automated and appropriate manual tests for the security requirements as the relevant features are implemented:

| Test scenario | Expected behavior |
| --- | --- |
| HTTP server URL | Rejected before insecure transmission |
| Expired, invalid, untrusted or hostname-mismatched certificate | Connection rejected |
| HTTPS-to-HTTP redirect | Rejected |
| Diagnostic entries containing sensitive values | Sensitive information never stored or exposed |
| Switch between instances | Credentials, data, and state do not leak across instances |
| Actual background transition and return | Temporary business data discarded and reacquired as specified |
| Operating system app preview | Sensitive content protected to the extent supported by the platform |

Run appropriate independent specification, implementation, and real-environment integration tests. No production security exception may be introduced merely to simplify testing.

### 12.8 Binding Architectural Principle

> **Security and privacy are foundational architectural requirements. Kanboard Modern-UI shall operate securely by default, communicate directly with user-configured Kanboard instances over trusted HTTPS connections, minimize locally stored sensitive data, and never collect or transmit user information for tracking, advertising, or external telemetry purposes.**

### 12.9 Resource Management & Application Lifecycle

Use a resource-conscious, lifecycle-aware architecture. Release unneeded resources and temporary data, avoid memory leaks and unnecessary background processing, and measure actual memory use as part of quality assurance. Follow platform lifecycle and resource constraints rather than assuming that a small codebase inherently meets them.

Review the applicable platform requirements as they evolve. The Google Play product requirements identified during the strategy audit include:

- [Memory usage optimization (Google Play product requirements)](https://support.google.com/googleplay/android-developer/answer/18852573?hl=de)
- [Product requirements enforcement (Google Play)](https://support.google.com/googleplay/android-developer/answer/18948494?hl=de)

The applicable dates, thresholds, metrics, and test procedures shall be checked against the current official requirements at the relevant release stage, rather than hard-coding changing thresholds in this architecture document.

> **Kanboard Modern-UI shall follow a resource-conscious and lifecycle-aware architecture. Temporary data, unused resources, and unnecessary background activities shall be released or discontinued as early as practical. Memory consumption shall be evaluated against applicable platform requirements as part of the project's quality assurance and release processes.**

Align the state and lifecycle design in document 02 and add the corresponding platform-compliance and memory-measurement checks to document 04.

### 12.10 Future Notification Support & Privacy

Operating-system notification delivery is a long-term extension option, not a requirement for the initial scaffold or interactive board release. Context-bound in-app operation feedback is required from the interactive board release. Future OS notifications may originate from server events or local operation outcomes; no background delivery guarantee.

Possible future capabilities include displaying Kanboard notifications within the app and issuing operating system notifications. Whether suitable native Kanboard API methods exist, a server-side plugin is needed, or an appropriate delivery mechanism can be implemented is an open technical question. The extension architecture provides a potential integration path without requiring an up-front solution.

Operating system notifications, including lock-screen notifications, must not reveal task titles, project names, comments, usernames, or other confidential contents. Use generic messages (e.g. "New notification — Open the app to view details"). Detailed notification content is only displayed inside the application, subject to applicable authentication and authorization.

Respect user consent and platform permission requirements, and evaluate background processing, delivery, data handling, and resource impact before implementation. Any chosen solution must remain compatible with the direct-communication, privacy, and security principles of this document. Do not add a speculative push provider, extra dependencies or background polling infrastructure in anticipation of an unverified future need. Runtime operation feedback is timestamped, context-bound and removed on acknowledgement; a future minimal cross-session notification record must expire no later than 14 days. See document 02.

> **Future notification support may utilize native Kanboard API capabilities or compatible server-side plugins through the application's extension architecture. Regardless of the chosen implementation, all notification mechanisms shall comply with the project's security, privacy, and resource management principles. Operating system notifications must not expose confidential project or task information. The concrete delivery mechanism shall be evaluated and documented before implementation.**

---

## 13. Configuration, State and Interaction Governance

- Separate global application preferences (language, theme, startup view, future haptics and local unlock) from per-connection preferences (credentials, endpoint/header overrides, polling, draft retention, card color style, destructive-operation opt-ins and extensions).
- A configured connection has its own persistent local identifier, not just a server URL. Multiple accounts on the same server are supported; only one foreground data context is active. Scope pending operations and responses by connection and entity; never let stale requests overwrite unrelated or newer state.
- Version the persisted configuration schema separately from app versions from M0. Test migration and safe defaults. Future configuration export/import excludes secrets and business data; destructive permissions require renewed opt-in.
- Keep shared local entity state distinct from optimistic state and editing drafts. Use field-level three-way conflict checks when editing; no timestamp-only conflict detection. Do not fetch data speculatively; refresh relevant edit metadata on opening forms.
- Implement adaptive board layout by viewport, preserve focus, and make continuous, precise multi-column drag-and-drop an M2 acceptance criterion. No horizontal wrap-around. Accessibility foundations are required; do not expose unimplemented features in UI.
- Centralize error classification, safe localized actionable feedback and connection health. Do not blindly retry mutations or authentication. See documents 01–03 for detailed policies.

## Related Documents & Outstanding Implementation Decisions

The following documents shall refine the corresponding technical details without contradicting the architectural principles established here.

| Document | Follow-up |
| --- | --- |
| `01-api-specification.md` | Verify upstream JSON-RPC methods, authentication and authorization, field contracts, standard colors, automatic-action behavior, reconciliation requests, and later extension capabilities. |
| `02-state-and-data-architecture.md` | State ownership, instance isolation, secure storage, in-memory cache lifecycle, background/foreground transitions, concurrency, optimistic updates, ambiguous failures and reconciliation. |
| `03-ui-ux-interaction-spec.md` | Portrait-first and landscape-compatible interaction, standard task colors and contrast, language/theme settings, security setup panel, About/attribution, actionable reconciliation feedback and navigation, app-preview protection, demo and future diagnostics UI. |
| `04-release-and-store-checklist.md` | Align release acceptance with this consolidated architecture, particularly license review/CI, integration tests, attribution, lifecycle/privacy, actionable reconciliation feedback, and applicable platform memory/product requirements. |
| `HOW-TO-INDEPENDENT-SPECIFICATION-TESTING.md` (planned) | Practical isolated Test Lab setup, AI-agent instructions, test transfer and Git workflow. |
| `SETUP-KANBOARD-DEMO.md` (planned) | Isolated public demo, three public roles, no public administrator access, mail/outbound safeguards, full periodic reset, and reset countdown server plugin/API. |
| `ROADMAP.md` | Consolidate the existing roadmap after the strategy documents and associated setup guidance have been reviewed. |

Open tool choices, concrete interface names, platform-specific implementations, API capability discovery, and infrastructure setup remain subject to verification and the normal feature acceptance process. Do not introduce speculative code to resolve these questions before there is a concrete requirement.
