# M0 — Scaffolding Plan

Read [START-HERE.md](START-HERE.md) first. This plan defines the approved initial sequence and boundaries, not instructions to execute all branches. Each branch is independently created and authorized by the maintainer through GDW. A change to sequence or scope requires agreement; keep the plan and the active Branch Guide consistent.

| Order | Branch | Deliverable |
| --- | --- | --- |
| 1 | `scaffold/bootstrap-flutter-app` | Official scaffold, permanent identity, runnable minimal app and provisional own icon |
| 2 | `scaffold/establish-quality-gates` | Reproducible checks, documentation conventions, test layout, CI and license-review workflow |
| 3 | `scaffold/setup-independent-testing` | Isolated Test Lab and specification-test transfer workflow |
| 4 | `scaffold/setup-application-settings` | Versioned global preference storage, safe defaults and contracts |
| 5 | `scaffold/setup-localization` | EN/DE with persistent global override |
| 6 | `scaffold/setup-theming` | Material 3 themes with persistent global override |
| 7 | `scaffold/setup-about-and-licenses` | Localized About, upstream acknowledgement and licenses |
| 8 | `scaffold/prepare-release-signing` | Dedicated upload key and secure, verified release-build configuration |

The early IAS checkpoint may be reached after branch 1 or after narrowly necessary local quality corrections. It is not a requirement to finish branch 2's complete CI automation before attempting it. Do not defer the mandatory checks themselves. The maintainer's personal Play Console checklist remains outside the public documents.

## 1. scaffold/bootstrap-flutter-app

**Objective:** official Flutter-generated Android project in the existing repository, with the approved identity and a minimal runnable app.

**Strategy:** 00 §§1–5, 6, 7; 04 §§2, 3.1; roadmap M0.

- Verify that the repository is the intended branch, the root documents and GDW configuration exist, and the installed SDK/toolchain can build Android. Record the actual versions and the device connection status.
- Before running the official `flutter create` generator, inspect its installed help, propose the exact invocation for the existing repository root, and preserve the existing README, .gitignore and other project files. Use the approved Dart package name even if the working directory has a different name. Generate only the platform configuration agreed with the maintainer; Android is required, future platform directories need not be implemented or validated now. Keep normal Flutter platform directory conventions.
- Do not replace the repository, reinitialize Git, overwrite project docs or discard uncommitted GDW files. Save a recoverable copy of conflicting pre-existing files outside the repository and review the resulting changes. Merge Flutter ignore rules with the existing rules; retain /.ai-local/, /doc/api/ and OS metadata exclusions. Add appropriate build, local signing and machine-specific exclusions. Keep the application pubspec.lock versioned.
- Verify and explicitly configure the app display name, `pubspec.yaml` name and version, and the permanent Android application ID in the actual generated Gradle configuration. The package name and Android identifier are different and the generator's derived value must not be assumed correct. Review the Android namespace and native entry point together; record any decisions. Check applicable SDK settings against actual tooling and prepare later verification of Play requirements.
- Replace disposable demonstration UI with the smallest honest application shell. Keep `main.dart` for bootstrap and `app.dart` for the root widget where appropriate. Use Material 3 defaults, the app's proper name and no fictitious business data or dead controls. Avoid unnecessary user-facing strings before localization; if a translatable string is necessary use the approved localization approach or obtain agreement on a narrowly temporary bootstrap limitation. Do not add speculative folder trees or feature services.
- Establish an implementation-informed smoke/widget test for actual behavior under `test/implementation/`; reconcile the generator's sample test with the real shell (do not misrepresent it as an independent Specification Test).
- Build and run the actual project on the Redmi A5 first. When successful, integrate a provisional original Android launcher/adaptive icon from maintainer-approved assets, without the Kanboard logo or unapproved third-party artwork. Verify foreground/background layers, masking, native resources and displayed icon. If suitable assets are not ready, report this and ask the maintainer; do not prevent the first local build. Final artwork and store graphics are separate tasks.
- Repeat verification after icon changes. Review resolved dependencies and applicable licenses; document findings. Perform all required local IAS gates before declaring upload readiness.

**Out of scope:** completed app settings, API/credentials, board UI, task mutations, plugin integration, release signing with the final upload key, speculative abstractions. The bootstrap branch is not the whole M0 milestone.

## 2. scaffold/establish-quality-gates

