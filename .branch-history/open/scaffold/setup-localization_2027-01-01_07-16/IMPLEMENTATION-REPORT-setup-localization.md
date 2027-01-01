# Localization implementation report

## Approved strategy refinement

The maintainer approved the language selection rules in `.Strategy/00-architecture-and-code-conventions.md` §11.1. Flutter follows the ordered device preferences with English as fallback. The picker keeps System default first and sorts available translations by native name, ignoring decorative emoji. This keeps the list stable across UI languages without changing the fallback. Regional variants use qualifiers where needed.

## Implementation and scope

- English and German ARB files contain the translations. Flutter generates the Dart API locally. The app loads the existing settings record before showing the overview and uses the controller's confirmed locale. Storage errors are localized and protected records cannot be overwritten.
- The drawer opens a language picker. The temporary home screen uses the existing launcher artwork, describes the preview and links to the localized README and roadmap. Android accepts only four document filenames and opens their fixed GitHub URLs on explicit request. No server connection or theme picker is included.
- The maintainer agreed to use Flutter's built-in resolution and the existing application settings contract. No new feature contract or independent tests were needed. No deviations from the Branch Guide.

## Dependencies and APK review

The maintainer approved declaring the existing Flutter SDK localization package and intl 0.20.3 directly for framework localization and generated Dart accessors, respectively. Both use BSD-3-Clause terms. The lockfile changes only their dependency classification. No new packages, platform permissions or third-party assets are required.

The APK inventory change is limited to the launcher PNG and AssetManifest.bin. The bundled PNG matches the repository file byte for byte. The manifest contains the same notices and Material shader plus that PNG. Existing native checksums remain unchanged.

## Verification

The 81 Flutter tests passed, including the 66 unchanged settings specification tests. Line coverage was 273/281 (97.2%). Widget tests cover startup, rotation, ordered preferences, fallback, live switching, restart with the same storage, theme preservation, storage failures and document requests using a mock channel. An implementation test verifies translation keys and nonempty values.

The full local quality script passed, including formatting, static analysis, documentation lint probes, API documentation, nine Python tests and the debug APK build. The audit verified 56 hosted app packages, 79 audit-tool packages, 340 Gradle coordinates and scopes and 316 APK entries. Gradle emitted a non-blocking JVM native-access warning.

## Redmi A5 integration test — passed

On 2027-01-01 the maintainer completed all 16 manual steps with the debug APK on a Redmi A5 (Android 15, API 35). ADB confirmed cold starts after force-stopping the app for the persistence checks.

| Steps | Observed result |
| --- | --- |
| 1–3 | German appeared on first launch with German device settings. The drawer and picker showed the expected labels, emoji, order and selection. Choosing English updated the UI immediately. |
| 4–6 | Explicit English survived a cold start. Returning to System default restored German immediately and retained the automatic selection after another cold start. |
| 7–8 | All four GitHub links opened the correct README and roadmap translations after the repository became public. Returning to the app preserved its language. |
| 9–10 | The overview scrolled and the picker remained usable in landscape. Explicit German survived rotation back to portrait and a cold start. |
| 11–13 | Explicit German remained active when Android switched to English. System default then followed English and returned to German after Android switched back. |
| 14–15 | With French, German and English in that order, Flutter selected German. With French alone, the app fell back to English, including the picker title. System default stayed selected. |
| 16 | The maintainer restored German on the device and confirmed the app returned to German with System default selected. |

Android logged a background process termination and restart during step 13. That step verified recovery. In step 15 the maintainer observed the live transition from German to English on returning through Recent Apps, with no visible restart. Process continuity for that transition was not independently traced.

The checks covered visual labels and navigation. Screen reader behavior was not tested on the device.

## Final assessment

The implementation and verification results satisfy all six localization criteria in §5 of the M0 acceptance checklist. Both roadmaps now track localization and theming separately. The theme selector remains scheduled for `scaffold/setup-theming`. Screen reader testing and release-build memory profiling remain follow-up work.

The branch is ready for maintainer review. GitHub Actions will run when the pull request opens.
