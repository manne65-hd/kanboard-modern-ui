# 04 – Release & Google Play Store Checklist

## 1. Strategic Goal & Timeline

Kanboard Modern-UI is an independent, free, open-source mobile client for Kanboard. The first functional release focuses on a reliable mobile board experience, including reading real project data and moving tasks between columns. Full task management is not a prerequisite for this release.

### 1.1 Early distribution and device testing

M0 requires a technical rollout through **Google Play Internal Testing**. Verify the signed Android App Bundle (AAB), distribute it to both tester accounts and complete the two-device checks in §4.5. This validates signing and delivery before the board is available. Continue local device testing throughout development.

Internal App Sharing (IAS) cannot satisfy M0 acceptance. The early IAS exceptions in Strategy 00 do not apply to Internal Testing. Neither a demo server nor an interactive board is required for the technical rollout.

### 1.2 First regular release

Use **Internal Testing** for the first interactive board release (M2). Production access and public distribution are separate decisions. The closed-testing requirement of 12 testers for 14 continuous days applies to certain newer personal developer accounts seeking production access, not universally to all accounts or to IAS. Verify account-specific requirements before production release.

## 2. Android App Identity & Signing Setup

### 2.1 Permanent identity

| Property | Decision |
| --- | --- |
| Display name | Kanboard Modern-UI |
| Local project directory | `Kanboard Modern-UI` |
| GitHub repository | `kanboard-modern-ui` |
| Flutter project/package name | `kanboard_modern_ui` |
| Android application ID | `io.github.manne65_hd.kanboardmodernui` |
| Developer namespace | `io.github.manne65_hd` |
| Developer profile | https://github.com/manne65-hd |
| License | MIT |
| Distribution | Free, open source |

Set the permanent application ID in `android/app/build.gradle.kts` before the first upload. Verify name and ID availability. The app must not claim to be an official Kanboard product; describe it as an independent complementary client for Kanboard and acknowledge Frédéric Guillot and upstream contributors in About/Licenses. The GitHub-based namespace does not imply ownership of a separate domain. Public developer contact and legal disclosure obligations must be resolved separately; the GitHub profile is not a substitute for legally required information.

### 2.2 Versioning

Use Flutter's `version: name+build` convention in `pubspec.yaml`.

- Planned M0 technical Internal Testing build: `0.0.1+1`.
- `0.0.x`: early development builds, including optional M1 test builds.
- `0.1.0`: first regular interactive board release (M2).
- `0.x.0`: subsequent functional milestones; `0.x.y`: fixes within a milestone.
- `1.0.0`: first stable release, when readiness is established.
- Increase the Android build number (`versionCode`) for each subsequent Play track upload, including development builds. Individual Git commits do not require a new build number.

### 2.3 Signing and key management

Use Google Play App Signing with a dedicated upload key for this application. Configure the upload key before building the M0 distribution candidate.

Example location: `~/keystores/kanboard-modern-ui-upload.jks` (outside the repository).