**Objective:** reproducible local and GitHub Actions quality checks, using actual resolved SDKs and dependencies.

**Strategy:** 00 §§5.2, 5.7, 6.1–6.3, 7.1–7.8; 04 §3.

- Keep Flutter lint baseline, add `slash_for_doc_comments` and `public_member_api_docs`, verify the rules produce actionable findings and that the analyzer gate rejects them. Correct handwritten sources rather than weakening checks. Allow only documented, narrowly necessary generated-code exclusions.
- Verify `flutter pub get`, formatting check without rewriting, `flutter analyze`, `flutter test`, coverage measurement and `dart doc .` against the installed tooling. Keep generated HTML under `doc/api/` out of Git. No arbitrary coverage threshold.
- Establish the binding test paths `test/implementation/` and `test/specification/` as they become needed. Ensure the runner includes both groups once tests exist. Do not invent specification tests or commit meaningless placeholders solely to populate directories.
- Review available license tools against actual direct and transitive dependencies, development/build dependencies, native libraries and assets. Propose a pinned tool and versioned policy, with any supplemental native checks; obtain approval. Include meaningful positive and negative policy tests. Record narrow approved exceptions by exact package/version, license, approver, date and reason. Manual documented compliance is acceptable for early IAS while tooling is established; unresolved compliance is not.
- Set up GitHub Actions as early as practical, with reproducible toolchain selection, dependency resolution, format, analyzer, applicable test groups and license audit. Include coverage reporting as appropriate and expand Android build verification as tools mature. Confirm how required checks and protected main will be configured by the maintainer; no claim that unobserved remote settings exist.
- Do not automate Play upload or commit secrets.

**Out of scope:** actual functional API/board tests and Docker Kanboard fixtures (M1), automatic publication of Dart API docs (later).

## 3. scaffold/setup-independent-testing

**Objective:** independently author, review, transfer and run specification tests without exposing the production implementation to the author.

**Strategy:** 00 §§7.2–7.5.

- The maintainer sets up the separate Test Lab using `HOW-TO-INDEPENDENT-SPECIFICATION-TESTING.md` and its own Test Lab `AGENTS.md`. Keep that agent role separate from the development agent. Do not place the Test Lab inside the production repository or share its source/Git history with the specification context.
- Verify the actual workspace/filesystem/connector isolation with the maintainer. A separate folder, repository or new conversation alone does not establish isolation.
- Agree the contract handoff format, allowed inputs, synthetic fixtures, minimal interface stubs, review, transfer and separate-commit method. Use an isolated, synthetic throwaway exercise if a process demonstration is needed; do not introduce dummy production features.
- Record the working process and outstanding limitations. The how-to should be version-controlled in the development repository when approved, with no confidential environment paths.
- Do not create real specification tests for unapproved public interfaces or future functionality. The first useful contracts are expected in application settings/localization; begin independent authoring only after the maintainer approves behavior and public interfaces. Production implementation waits for approved tests where the workflow applies.

**Out of scope:** real Kanboard integration fixtures, speculative method signatures, transferring implementation code to the Test Lab.

## 4. scaffold/setup-application-settings

**Objective:** a small, testable foundation for global preferences used by later localization and theming.

**Strategy:** 00 §§4.3, 11, 12, 13; 02 §5; 04 §5.

- Define and review the required public contracts and defaults first. Prepare the approved independent-test handoff for meaningful behavior such as missing/invalid settings, persistence, independent preferences and configuration schema version.
- Agree minimal models/controller/service and persistence mechanism. Use built-in Flutter mechanisms for state; introduce shared_preferences only after relevant dependency approval and compliance review. Keep non-confidential global preferences distinct from future per-connection records; no credentials or business data in ordinary settings storage.
- Version persisted configuration independently of app version. Define deterministic safe defaults, recovery for invalid/unsupported values and the actual migration behavior needed for the current schema; no speculative migration framework or empty future preference fields.
- Support storage/state contracts necessary for System default language and theme. Prefer no UI in this step beyond what is necessary to verify the foundation; the following branches introduce the settings controls. Defer connection-specific preferences until relevant.
- Transfer approved independent tests before the corresponding implementation where practical; verify meaningful RED with minimal compilable stubs if necessary, then GREEN and refactor. Add implementation tests for technical edge cases.

