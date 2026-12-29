# Quality gates implementation report

Work in progress on `scaffold/establish-quality-gates`, based on `131e863`. Local checks and license audit implemented. Remote verification of the renamed workflow and final acceptance remain pending. No scope deviations.

## Local verification

Run `./tool/check_quality.sh` as described in CONTRIBUTING.md. Verified with Flutter 3.50.4 stable (fd84ba6db8) and Dart 3.14.4 on macOS x64. The application lockfile was unchanged after enforced resolution. Formatting checked four Dart files without rewriting them. Analysis passed with fatal warnings and infos. Flutter maintains the original build and native platform exclusions. No application or test directory was excluded.

An implementation probe uses a temporary package, the actual analyzer configuration and resolved package paths. A valid declaration passed. Missing documentation and a block doc comment each failed separately with the expected rule and source location. The examples never enter the application tree.

Four Flutter implementation tests passed. The added startup test calls the real main function. Automatic test discovery covers future transferred tests. No specification tests were present or authored. LCOV initially reported only app.dart. With startup exercised, it reports app.dart (2/2) and main.dart (1/1). These three instrumented lines say little about future feature coverage. No percentage threshold applies. Native dart doc generated two public libraries with zero warnings and errors. Git ignores doc/api and coverage.

## License tool evaluation

Tests used a temporary Pub cache and copies of the resolved package metadata. No checker entered the application manifest or lockfile. The first Very Good CLI help invocation installed shell completion. Its appended shell block was reverted and generated completion files moved to temporary storage. Use a disposable HOME and PUB_CACHE for future isolated runs.

