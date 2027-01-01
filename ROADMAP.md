# Kanboard Modern-UI — Development Roadmap

**🇬🇧 English** · [🇩🇪 Deutsch](ROADMAP.de.md)

The roadmap translates the [project strategy](.Strategy/README.md) into staged functional milestones. It identifies implementation priorities and acceptance objectives, not a binding calendar schedule. All implementation tasks are currently planned unless marked otherwise after verification.

The main priority is a usable mobile board with reliable, precise drag-and-drop on a real Android device. The first interactive release does not need a complete task editor or optional plugin support.

## 🏁 Milestone Overview

| Milestone | Objective |
| --- | --- |
| M0 — Project Foundation | Establish the app, architecture, development workflow, and quality gates. |
| M1 — Connected Read-only Board | Connect securely and browse a real Kanboard board. |
| M2 — Interactive Board | Reliably reorder and move tasks with precise touch interaction. |
| M3 — Task Management | Create and edit tasks with safe concurrent-edit handling. |
| M4 — Extensibility & Demo Environment | Deliver the first supported server/client extension and a public demo. |
| M5 — Continuous Improvement | Expand functionality, plugin support, and release readiness. |

## 🏗️ M0 — Project Foundation

- ✅ Initial strategy cross-audit and first consolidation of documents 00–04.
- ✅ Prepare the initial privacy policy draft ([PRIVACY.md](PRIVACY.md)) based on the consolidated privacy strategy.
- ⏳ Prepare GitHub issue templates for bug reports and feature requests, including privacy-safe diagnostic reporting guidelines.
- ✅ Prepare the repository and MIT license, development and AI-assistance instructions, and GDW workflow configuration.
- ✅ Bootstrap the Android project with the permanent app identity, a Material 3 shell, a separate entry point and root widget, and a versioned dependency lockfile.
- ✅ Separate models, services, controllers, screens and widgets as features require them.
- ✅ Support English and German. Remember whether to follow the device language or use an app-wide language selection.
- ✅ Support light and dark themes. Remember whether to follow the system theme or use an app-wide theme selection.
- ✅ Persist versioned global language and theme preferences with safe defaults. Verify independent changes and recovery across Android process restarts on the Redmi A5.
- ✅ Bundle third-party credits and the Unicode/ICU and libjpeg-turbo license texts. Review the bootstrap dependencies and build tools.
- ✅ Prepare the basic localized About/licenses experience with prominent Kanboard attribution.
- ✅ Add implementation tests for the application shell, orientation changes and bundled notices.
- ✅ Document the separate [Test Lab workflow](SPECIFICATION-TESTING-WORKFLOW.md) and [contract format](templates/FEATURE-CONTRACT.md).
- ✅ Rehearse independent test review, transfer and RED–GREEN–REFACTOR using a disposable example.
- ✅ Complete the first product Test Lab cycle for [application settings](contracts/scaffold/CONTRACT-application-settings.md) with 66 independent tests passing locally.
- ✅ Adopt English Dart documentation for public contracts, check documentation presence and style with `slash_for_doc_comments` and `public_member_api_docs`, verify the rules in CI and generate the API reference with `dart doc .`.
- ✅ Run formatting, analysis, tests, documentation generation and dependency-license checks locally and on pull requests targeting `main`.
- ⏳ Configure release signing with a dedicated upload key, keep secrets out of Git and verify the signed Android App Bundle (AAB).
- ✅ Install and verify the provisional adaptive launcher icon on the Redmi A5.
- ✅ Validate the Android scaffold on a physical Redmi A5 running Android 15.
- ⏳ After all applicable checks pass, roll out the signed AAB (planned version `0.0.1+1`) via Google Play Internal Testing. Install it through Google Play on the Redmi A5 and verify startup, settings and offline license access.
  - Invite the maintainer’s separate personal Google account. On the Redmi Note 15 Pro 5G, use that account to opt in, install the app through Google Play and repeat the checks without USB debugging.

**Acceptance:** A reproducibly buildable, runnable Android foundation with appropriate quality gates and architecture suitable for subsequent features. The framework should be extension-ready without premature implementation of a full hook system. M0 requires a successful installation and smoke test through Google Play Internal Testing.

## 🚀 M1 — Connected Read-only Board