## 5. scaffold/setup-localization

**Objective:** English/German localized app shell with immediate, persistent global language selection.

**Strategy:** 00 §11.1; 02 §5; 03 §§1, 7; 04 §4.1.

- Agree public contracts and independently test observable selection, system fallback and persistence behavior before implementing it where applicable.
- Configure Flutter localization using ARB resources and normal generated localization tooling. English fallback for unsupported device languages; default follows system.
- Provide accessible System default / English / Deutsch selection using the global settings infrastructure. Apply changes immediately, without restarting; preserve preferences across restart. Keep language independent of theme and future connection settings.
- Localize actual UI and settings strings, including accessible labels. Never translate user-authored Kanboard content. Do not create future feature placeholder copy.
- Validate missing translation keys, generated output and both languages through automated and physical-device checks as appropriate.

## 6. scaffold/setup-theming

**Objective:** consistent Material 3 Light/Dark themes and persistent system/light/dark selection.

**Strategy:** 00 §11.2–11.4; 02 §5; 03 §1.

- Agree testable global theme contracts and independently test behavior where applicable.
- Centralize theme definitions and use the persisted setting. Provide System default / Light / Dark choices, apply immediately, respect device theme while set to System default, and preserve language independently.
- Localize labels, support text scaling, contrast, focus/selection and adequate touch targets. Verify portrait and landscape in the current app shell; do not lock orientation.
- Leave actual Kanboard task-color palette, card rendering and plugin contributions to their relevant milestones.

## 7. scaffold/setup-about-and-licenses

**Objective:** a localized, accessible About and license overview with clear upstream acknowledgement.

**Strategy:** 00 §6.4; 03 §7; 04 §§2.1, 3.1.

- Put the acknowledgement of Kanboard, Frédéric Guillot and upstream contributors first in both About and Open-Source Licenses, with links to the upstream website and repository. State the app is an independent complementary client, not official, a fork or a replacement.
- Provide actual app identity/version, MIT license, source repository/issue links and access to applicable third-party license notices, including the built-in license page where useful. Distinguish private/unavailable links or drafts from functioning public resources. Use the current privacy policy draft accurately; finalize/link the effective public policy before the applicable release.
- Check native libraries, fonts, artwork, bundled components and NOTICE requirements in addition to automatically generated Dart/Flutter notices.
- Keep it localized and theme-aware, without advertising unimplemented features. Do not add third-party branding without approval.

## 8. scaffold/prepare-release-signing

**Objective:** prepare the dedicated upload key for regular Android distribution, without committing secrets.

**Strategy:** 04 §§2.3, 3.1, 4.5; 00 §12.

- Explain each signing step to the maintainer. The maintainer generates or controls the dedicated upload keystore outside the repository, protects passwords and stores encrypted backups. Do not solicit secrets in chat, reports or Git.
- Configure secure local Gradle signing referencing ignored local configuration. Ensure `key.properties`, keystores and any secrets cannot enter commits; document a secret-free example/workflow if needed. Keep CI free of signing credentials unless separately approved.
- Verify the release AAB against the approved permanent application ID, version name/build number, signing configuration and actual build output. Capture safe evidence without exposing secrets. Check that regular release version-code increments are respected.
- Do not perform a Play upload or claim production readiness. Regular Play uploads remain manually approved and executed by the maintainer.
- Complete M0 acceptance only once all required foundations are verified. Final branding, store declarations, effective privacy policy and applicable release checks are separate from mere signing readiness.

## Deferred work and sequencing

- GitHub bug/feature templates and privacy-safe diagnostic guidance: retain on the roadmap; prepare before repository publicity rather than blocking the private prototype. Record this agreed scheduling refinement if updating ROADMAP.md.
- Final icon, store artwork, third-party logo permission, final privacy policy/public declarations: address at the applicable publication stages. The provisional launcher icon uses original artwork only.
- Strategy 03 §5 task card density/content and editing layout: refine when real Kanboard review is possible; do not block bootstrap.
- Docker Kanboard integration/seeding, secure API transport, credential storage, real data and board: M1, not M0. Interactive drag-and-drop: M2. Demo and extension infrastructure are not early IAS prerequisites.
- Do not silently mark M0 accepted if a mandatory criterion remains open. Record deferred items and verify their applicability. Split a branch further if scope demands it, only after maintainer approval.
