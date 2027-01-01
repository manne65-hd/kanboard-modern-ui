# Theme selection implementation report

## Scope and decisions

- Centralized Material 3 themes in `lib/core/theme/app_theme.dart`. The app uses the existing blue seed (#245CC2) with light (#F1F5F9) and dark (#0F172A) slate backgrounds. Device wallpaper colors and Kanboard task colors are outside this scope.
- Connected MaterialApp to the confirmed ThemeMode in SettingsController. System mode follows platform brightness without persisting the resolved brightness. Manual choices apply after a successful write. Storage failures preserve the previous choice.
- Added a localized Design / Theme drawer entry and updated both preview texts. Language and theme share a selection dialog with a check mark and text labels. Both controls respect storage locks.
- The maintainer approved reusing revision 3 of the application settings contract and Flutter's standard theme resolution. No new contract, specification test, dependency or storage schema change was needed.
- Marked the existing separation of models, services, controllers, screens and widgets complete in both roadmaps. No strategy documents changed. No deviations from the Branch Guide.

## Theme menu refactoring

After the Redmi test, the maintainer requested a separate `lib/widgets/theme_menu.dart` to mirror LanguageMenu. HomeScreen passes the confirmed mode and callback to ThemeMenu, which supplies the localized labels, symbols and option order to the shared SettingMenu. Storage and selection behavior are unchanged. The refactored build was verified locally without repeating the device test.

## Verification

Implementation tests check Material 3 brightness, surface colors and a minimum 4.5:1 contrast ratio for selected text/background pairs. Widget tests exercise system brightness changes, manual overrides across app reconstruction, language independence, cancellation, write failure and retry, locked settings, Android touch targets and labels, and rotation with German text at 200% scale.

The full local quality script passed again after the extraction. All 89 Flutter tests (including 66 unchanged specification tests) and nine Python tests passed. Line coverage was 306/314 (97.5%), including 11/11 measured lines in ThemeMenu. Formatting, analysis, documentation checks and debug APK generation passed. The audit verified 56 hosted app packages, 79 audit-tool packages, 340 Gradle coordinates and scopes and 316 APK entries. Gradle emitted a non-blocking JVM native-access warning.

## Redmi A5 integration test — passed

On 2027-01-01 the maintainer confirmed all 16 manual steps with the debug APK on a Redmi A5 running Android 15 (API 35). ADB confirmed cold starts after force-stopping the app in steps 4, 8, 11 and 16.

| Steps | Observed result |
| --- | --- |
| 1–4 | The app opened in German with the light system theme. Labels, symbols and selection marks were clear. Selecting Dark changed the app immediately and survived a cold start while Android stayed light. |
| 5–8 | System default restored the light theme and followed Android into dark mode. Explicit Light survived a cold start while Android stayed dark. The language remained on System default. |
| 9–11 | Switching to English preserved Light. Switching to Dark preserved English. Both explicit choices remained selected after a cold start. |
| 12 | Both themes were readable in landscape. The overview scrolled and the picker worked. English and Light remained selected after returning to portrait. |
| 13–14 | At the device's maximum font size, the English light interface and German dark interface remained readable and operable. The maintainer checked German in both orientations, including the drawer and both pickers. |
| 15–16 | With both settings back on System default, the app followed Android from dark to light. After a cold start the app displayed German and the light theme, with both settings still explicitly showing System default. |

The device checks covered touch interaction and visible selection indicators. Keyboard focus and screen reader behavior were not independently tested on the device.

## Final assessment

The branch meets all five criteria in §6 of the M0 acceptance checklist and is ready for maintainer review.

| Criterion | Evidence |
| --- | --- |
| Centralized Material 3 themes and localized choices | AppTheme defines both themes. The picker offers all three modes in English and German. |
| System changes, immediate overrides and persistence | Steps 1–8 and 15–16 verified both directions of system changes and cold starts with each selection. |
| Independent settings | Steps 9–11 and the existing settings tests verified that each preference survives changes to the other. |
| Readability and interaction | Steps 12–14 covered rotation, scrolling and maximum device font size. Automated checks covered color contrast and touch targets. |
| Automated and physical verification | The local checks passed and all 16 device steps are documented above. |

Both roadmaps now mark app-wide theme selection complete. Kanboard task colors remain outside this branch.
