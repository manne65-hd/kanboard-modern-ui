# Flutter Android bootstrap implementation report

Branch `scaffold/bootstrap-flutter-app` · 2026-12-29 · Ready for maintainer review. Commit and push are on hold.

## Scope and implementation

The active GDW guide matches the branch. This first M0 step delivers an Android-only bootstrap. The official generator ran in the existing repository after backup, with this command:

```sh
flutter create \
  --template=app \
  --empty \
  --platforms=android \
  --android-language=kotlin \
  --org=io.github.manne65_hd \
  --project-name=kanboard_modern_ui \
  --description="A modern, mobile-first Flutter client for Kanboard." \
  --no-overwrite \
  --no-pub \
  .
```

- Preserved the original README, MIT license, GDW history and configuration. The maintainer's GDW ruleset 0.1.3 and starter kit remain staged. Merged ignore rules and retained the app lockfile. Updated the M0 roadmap to separate completed work from future features.
- Set package `kanboard_modern_ui`, version `0.0.1+1`, display name `Kanboard Modern-UI` and matching application ID, namespace and Kotlin package `io.github.manne65_hd.kanboardmodernui`. Android reports minimum API 24 and target API 36.
- Kept startup in `lib/main.dart` and the testable Material 3 shell in `lib/app.dart`. The app shows only its name, with no arbitrary orientation lock. The maintainer approved the template's `material_ui` dependency. Removed the unused Material Icons font.
- After the first successful device build, added the approved SVG under `design/launcher/`, adaptive foreground and background, and legacy icons for five densities. The maintainer accepted the icon on the Redmi home screen. Contrast refinement is deferred.
- Packaged `THIRD_PARTY_NOTICES.md` and the Unicode/ICU and libjpeg-turbo texts. No branch guide deviations or independent specification test edits.

## Toolchain

Flutter 3.50.4 stable, Dart 3.14.4, Android Studio OpenJDK 25.0.4.1, Android SDK platforms 36 and 37.0, Build Tools 36.0.0, Gradle 9.5.0, Android Gradle Plugin 9.3.1 and Kotlin Android plugin 2.4.20. The build targets Java and Kotlin JVM 17.

## Approved strategy update

The maintainer approved clarifying dependency review in `.Strategy/00-architecture-and-code-conventions.md` §§6.1 and 6.3. The bootstrap exposed build-only dependencies with terms different from those of shipped components. Review actual use, including generated output, and document the evidence for each scope. Preserve the MIT license for project code, prefer permissive dependencies and require case-specific review for copyleft. No blanket exception was approved.

## Build tool review

The maintainer approved the [four build tool decisions](DEPENDENCY-LICENSE-REVIEW.md#build-tool-review) on 2026-12-29. Review of the 143 build-only entries is complete for this branch. JNA uses the Apache-2.0 option. The MPL 1.1 approval covers only the unchanged juniversalchardet 1.0.3 build dependency. Reassess affected components when versions or use change. Recipient access to notices remains a separate IAS check.

## Acceptance and final checks

| Check | Result and evidence |
| --- | --- |
| Formatting and analysis | Passed `dart format --output=none --set-exit-if-changed lib test` and `flutter analyze --no-pub`. Four files unchanged, no analyzer issues. |
| Automated tests | All 3 passed with `flutter test --no-pub -r expanded`. Implementation tests cover the Material 3 name and layout after rotation, upstream credits, linked license assets and representative terms. No independent tests supplied for this step. CI is planned for the quality gates branch. |
| Android build | Passed `flutter build apk --debug --no-pub`. Artifact `build/app/outputs/flutter-apk/app-debug.apk`, SHA-256 `ae9c6b5423c17ed8f2705164a13e3871383403141c27ee3fbd9eced8f072d45f`. |
| Physical device | Updated the Redmi A5 running Android 15 (API 35) over USB. Installed base.apk hash matched. Version 0.0.1, code 1. Launch succeeded, the centered name was visible in portrait and returning from Home restored the focused activity. The maintainer verified repeated launches and landscape on the earlier icon build. Initial rotation trouble cleared after a restart. No USB cause was established. |
| Artifact and licenses | APK integrity passed. All three notice assets matched the project files. The 650 SDK records had been verified against this same artifact hash. Generated NOTICES.Z was unchanged, 11 launcher resources were present and no OTF or TTF files remained. See the [license review](DEPENDENCY-LICENSE-REVIEW.md). |
| Repository | Reviewed staged, unstaged and untracked paths. Local GDW guides, generated documentation, IDE state, build outputs, local properties and signing files are ignored. Unstaged tracked diff passed whitespace checks. The staged starter kit retains two Markdown hard breaks in START-HERE.md lines 3–4. Verbatim license records retain upstream whitespace. |

## Remaining work

No known critical defect surfaced in the bootstrap checks. The debug build is for local testing. IAS clearance remains on hold pending recipient access to full notices and review of the actual distribution candidate. No Play upload, release signing or CI run was performed. M0 remains open. The next planned branch establishes quality gates. The maintainer retains final acceptance, commit and push authorization, PR approval and merge.
