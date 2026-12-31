# Independent testing setup — interim report

## Stage 1

The root setup guide and workflow adapt the original branch documents for PR-only CI. AGENTS.md, CONTRIBUTING.md and ROADMAP.md now distinguish organizational separation from verified technical isolation. The roadmap also records the existing CI and documentation checks. The agreed contract format uses templates/FEATURE-CONTRACT.md and a stable contracts/<module>/<feature>.md path in both repositories. The maintainer approved revision 2 of the disposable temperature converter exercise on 2026-12-30. It supersedes the draft after review identified physically invalid lower bounds. No tests have been approved for transfer.

## Strategy and limitations

Earlier in this branch the maintainer updated .Strategy/00-architecture-and-code-conventions.md §7.4 and .Strategy/04-release-and-store-checklist.md §3.2 to permit the private Lab remote and temporary organizational separation while working towards the first uploadable Android build. This qualifies the original technical isolation gate. Technical isolation is unverified and must remain disclosed in handoff reports. Review the exception after that build. Stage 1 updated only the documentation links in .Strategy/README.md within the strategy directory.

## Verification

The full local quality script passed, including four Flutter tests, seven Python tests, API documentation, the debug build, both hosted license inventories, 193 Gradle coordinates and 80 APK entries. Gradle emitted a non-fatal Java native-access warning. Local Markdown targets and the contract module and filename were checked. Dart 3.14.4 resolved test 1.34.0 offline in a disposable package and the runner displayed help. No application changes, new tests or Lab access were needed for this documentation stage.

## Pending rehearsal

Transfer the approved contract to the Lab, review the independent Lab delivery, rehearse transfer and record actual RED, GREEN and any refactoring in disposable development-side history. No rehearsal results or CI run are claimed yet.