| Candidate | Observed result |
| --- | --- |
| [very_good_cli](https://cli.vgv.dev/docs/commands/check_licenses) 1.8.0 | All 27 hosted package names and licenses matched the bootstrap inventory. MIT tool license. |
| [license_checker](https://pub.dev/packages/license_checker) 1.6.2 | Native YAML configuration. Exit 70 with the same two allowed licenses. Reported missing standalone licenses for flutter_test and flutter_localizations and classified the multi-license sky_engine archive as MIT. |
| dart_license_checker 1.2.1 and license_checker_for_github_action 0.0.6 | Registry manifests declare pre-Dart-3 SDK upper bounds. Lower priority on this toolchain. Neither was executed. |

The maintainer approved very_good_cli 1.8.0 for hosted Dart dependencies. The pilot command below tests two licenses. Policy and supplemental checks remain subject to approval.

```bash
very_good packages check licenses --dependency-type=direct-main,direct-dev,transitive --allowed=BSD-3-Clause,Apache-2.0
```

- Exit 0 for 24 BSD-3-Clause and three Apache-2.0 detections. The CSV report matched the [manual baseline](../bootstrap-flutter-app_2026-12-28_23-16/DEPENDENCY-LICENSE-REVIEW.md) by name and license.
- Exit 78 with a temporary BSD-only policy. The checker identified clock, fake_async and material_color_utilities.
- Exit 78 after redirecting only the isolated package configuration for transitive async to a synthetic unclassified license. Real package files were unchanged.

## Native inventory comparison

An offline Gradle resolution on this branch reproduced all 193 bootstrap coordinates with identical versions and scopes. Of these, 143 were build-only, 43 were on both debug compile and runtime classpaths, six were runtime-only and one was compile-only. This comparison checks the graph only. It does not verify binary contents or release variants.

## Approved strategy update

The maintainer approved the three checks and mandatory review of every native change. Updated `.Strategy/00-architecture-and-code-conventions.md` §6.3 to pin the checker and distinguish the hosted, native and packaged inventories. Clarified fail-closed handling of additions, removals, versions and scopes. Updated the stale tooling reference in `.Strategy/04-release-and-store-checklist.md` §3.1 without changing release requirements. The split is necessary because hosted-package detection omits the SDK, Gradle and bundled material.

## Three local license checks

- The isolated `tool/license_audit/` manifest and lockfile pin very_good_cli 1.8.0 and its dependency tree. No global installation or application dependency change. The tool graph returned 79 detections including the CLI (63 BSD-3-Clause, 12 MIT, three Apache-2.0 and one BSD-2-Clause). Four SDK packages are checked separately by name with the Flutter version and engine revision. The application returned the 27 expected hosted licenses.
- The Gradle init script checks build and debug classpaths against 193 reviewed coordinates. `config/licenses/policy.json` records 15 exact build approvals and their bootstrap decision references. Changes require manual review of the affected terms and evidence. The graph comparison does not independently reclassify POM terms or authenticate unchanged Maven coordinates.
- The APK baseline came from the reviewed bootstrap debug APK (SHA-256 `ae9c6b5423c17ed8f2705164a13e3871383403141c27ee3fbd9eced8f072d45f`). It covers 80 entries including the Dart kernel by presence only. It checks generated notices after decompression, selected Android resources, native binaries and all Flutter assets. All three supplementary documents must also match the source files.
- Seven Python implementation tests exercise accepted and missing results, unsupported sources, scope and coordinate changes, approval restrictions, modified or missing notices, new fonts and binary changes. They use isolated inputs. No specification tests were created.

## GitHub Actions

Configured `.github/workflows/quality.yml` for pushes and pull requests with the stable job name `KB-MUI – Code Quality`. The job uses Ubuntu 24.04, Java 25, Android API 36, Build Tools 36.0.0, NDK 28.2.13676358 and the SHA-256-pinned Flutter 3.50.4 Linux archive. Checkout and coverage upload are pinned to full revisions. The job invokes the same local script with read-only repository permissions. Only the successful LCOV result is uploaded for seven days.

Local verification passed actionlint 1.7.12. A temporary copy of tracked and pending files without ignored build state passed the complete script under CI and GITHUB_ACTIONS on macOS with existing SDK and dependency caches. The debug build regenerated the wrapper. All 193 Gradle coordinates and 80 APK entries matched. Java 25 emitted a non-fatal native-access warning from Gradle. This run did not execute the Ubuntu setup or GitHub artifact upload.

## First push and follow-up

[Push run on b860e42](https://github.com/manne65-hd/kanboard-modern-ui/actions/runs/52518840292/job/162482806951) failed after 8m42s. The checks took 6m43s including 294.8s for assembleDebug. All 193 Gradle entries matched. Only the debug isolate snapshot differed. The coverage upload was skipped.

Flutter's Android debug target copies the host engine's isolate_snapshot.bin. The macOS x64 SDK and local APK both yielded SHA-256 starting with a4e40559. The [Linux x64 engine archive](https://storage.googleapis.com/flutter_infra_release/flutter/9cd60c2018612c4602571f959abc20236181c996/linux-x64/artifacts.zip) independently yielded fc3b8016, matching the complete CI digest. The APK inventory now pins one full digest per reviewed host. Cross-host substitutions, altered values and unknown hosts fail. Substituting only the official Linux snapshot digest in the local inventory matched all 80 Linux expectations. This simulation does not replace an Ubuntu run.

Pinned actions/cache v5.1.0 for the verified Flutter archive, hosted Pub packages and Gradle downloads. No build products or reports are cached. No cache limit, billing setting or strategy change was needed for this follow-up.

The follow-up passed actionlint, git diff --check and the complete local quality script on macOS, including four Flutter tests, seven Python tests, 193 Gradle coordinates and 80 APK entries.

## Runner disk space

[Push run on 4eb235d](https://github.com/manne65-hd/kanboard-modern-ui/actions/runs/52521682665/job/162492425383) failed after 8m13s with no space left while copying the debug APK. The snapshot check, coverage upload and cache saves did not run. The job did not measure which files exhausted the disk.

Before checkout, the hosted Linux job now removes unused .NET and Haskell installations from fixed locations. It prints installation sizes and available space for the workspace and temporary storage before and after cleanup, before the quality script and even if the script fails. Cache and quality steps are unchanged. Local validation covered actionlint, Bash syntax and a mocked cleanup with a directory, a missing path and a symlink. The [first successful attempt](https://github.com/manne65-hd/kanboard-modern-ui/actions/runs/52523942577/job/162500110355) freed about 10 GiB, verified all 80 APK entries, uploaded coverage and saved three caches in a 9m05s job. The [repeat attempt](https://github.com/manne65-hd/kanboard-modern-ui/actions/runs/52523942577/job/162506344751) restored all three caches and passed in 7m45s. Both used commit c0b4b23 before the naming changes.

## CI naming

The maintainer approved `KB-MUI – CI`, `KB-MUI – Code Quality`, `kb-mui-line-coverage` and `kb_mui_license_audit` to distinguish the app from upstream Kanboard. CONTRIBUTING.md documents the convention. The application package, classes and individual steps are unchanged. No strategy changes were needed for these follow-ups. Local verification passed actionlint, seven Python implementation tests and the full license audit (79 tool packages, 27 app packages, 193 Gradle coordinates and 80 APK entries).

## Remaining work

After push authorization, verify the renamed check and coverage artifact on GitHub and confirm the PR checks. CONTRIBUTING.md describes how the maintainer can require KB-MUI – Code Quality in main-requires-pr. Repository settings have not been verified. Keep manual review of uninspected material, release variants, notice access and distribution obligations. No Play uploads or GitHub settings changed.
