# Kanboard Modern-UI — Implementation Starter Kit

**Phase:** M0 — Project Foundation  
**First branch:** `scaffold/bootstrap-flutter-app`  
**Audience:** Implementation agents and the maintainer

This package coordinates the initial scaffolding branches. It does not replace the version-controlled project strategy or authorize implementation of the entire plan in a single branch.

## 1. Start every scaffold branch here

1. Read the root `AGENTS.md`, identify the actual checked-out branch, and read the matching GDW Branch Guide through `.ai-local/BRANCH_GUIDE.md`. Verify that it is current.
2. Read `.Strategy/README.md`, `.Strategy/00-architecture-and-code-conventions.md`, the relevant sections of documents 01–04, and the root `ROADMAP.md`, `CONTRIBUTING.md` and `PRIVACY.md` as applicable.
3. Read [SCAFFOLDING-PLAN.md](SCAFFOLDING-PLAN.md) and [ACCEPTANCE-CRITERIA.md](ACCEPTANCE-CRITERIA.md). Select only the entry matching the active branch.
4. Inspect the repository and current implementation. Confirm prerequisites and report any missing or ambiguous requirements, technical choices or conflicts. Ask the maintainer to decide before implementation where required.
5. Present a short implementation plan and the relevant acceptance checklist. Wait for authorization under the repository workflow. Never create or switch development branches independently.
6. Implement, verify and report only the agreed scope. Update approved strategy refinements and the roadmap when evidence supports a change. Create the branch-specific Implementation Report before final commitment and push, as required by `AGENTS.md`.

Paths beginning with `.Strategy/`, `test/`, `lib/` or other repository folders are relative to the development repository root, not to this historical starter-kit directory.

## 2. Shared kit and branch lifecycle

The maintainer places these three files in the actual GDW history directory associated with `scaffold/bootstrap-flutter-app`. That directory and its contents are version-controlled and remain available after the Git branch is merged and deleted. Later scaffold Branch Guides reference the shared kit; do not copy it into every branch.

Use the actual GDW-generated path, including any timestamp. If a guide points to an old location after archival, ask the maintainer to correct it; do not invent a replacement path or a new history directory.

The development agent must not author independent Specification Tests. Follow root `AGENTS.md` and Strategy 00 §§7.2–7.5: approved public contracts precede independently authored tests, which are transferred from the isolated Test Lab. The implementation agent owns implementation tests, may run and diagnose approved specification tests, and must not silently revise their expectations.

## 3. Known environment and identity

The maintainer successfully ran a separate Flutter smoke application on the physical Xiaomi Redmi A5, including Hot Reload. Android-emulator problems on the MacBook are deferred and are not a blocker. Re-verify the actual Kanboard Modern-UI application on the physical device; a successful separate smoke test is not project acceptance.

| Property | Approved value |
| --- | --- |
| Display name | Kanboard Modern-UI |
| GitHub repository | `manne65-hd/kanboard-modern-ui` |
| Flutter package name | `kanboard_modern_ui` |
| Permanent Android application ID | `io.github.manne65_hd.kanboardmodernui` |
| Developer namespace prefix | `io.github.manne65_hd` |
| Initial app version | `0.0.1+1` |
| License | MIT |
| Initial release target | Android |
| Languages by M0 acceptance | English and German |
| Themes by M0 acceptance | System default, Light, Dark |

The actual installed Flutter/Dart, Android SDK, JDK and Gradle versions are to be inspected and recorded, not guessed. Keep the reproducible application lockfile. Do not prescribe an unverified SDK version or change the permanent application ID without approval.

## 4. Scope guardrails

- Use Flutter's official project generator and built-in facilities where appropriate. Preserve the existing repository, documentation, GDW configuration and history.
- Create only files, services and interfaces needed by the current step. The example folder tree in Strategy 00 is a target structure, not a file-generation checklist.
- Keep Kanboard authoritative. No independent backend, fake server, persistent business-data cache, telemetry, insecure transport or speculative plugin framework.
- Do not expose unimplemented features in the UI. Do not introduce the Kanboard API, board interaction, task editing or demo extension during M0 unless the maintainer separately approves a change of scope.
- New direct dependencies require documented justification and maintainer approval; inspect actual resolved versions, transitive licenses and privacy implications. Use English source documentation from day one.
- No credentials, signing files, production endpoints, confidential fixtures or private account details in versioned files, logs or reports.

## 5. Earliest runnable Android checkpoint

The priority is to establish a genuine, minimal application and prove it on the Redmi A5. An early Internal App Sharing (IAS) upload is permitted before full M0 completion only when every applicable mandatory gate in Strategy 04 §3.1 has been met. IAS is not regular Internal Testing, production publication or proof of account-inactivity compliance.

The maintainer performs Play Console actions, confirms account-specific requirements and authorizes distribution. Do not wait for full automation, the test-lab setup, complete localization/theming, the dedicated upload key or a demo server if the early IAS gates already pass. License compliance itself remains mandatory.

See the distinct IAS readiness checklist in [ACCEPTANCE-CRITERIA.md](ACCEPTANCE-CRITERIA.md). If a gate is not met, report the specific blocker and propose the smallest corrective step.

## 6. First handoff to Codex

The maintainer may use this prompt after creating the first GDW branch and placing the kit in its actual history directory:

> Read the root AGENTS.md, the active GDW Branch Guide, the relevant current strategy documents and the shared M0 Implementation Starter Kit. We are working exclusively on scaffold/bootstrap-flutter-app. Inspect the repository and installed Flutter toolchain. Propose the exact bootstrap commands and the implementation and verification plan for this branch, including preservation of existing files, the approved permanent app identity and the provisional Android icon. Ask me to resolve any open choices before proceeding. Do not start subsequent scaffold branches.