- ⏳ At the start of M1, review the temporary Test Lab isolation exception after the first uploadable Android build and before the next feature contract (Strategy 00 §7.4). Technical isolation remains unverified.
- ⏳ Establish the reproducible Docker-based Kanboard integration test environment and two-stage database seeding.
- ⏳ Implement the shared HTTPS-only JSON-RPC transport, locally scoped request IDs, response validation, tolerant normalization, timeouts and typed error classification.
- ⏳ Implement sanitized local diagnostic log persistence, rotation, retention and cleanup.
- ⏳ Keep connection-specific configuration separate from global preferences and add platform adapters only where needed.
- ⏳ Implement connection creation, user API token or supported password authentication, secure credential storage, identity and role verification, administrator exclusion, and understandable authentication recovery.
- ⏳ Support multiple connections, including multiple user accounts on the same server, with isolated state and one foreground active connection.
- ⏳ Fetch accessible projects using the verified API contracts; provide connection/project navigation and private-project indication where supported.
- ⏳ Load real board data, columns, tasks and swimlanes; support one selected swimlane at a time.
- ⏳ Review a working Kanboard instance and define the initial card layout, visible fields, information density and text truncation (Strategy 03 §5).
- ⏳ Implement the focused portrait layout (nominal 11% / 78% / 11% for intermediate columns), linear navigation and a column position indicator.
- ⏳ Support landscape and adaptive layouts on wider displays, preserving focus during rotation.
- ⏳ Provide the full-card color mode by default and the optional accent mode per connection, using verified upstream Kanboard color identifiers and palette.
- ⏳ Implement loading, empty and unavailable states, pull-to-refresh, an explicit refresh action, configurable foreground polling and communication-health/freshness indicators.
- ⏳ Establish RAM-only business-data caching, deterministic lifecycle invalidation, and scoped state updates.
- ⏳ Validate real-device interaction, localization, theming, permissions and error handling.

**Acceptance:** Users can securely navigate their own Kanboard boards and see current server data without needing any mutation capability. No persistent offline business-data store.

## 🎯 M2 — Interactive Board

**Primary proof of concept; first regular Google Play Internal Testing release planned as v0.1.0.**

- ⏳ Implement reliable gesture arbitration and long-press task pickup with clear drag feedback.
- ⏳ Support exact-position reordering within a column and movement to another column, bidirectionally.
- ⏳ Bring the adjacent target column into focus while preserving the active drag.
- ⏳ Support multi-column movement with intentional single-step horizontal transitions and continuous vertical auto-scroll.
- ⏳ Show the actual intended insertion position; handle empty targets, canceled drags and hard board boundaries without wraparound.
- ⏳ Preserve stable drag geometry during incoming updates and avoid disruptive redraws.
- ⏳ Submit the verified Kanboard move procedure only after a valid release.
- ⏳ Apply optimistic presentation, serialize conflicting writes through reconciliation and avoid queued or blind retry mutations.
- ⏳ Reconcile the result against Kanboard, including automatic actions and unexpected server-side changes. Provide clear relocation feedback and authorized destination navigation when available.
- ⏳ Handle confirmed failures via local rollback/read-only recovery and uncertain outcomes without assuming success or failure.
- ⏳ Validate behavior under concurrent changes, slow or unavailable servers, context switches, invalid targets, and different screen sizes.
- ⏳ Evaluate haptic feedback and an accessible interaction alternative without compromising gesture stability.
- ⏳ Refine icon contrast, verify additional launcher masks, prepare appropriate store assets, and obtain or verify approval for third-party branding before use.
- ⏳ Finalize and publish the privacy policy before the applicable release, based on verified application behavior and data flows.
- ⏳ Complete physical-device, automated and release acceptance; prepare the signed Android bundle and regular Internal Testing rollout.

**Acceptance:** A user can reliably move tasks to the intended place on a smartphone, including across several columns, and the final board is consistent with the server. No full task editor is required for this release.

## 📋 M3 — Task Management

- ⏳ Use the M1 card layout and experience with a working Kanboard instance to decide whether to offer additional density variants and finalize the task detail and editing layouts (Strategy 03 §5).
- ⏳ Implement task creation and editing using the agreed fields, including relevant assignee, category, tag, color, priority and due-date options.
- ⏳ Fetch only needed project metadata, prefetch selectively, and refresh applicable editable options when opening the form.
- ⏳ Implement field-specific updates, compare original/draft/current values, and handle actual same-field conflicts explicitly.
- ⏳ Preserve interrupted editing drafts within the agreed per-connection RAM-only retention limits.
- ⏳ Support column/swimlane changes through a suitable form, including explicit partial-success handling when multiple API operations are needed.
- ⏳ Support task closing and other non-destructive task lifecycle operations where verified; review deletion separately under destructive-operation opt-ins.
- ⏳ Add feature-appropriate manual and automated tests and complete release acceptance.

**Acceptance:** Users can perform everyday task management without silently losing drafts, overwriting unrelated concurrent changes or bypassing server permissions.

## 🧩 M4 — Extensibility & Demo Environment

