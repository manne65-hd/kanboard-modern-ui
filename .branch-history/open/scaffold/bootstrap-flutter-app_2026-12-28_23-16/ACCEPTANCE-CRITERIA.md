# M0 — Acceptance Criteria

Use these as the default acceptance checklist for each approved scaffold branch. Do not mark checks complete solely because a command was attempted. Copy the relevant criteria into the branch's checklist/report, record evidence, and distinguish passed, failed, not run and not applicable (with reason). Progress is accepted by the maintainer, not inferred by the agent.

The binding strategy remains in `.Strategy/`, particularly 00 §§5–7, 11–13 and 04 §§2–3, 5. The early IAS checkpoint below is deliberately separate from regular release and full M0 acceptance.

## Common to every development branch

- [ ] Correct active branch and GDW Branch Guide confirmed; relevant strategy and scope reviewed, open questions clarified.
- [ ] No unrelated features, unapproved dependencies, secret exposure or unauthorized edits to independent tests.
- [ ] Applicable local formatting, analyzer, test and license checks run and reported; CI results recorded where available and applicable. No false claim that a check ran.
- [ ] Relevant public contracts documented in English; implementation tests meaningful; approved independent tests used for applicable behavior. Report constraints and any approved deviations.
- [ ] Final diff inspected, documentation/roadmap updated only as warranted, and branch-specific Implementation Report written with affected strategy document paths/sections, decisions and verification evidence (or explicitly no strategy changes).
- [ ] Maintainer performs applicable manual acceptance, approves final commit/push and handles merge/removal of remote branch; follow root `AGENTS.md` for safe local cleanup.

## 1. scaffold/bootstrap-flutter-app

- [ ] Correct repository preserved; root docs, .Strategy/, AGENTS.md, LICENSE, config/gdw/ and GDW history not replaced or lost.
- [ ] Official Flutter generator used; actual Flutter/Dart, Android/JDK/build-tool versions and chosen generation commands recorded; normal project directories and application lockfile retained.
- [ ] Existing and generated ignore rules merged; /.ai-local/, /doc/api/, OS metadata, generated artifacts, signing secrets and relevant local configuration excluded.
- [ ] `pubspec.yaml`: name `kanboard_modern_ui`, version `0.0.1+1`. Android installed application ID exactly `io.github.manne65_hd.kanboardmodernui`; display name `Kanboard Modern-UI`. Native entry point and Android namespace consistent with the chosen configuration.
- [ ] Minimal application shell starts and remains responsive on Redmi A5, no generated counter demonstration or unimplemented feature controls; portrait/landscape not arbitrarily restricted.
- [ ] Implementation smoke/widget test reflects actual shell and runs; no independent-test claims for generated or implementation-authored tests.
- [ ] Provisional original launcher/adaptive icon integrated after first successful build and rechecked on device, or maintainer explicitly authorizes deferral with a recorded reason. No unapproved upstream logo.
- [ ] Dependencies reviewed, build/analyzer/tests pass; record actual physical-device verification before claiming IAS readiness.
- [ ] Applicable IAS readiness checklist below reviewed before handing off any candidate upload.

## Early Internal App Sharing (IAS) readiness checkpoint

Strategy 04 §3.1 requires the following **six gates** for the early runnable scaffold:

| Gate | Evidence to record |
| --- | --- |
| [ ] Successful Android build | Actual successful build and artifact path/type for the proposed IAS upload |
| [ ] App starts on physical device | Actual installed build on Redmi A5 and startup verification |
| [ ] Clean flutter analyze | Command and successful result |
| [ ] All existing automated tests pass | Command, both groups if present, test counts/result |
| [ ] Dependency license compliance including transitive dependencies | Resolved-version inventory, applicable license review, relevant native/bundled components and required notices; manual evidence acceptable until automation is established |
| [ ] No known critical defects | Review outstanding defects and actual release candidate |

Full milestone manual acceptance and a dedicated upload-key release signature are NOT required for early IAS. This is not permission to skip signing or artifact requirements that actually apply to the selected upload method. Check the current Play Console/account/track requirements and supported artifact form before the maintainer uploads. A verified working app on USB is not evidence that Play accepted an upload, and an IAS upload is not evidence that account-inactivity requirements were satisfied.

- [ ] Record candidate app identity/version, artifact and applicable quality evidence.
- [ ] Maintainer confirms current account-specific IAS requirements, authorizes and manually performs upload if appropriate, verifies installation from the resulting sharing link and records the outcome.
- [ ] Do not claim regular M2, production or M0 acceptance from IAS alone.

The complete CI pipeline, dedicated upload key, full M0 localization/theming and demo are NOT early IAS prerequisites. If any of the six mandatory gates fails, stop and resolve the blocker rather than treating an exception as an approval.

## 2. scaffold/establish-quality-gates

- [ ] Reproducible SDK/toolchain and dependency resolution documented; checked-in application lockfile remains consistent.
- [ ] `dart format --output=none --set-exit-if-changed .`, `flutter analyze` and `flutter test` (or verified equivalent scoped commands) run successfully; coverage measured without arbitrary minimum.
- [ ] Flutter baseline preserved; documentation lint findings are actionable and cause the required check to fail when introduced in a controlled verification. No unjustified disabling.
- [ ] Native dart doc workflow verified; generated /doc/api/ ignored and not staged.
- [ ] Implementation tests and any transferred specification tests run from their correct paths. No fabricated test count or skipped group.
- [ ] License policy and chosen tooling reviewed against actual direct/transitive/native/bundled dependencies. Controlled positive and negative checks demonstrate enforcement. Any unresolved license issues explicitly block applicable acceptance.
- [ ] GitHub Actions workflow reviewed and running the applicable checks; actual remote results recorded. Required checks/branch protection verified or handed to maintainer for configuration. Do not report unobserved checks as passed.
- [ ] Any approved interim/manual license workflow and remaining automation tasks explicitly recorded, not silently accepted as permanent M0 completion.