Keep Play App Signing enabled. Disable the installer check in [Google Play automatic protection](https://support.google.com/googleplay/android-developer/answer/10183279) for this app. This avoids adding runtime checks that prompt users who install from other sources to obtain the app through Google Play. The project keeps alternative distribution channels open.

- [ ] Generate the dedicated upload keystore.
- [ ] Configure Gradle release signing through local `android/key.properties` or equivalent secure configuration.
- [ ] Exclude `key.properties`, keystores (`*.jks`, `*.keystore`) and credentials from Git.
- [ ] Back up the key and passwords securely using encrypted storage.
- [ ] Verify the AAB signature and confirm that the signer matches the dedicated upload certificate before each upload.

The exact setup commands belong to the implementation/setup workflow, not this strategic checklist. Never commit signing secrets.

## 3. Build & Quality Gates

### 3.1 Mandatory gates

| Gate | M0 technical upload | Regular release |
| --- | --- | --- |
| Successful Android build | Required | Required |
| App starts on physical device | Required | Required |
| Clean `flutter analyze` | Required | Required |
| All existing automated tests pass | Required | Required |
| Dependency license compliance, including transitive dependencies | Required | Required |
| No known critical defects | Required | Required |
| Full manual acceptance of the milestone | After the Play device check | Required |
| Dedicated upload-key release signing | Required | Required |

Use the Xiaomi Redmi A5 as the initial physical Android test device. Regular release acceptance must include supported languages, themes, orientations and relevant security and regression scenarios. Include license notices in the app (e.g. Flutter's `showLicensePage`). Follow [Strategy 00 §6.3](00-architecture-and-code-conventions.md#63-automated-license-verification-workflow) for the three license checks and verify the actual distribution candidate.

Typical local verification commands:

```bash
flutter pub get
flutter analyze
flutter test
# After configuring release signing:
flutter build appbundle --release
```

Expected signed bundle: `build/app/outputs/bundle/release/app-release.aab`.

### 3.2 Testing strategy

Use function-oriented tests and measure coverage without imposing an arbitrary percentage threshold. Prioritize meaningful behavior, critical paths, edge cases and regression tests.

Maintain two complementary test groups:

- `test/specification/`: tests derived independently from approved requirements and contracts, preferably test-first (RED for the expected missing behavior, GREEN, REFACTOR). Keep specification-test authoring separate from implementation, including separate AI sessions/workspaces where appropriate. The dedicated Test Lab receives only approved specifications, contracts, stubs and fixtures, without implementation source or Git history. Verify actual isolation, subject to the temporary maintainer-approved organizational isolation exception in Strategy 00 §7.4; disclose the absence of verified technical isolation in test handoff reports. Review and transfer tests into the feature branch in a separate commit. Implementation may read and run these tests but must not change expected behavior without explicit human approval.
- `test/implementation/`: implementation-informed tests for meaningful atomic functions and technical edge cases. Maintain these as implementation evolves without losing relevant coverage; trivial helpers do not automatically require individual tests.

Never modify tests merely to obtain a passing result. Both groups run in CI. Document 00 defines the detailed testing and AI-assisted development workflow.

### 3.3 Acceptance checklists

Maintain version-controlled checklists and expand them as the application evolves.

- **Feature Acceptance Checklist:** feature-specific requirements, tests and manual verification before merging each feature branch.
- **Release Acceptance Checklist:** milestone acceptance, cross-feature behavior, regressions, physical-device verification, security, language/theme/orientation coverage and applicable release requirements before regular distribution.

For M2, explicitly test bidirectional exact-position drag-and-drop across multiple columns, edge boundaries, vertical auto-scroll, concurrent reordering, gesture stability, persistence, confirmed/uncertain failures and local rollback, scope isolation and reconciliation with real Kanboard instances using automatic actions (e.g. task color changes or relocation). Verify supported themes, languages, orientations and non-disruptive synchronization. The server is authoritative; do not duplicate server business rules in the client. The refresh scope and timing are governed by documents 01 and 02 and verified through real-server tests.

### 3.4 Continuous integration

Use GitHub Actions during M0 to set up Flutter, resolve dependencies, check formatting, run analysis and both test groups, and check dependency licenses. Add Android build verification as the workflow matures. Play uploads remain manual initially.

## 4. Google Play Console Pre-Flight Checklist

The following requirements apply at the appropriate distribution stage. Do not treat all public-production declarations as prerequisites for the M0 technical rollout. Verify current Play Console requirements for the account and track before submission.

### 4.1 Developer account & store listing

- [ ] Verify developer email, phone and any required identity/contact details.
- [ ] Confirm Trader / Non-Trader status according to the actual legal circumstances; free open-source distribution alone does not determine the classification.
- [ ] Create the app as `Kanboard Modern-UI`, type App, category Productivity, Free.
- [ ] Use English (United States, `en-US`) as the primary listing language; provide a German listing as well for public distribution.
- [ ] Prepare accurate descriptions, icons, screenshots and independent-client identification for the applicable release stage.

**Internationalization from day one:** English and German are supported from M0 using Flutter localization and ARB resources. Use the device language by default, English as fallback, and provide a persistent global setting with System default / English / Deutsch. Switch without restarting. Do not hard-code user-visible UI strings or translate user-authored Kanboard content. Code, comments and technical documentation are in English; English is preferred for community development communication.

**Theme support from day one:** Material 3, Light and Dark themes, persistent global System default / Light / Dark selection, immediate switching and centralized theme definitions. Preserve the semantic meaning of server-defined task colors with appropriate contrast. Detailed visual rules belong to document 03. Both language and theme settings are global, not instance-specific.

### 4.2 Privacy & Security by Design

The project adopts **Privacy by Design, Security by Design, Secure by Default** as permanent principles.

- No advertising, tracking, analytics, external telemetry or external crash-reporting services.
- No developer-operated application backend and no additional developer-side user account. The optional public demo is a normal Kanboard instance, not a backend required for the app.
- Direct communication with the configured Kanboard instance for Kanboard functionality.
- Secure local credential storage; never expose credentials, API tokens or confidential user data in logs or diagnostics.
- HTTPS only, including local networks; no cleartext fallback or HTTPS-to-HTTP redirects.
- Full TLS certificate and hostname validation; no user option to bypass invalid or untrusted certificates. Support for trusted private CAs, if needed, requires separate technical evaluation.
- Enforce transport security in the API client, not only in the setup form. Reject insecure URLs before transmitting credentials.
- Apply the same privacy and security requirements to all future client extensions.

The instance setup screen must proactively explain HTTPS and link to [Kanboard API security recommendations](https://docs.kanboard.org/v1/api/#security). Use the agreed bilingual information panel:

**English — Secure connection required**

> To protect your credentials and project data, Kanboard Modern-UI exclusively supports HTTPS connections with a valid, trusted certificate. This follows Kanboard's official security recommendations.

Link label: Official Kanboard security recommendations.

**Deutsch — Sichere Verbindung erforderlich**

> Zum Schutz deiner Zugangsdaten und Projektdaten unterstützt Kanboard Modern-UI ausschließlich HTTPS-Verbindungen mit einem gültigen, vertrauenswürdigen Zertifikat. Dies entspricht den offiziellen Sicherheitsempfehlungen von Kanboard.

Link label: Offizielle Kanboard-Sicherheitsempfehlungen.

Provide understandable localized errors for HTTP URLs, expired or untrusted certificates and hostname mismatches. Include security requirements in independent specification tests. Detailed local caching, instance removal/data deletion and diagnostic sanitization rules belong to documents 00 and 02.

- [ ] Publish an accurate, publicly accessible privacy policy (e.g. a hosted page backed by a version-controlled `PRIVACY.md`).
- [ ] Complete Data Safety declarations based on actual implemented data flows, SDKs and applicable Google definitions, including the optional public demo. Do not assume that absence of developer telemetry automatically determines every declaration.
- [ ] Reassess declarations whenever data handling changes.
- [ ] Before introducing either HTTPS/TLS connections or secure credential storage in M1, reassess US export requirements for both features. Review the planned cryptographic functions, bundled libraries and intended distribution against current [Google Play export guidance](https://support.google.com/googleplay/android-developer/answer/113770) and [BIS guidance on cryptography for data confidentiality](https://www.bis.gov/learn-support/encryption-controls/cryptography-for-data-confidentiality) and [mass-market software](https://www.bis.gov/learn-support/encryption-controls/mass-market). Record the assessment, sources and any required classification, reporting or authorization steps in the relevant Implementation Report. Resolve applicable obligations before distribution.

Additional release acceptance:
- [ ] Verify least-privilege User API login and administrator rejection, including role revalidation, authentication failure handling and no automatic retry.
- [ ] Verify app lifecycle cache invalidation, bounded draft retention, recent-app preview protection, diagnostics sanitization and explicit destructive-operation opt-ins for implemented features.
- [ ] Measure resource/memory behavior on real target devices; review applicable [Google Play memory requirements](https://support.google.com/googleplay/android-developer/answer/18852573) and [enforcement](https://support.google.com/googleplay/android-developer/answer/18948494). Verify exact current applicability before submission.
- [ ] Review backup/restore and platform-specific secure storage policy; no credential export or unapproved business-data persistence.
- [ ] Verify current target API, packaging, listing graphics, launcher/adaptive icon and Play listing icon requirements before submission. Concrete icon specifications and artwork are separate follow-up tasks.

### 4.3 App access & review credentials

The app requires a reachable Kanboard instance and credentials for meaningful functionality. Do not declare unrestricted access if review requires login. Provide valid reviewer instructions and credentials when required, and verify that reviewers can access all relevant functionality.

#### Public demo instance

Provide a separate, optional Kanboard demo installation on the developer's web hosting. It serves public evaluation, Play review, manual integration and plugin compatibility testing, and documentation/screenshots. Use a separate controlled environment for reproducible automated integration tests.

- Isolate the demo installation and database from other hosting resources; use synthetic data only.
- Provide three public demo accounts: Project Manager, Project Member and Project Viewer, all normal application users. No public system administrator account; protect administration with a strong randomly generated password.
- Prevent external mail delivery and unwanted outbound communication (including webhooks); evaluate disabled mail or isolated Mailpit rather than relying on SMTP timeouts.
- Restrict resource usage and attachments as appropriate, maintain security updates, and periodically reset the entire mutable demo state, including database, files, sessions, caches and plugin state as applicable.
- Warn users that the demo is public, changes are temporary, and personal/confidential data must not be entered.
- Display a countdown to the next reset in the Kanboard header using a dedicated server plugin.

The final domain, reset interval, hosting isolation, mail setup and reset implementation remain open. Document the setup separately in `SETUP-KANBOARD-DEMO.md` *(planned)*. The demo is not a prerequisite for the M0 technical rollout or the first interactive board release.

#### Built-in demo entry point

Once the demo is available, offer a separate **Try the demo** entry alongside connecting a user's own instance. Offer the three demo roles, using centrally configured public credentials and URL. Clearly identify demo sessions and display the public/reset warning. Use the same real API client, HTTPS checks and business logic as for any other instance; no mock API responses or special demo business logic. Unavailability of the demo must not affect normal use.

#### First client extension: Demo Reset Countdown

Implement the server plugin's minimal JSON-RPC extension to expose the next reset time. The reset job, server plugin and client must use the same authoritative schedule. The client extension displays the countdown when available, with localized text and theme support. Exact plugin name, API method and response contract remain open.

This is the first reference implementation of the general client extension architecture, ahead of more complex candidates such as Group Assign. Client extensions are integrated at compile time through normal reviewed contributions and activated at runtime per instance. Prefer reliable capability detection; allow manual activation where detection is unreliable. Missing, incompatible or failing extensions must not break core functionality or display irrelevant UI. No dynamic code download or plugin store. Each extension uses typed UI/action/behavior hooks when needed, the shared transport and explicit compatibility detection. Apply the same tests, review, license and security gates as core code. Design for extensibility from M0 without building a speculative framework before M2. Detailed extension points and interfaces belong to document 00 and related specifications.

### 4.4 Content rating, target audience & advertising

- Primary intended audience: adults using the app for professional or personal project organization. Adolescent use is also intended to remain possible; no app-level age verification or artificial age restriction.
- Complete the official content-rating questionnaire accurately; do not assume a particular PEGI/USK rating in advance.
- Verify target-audience declarations and applicable youth policies so that the intended audience is represented accurately and adolescent use is not unintentionally excluded.
- No ads, in-app purchases, paid premium features, subscriptions or monetization of user data. The app remains free.

### 4.5 Internal Testing rollout

Apply these steps to both the M0 technical rollout and regular releases. For M0, complete the pre-upload checks in §3.1 first and finalize milestone acceptance after the device check.

- [ ] Complete the applicable Play Console declarations and pre-upload acceptance checks.
- [ ] Build the signed AAB and verify the signing certificate (§2.3), version name and build number.
- [ ] Before each AAB upload, verify in Play Console that Play App Signing is enabled and the installer check is disabled for the release (§2.3).
- [ ] Create an Internal Testing release, upload the AAB and provide accurate release notes describing implemented functionality only.
- [ ] Roll out to Internal Testing, configure the tester list (including the developer's account), accept the opt-in link and verify installation and behavior on the Xiaomi Redmi A5 through Google Play.
- [ ] For M0, also invite the maintainer’s separate personal Google account. On the Redmi Note 15 Pro 5G, use that account to opt in and install the app from Google Play without USB debugging.
- [ ] On both M0 devices, launch the Play-installed app, change language and theme, verify persistence after restart and check that license notices are accessible offline.
- [ ] Verify rollout status and record the release outcome.

## 5. Implementation & Release Milestones

Milestones describe functional outcomes, not a complete feature-branch plan or guaranteed calendar schedule. Milestone acceptance and quality gates take precedence over calendar targets.

| Milestone | Scope and acceptance objective |
| --- | --- |
| **M0 – Project Foundation** | Flutter scaffold, repository and architecture structure, EN/DE localization, Light/Dark themes, global settings and independent configuration schema version, accessibility foundations, initial tests, GitHub Actions and release signing. Extension-ready architecture. **Complete the technical Internal Testing rollout and verification on both Redmi devices (§4.5).** |
| **M1 – Connected Read-only Board** | Review the Test Lab isolation exception first (Strategy 00 §7.4). Review US export requirements before implementing HTTPS/TLS or secure credential storage (§4.2). Secure connection management with separate global and per-connection settings (including multiple accounts on one server), verified User API login without administrator accounts, project selection, real swimlanes, columns and tasks, initial card layout with defined fields, density and text truncation, both semantic card color styles, foreground polling and manual refresh, connection health and portrait/landscape support. |
| **M2 – Interactive Board** | Precise bidirectional continuous multi-column drag-and-drop with exact insertion position, horizontal single-step transitions, vertical auto-scroll, stable gesture state, task movement and persistence, optimistic UI, local state rollback, scoped concurrency, failure feedback and mandatory server reconciliation including automatic actions. Refine icon contrast, test launcher masks and prepare store graphics. **First regular Internal Testing release: v0.1.0.** |
| **M3 – Task Management** | Create/edit tasks, user assignments, categories, tags and other relevant task properties; minimal updates, three-way field conflict detection, bounded RAM-only drafts and composite mutation partial-success handling. Decide on optional card density variants and finalize detail and editing layouts (Strategy 03 §5). |
| **M4 – Extensibility & Demo Environment** | Typed hook registry and concrete reference extension points, public demo instance, built-in demo entry, server-side reset countdown plugin and corresponding client extension. Demo infrastructure may be prepared independently earlier. |
| **M5 – Continuous Improvement** | Further Kanboard functionality, additional client extensions (e.g. SortBoardByDates, DelegateTask, Group Assign), community contributions and preparation for a stable public release; later features as approved in the Roadmap. |

### 5.1 Cross-document follow-up

| Document | Required alignment |
| --- | --- |
| 00 – Architecture & Code Conventions | Independent specification tests, implementation tests, CI/license tooling, localization/theme conventions, security, server authority and extension architecture. |
| 01 – API Specification | HTTPS-only transport, actual Kanboard API contracts, reconciliation requests and future extension API contracts. |
| 02 – State & Data Architecture | Global vs instance-specific settings, secure storage, cache/deletion rules, optimistic updates and reconciliation, extension activation and demo connection handling. |
| 03 – UI/UX & Interaction Specification | Portrait/landscape interaction, bilingual setup security panel, theme and language settings, semantic task colors, non-disruptive reconciliation, demo entry and countdown. |
| `SETUP-KANBOARD-DEMO.md` *(planned)* | Separate demo infrastructure and plugin setup specification. |
| `ROADMAP.md` | Maintain the public roadmap in alignment with the strategy, milestone acceptance and subsequent approved decisions. |

Open implementation details and external requirements identified above must be resolved in the appropriate follow-up documents or before the relevant release gate. No production launch date or stable-version date is committed by this document.