Demo infrastructure may be prepared independently before this milestone; it is not a prerequisite for M2.

- ⏳ Prepare a dedicated public Kanboard demo with synthetic data, Manager/Member/Viewer accounts, no public system administrator, outbound communication safeguards, isolated resources and periodic reset of mutable state.
- ⏳ Document demo setup, reset schedule and safeguards in a separate setup guide.
- ⏳ Implement a server-side Demo Reset Countdown plugin exposing a minimal authorized API contract for its authoritative reset schedule.
- ⏳ Introduce typed client extension points based on concrete reference needs, with compile-time registration and per-connection runtime activation.
- ⏳ Define capability detection, API compatibility, and safe degradation using the shared API transport; manual activation remains a fallback, not proof of compatibility.
- ⏳ Implement the matching Demo Reset Countdown client extension, with localized and theme-aware presentation.
- ⏳ Provide a built-in demo entry after the service is available, with role selection and clear warnings about public, temporary data.
- ⏳ Validate plugin availability, incompatible/missing methods and normal core operation without extensions.

**Acceptance:** The first end-to-end plugin integration works with real Kanboard data while the core app remains independent and usable without any server plugin.

## 📈 M5 — Continuous Improvement

The following groups are candidates for further feature branches, not a fixed sequence or promised release scope. Prioritize after real-device feedback and review of the upstream API and plugin contracts.

### 🗂️ Kanboard functionality

- ⏳ Detailed task information, subtasks and interactive checklists.
- ⏳ Comments and discussions.
- ⏳ Search and filtering by applicable project/task fields.
- ⏳ Attachments, including camera/photo and document upload, with explicit handling of temporary files and permissions.
- ⏳ Time tracking where supported by the upstream API.
- ⏳ Extended project-level management, including project permissions and automatic actions where appropriate; no global Kanboard administration.
- ⏳ Further accessible task-movement alternatives and usability improvements.

### 🔌 Plugin integrations

- ⏳ SortBoardByDates — honor server-enforced sorting and its effect on manual positioning.
- ⏳ DelegateTask — support authorized delegation through verified plugin API methods.
- ⏳ Group Assign — support group assignment where compatible API capabilities exist.
- ⏳ Evaluate selected AdvancedCardOptions functionality for touch interaction; no commitment to desktop-only interactions.
- ⏳ Evaluate additional community-contributed extensions through reviewed pull requests.

### ⚙️ Application and connection features

- ⏳ Advanced per-connection endpoint and header configuration.
- ⏳ Application-wide haptic preferences and supported intensity choices.
- ⏳ Optional local biometric/device authentication for unlocking stored access, subject to security review.
- ⏳ Configuration export/import without credentials, business data or destructive-operation opt-ins.
- ⏳ Privacy-preserving native notifications, including generic lock-screen presentation and appropriate handling of inactive-connection operation failures.
- ⏳ Additional community translations and accessibility improvements.
- ⏳ Explore QR-assisted connection setup as an idea carried over from the original roadmap; review token exposure, explicit confirmation and secure storage before approving any implementation.

### 🍎 Platform and public release readiness

- ⏳ Refine Android tablet support, accessibility and device-dependent layout behavior.
- ⏳ Evaluate iOS/iPadOS feasibility, platform-specific secure storage, icons, signing, distribution and testing.
- ⏳ Evaluate potential macOS, Windows, Linux and Web targets independently; do not assume feature parity or a release commitment.
- ⏳ Automate generation of HTML reference documentation from Dart source comments and evaluate publication (e.g. GitHub Pages), including a useful reference for extension authors; no prerequisite for M2.
- ⏳ Review public distribution requirements and readiness when the implementation is mature.
- ⏳ Prepare the first stable release (v1.0.0) only after sufficient functional, security and usability acceptance.

## 🚧 Explicitly Outside the Current Strategy

- Reimplementing or forking Kanboard, or introducing a competing backend.
- Global Kanboard administration or application-wide administrator access from the client.
- Persistent offline board/task caching or offline write synchronization.
- Automatic installation of downloadable client extensions.
- Advertising, paid features, subscriptions, tracking or monetization of user data.
- Fixed release dates or simultaneous releases on all Flutter platforms.

Any proposal to change these boundaries requires an explicit strategy decision before implementation.

## Roadmap Maintenance

Update this file as milestones are actually accepted. Move items to completed only when reviewed evidence supports completion; an implemented feature is not automatically release-ready.

The detailed acceptance requirements remain in [Strategy](.Strategy/README.md), especially [04 – Release & Store Checklist](.Strategy/04-release-and-store-checklist.md). Use the [contribution workflow](CONTRIBUTING.md) for individual branches and pull requests.