## 3. scaffold/setup-independent-testing

- [ ] Separate Test Lab initialized by maintainer, not nested in production, using dedicated instructions.
- [ ] Actual access isolation verified for the test-authoring agent (filesystem, tools/connectors, session history and any shared context). No production source/Git history accessible. If not isolated, stop independent test authoring until resolved.
- [ ] Allowed input format agreed: approved requirements, public contracts, necessary versions/dependencies, synthetic fixtures and minimal stubs only.
- [ ] Workflow for review and transfer into test/specification/ demonstrated or rehearsed with synthetic, non-product material.
- [ ] Test ownership, separate-commit transfer, meaningful RED, GREEN and REFACTOR sequence documented; no speculative real product tests written for unapproved contracts.
- [ ] HOW-TO-INDEPENDENT-SPECIFICATION-TESTING.md reviewed and placed in repository root when authorized; no private paths or environment details committed.

## 4. scaffold/setup-application-settings

- [ ] Required settings contracts, types, defaults and schema version approved before test authoring.
- [ ] Applicable independent specification tests transferred and reviewed; meaningful RED documented before implementation where practical; GREEN and implementation tests pass.
- [ ] Global preferences stored with schema version independent of app version; future connection-scoped records and secrets kept separate. No business data persisted.
- [ ] Missing/invalid values resolve to safe, documented defaults. Supported schema upgrades/recovery behavior verified without speculative migration machinery.
- [ ] Preferences for language and theme can persist independently; no unnecessary placeholders for future feature settings.
- [ ] Storage/controller boundaries tested; any new package approved and license-reviewed.

## 5. scaffold/setup-localization

- [ ] English and German ARB resources and localization generation work in the actual app.
- [ ] System default follows device language; unsupported language falls back to English.
- [ ] System default / English / Deutsch selection is global, applies immediately, and persists across app restart.
- [ ] Actual UI and accessibility strings localized; no unnecessary hard-coded user-facing text. No translation of user-generated content.
- [ ] Language choice does not change theme or other unrelated settings.
- [ ] Relevant independent and implementation tests pass; maintainer verifies both languages on device, including manual override without OS-language changes.

## 6. scaffold/setup-theming

- [ ] Central Material 3 Light/Dark definitions and localized System default / Light / Dark choices.
- [ ] Device theme respected in System default mode; manual override applies immediately and survives restart.
- [ ] Language and other unrelated settings unaffected.
- [ ] Actual UI remains readable and operable with text scaling, both themes, portrait and landscape; no orientation lock or arbitrary placeholder controls.
- [ ] Relevant independent and implementation tests pass; physical-device verification documented.

## 7. scaffold/setup-about-and-licenses

- [ ] About and Open-Source Licenses each acknowledge Kanboard, Frédéric Guillot and upstream contributors first; correct upstream links; independent-client description.
- [ ] App identity, actual version, MIT license, applicable source/issue/privacy links and dependency notices accessible. Current availability of links and pre-release privacy status described accurately.
- [ ] Required native, bundled asset, font and NOTICE attributions reviewed in addition to generated package notices.
- [ ] Localized accessible presentation works in both themes and orientations; no claim of official endorsement or unapproved third-party branding.

## 8. scaffold/prepare-release-signing

- [ ] Dedicated upload key generated/controlled by maintainer outside repository; encrypted backup verified by maintainer without disclosing secrets.
- [ ] Local signing configuration works and sensitive files are ignored; staged files/history reviewed for accidental credential exposure.
- [ ] Release AAB built and verified using intended upload signing, Android application ID and correct version/build number; safe evidence recorded. No automatic release upload.
- [ ] Maintainer understands manual regular-release workflow and distinction between upload key and managed signing; current account-specific requirements checked at actual distribution.
- [ ] Full M0 acceptance reviewed below; unresolved work recorded rather than falsely marked complete.

## Full M0 acceptance (not the IAS gate)

- [ ] Reproducible Flutter Android project with approved identity, verified physical-device build, pragmatic architecture and accessible app shell.
- [ ] Functional global EN/DE localization, persistent global language/theme selections, centralized Material 3 themes, versioned configuration and safe defaults.
- [ ] Localized About/licensing with upstream acknowledgement; actual dependency policy and verification in place.
- [ ] Reproducible CI quality gates, meaningful tests, independent Test Lab process, documentation linting and reference generation; applicable required checks reviewed with maintainer.
- [ ] Secure release-signing preparation and no secret leakage.
- [ ] Extension-ready separation of concerns without premature hook implementation; no backend/data features or speculative code claimed as ready.
- [ ] Outstanding roadmap tasks and strategy refinements recorded. Issue templates deferred to repository publication; final artwork/store assets and effective privacy declarations completed at their applicable release stages. No deferred mandatory M0 requirement silently waived.
- [ ] Maintainer explicitly accepts M0 before marking the milestone complete and authorizing M1.
