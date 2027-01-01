# About and open-source licenses implementation report

## Scope and decisions

- Added separate drawer entries for About and Open-Source Licenses. Both pages start with the shared Kanboard acknowledgement, credit Frédéric Guillot and contributors, explain the independent client relationship and link to the upstream website and repository.
- About shows the existing launcher artwork, app identity, Manfred (Manne) Hoffmann with a GitHub profile link, MIT license, client repository, issue tracker and localized privacy draft. Both pages use the current language and theme. Central back and close symbols avoid adding the Material Icons font.
- Extended the Android channel to read installed package metadata and open fixed HTTPS destinations. The version is supplied to Flutter's license page as well. Missing metadata produces a localized message.
- Added the German privacy draft and reciprocal links. Updated the German README and roadmap links without moving any milestones. The draft still requires a verified contact, effective date and release review. The German GitHub link targets main and can only be verified there after merge.
- Two approved BSD-3-Clause packages for Markdown. No new permissions, specification tests or feature contract. The maintainer approved implementation tests for this presentation and platform integration work. No strategy changes or Branch Guide deviations.

## Offline notices and inventory review

The project MIT license is bundled alongside THIRD_PARTY_NOTICES.md, Unicode/ICU and libjpeg-turbo. The reader loads the original texts on demand. Flutter's showLicensePage provides the generated package registry. The settings probe also copies LICENSE.

Before the Markdown correction, the only inventory changes were LICENSE and AssetManifest.bin. All four notice files and the existing launcher image matched the repository bytes. The generated archive retained Flutter, Dart, Material UI, FreeType, JNI, shared_preferences and Vulkan validation notices. No new fonts or artwork were introduced. The existing native binaries, including Flutter, DataStore, JNI and debug Vulkan layers, retained their reviewed digests. The supplemental Android and Protocol Buffers notices remain in place. Recheck the actual distribution candidate before release.

## Verification before Markdown integration

Widget tests exercise both languages, both themes, rotation, attribution order, developer and document destinations, metadata failures, notice assets, navigation with locked settings and the built-in license route. The Android calls are mocked. The tests read the bundled notices and use a local text loader for large fixtures.

The full local quality script passed again after the navigation corrections. All 93 Flutter tests (66 unchanged specification tests and 27 implementation tests) and nine Python tests passed. Line coverage was 534/553 (96.6%). Formatting, analysis, documentation checks and API generation succeeded. The audit verified 56 app and 79 audit-tool hosted packages, 340 Gradle coordinates and scopes and 317 APK entries. Gradle emitted a non-blocking JVM native-access warning. Android build tools reported version 0.0.1 and build 1.

## First device pass — Redmi A5, Android 15 (2027-01-01)

The maintainer completed all 20 manual steps with the debug APK. Step 2 onward used the revised bilingual About introduction. The German privacy document was absent from main as expected. Its link remains a post-merge check.

| Steps | Observed result |
| --- | --- |
| 1–3 | Settings survived installation. Both drawer entries appeared. The expanded introduction, icon, developer, version 0.0.1, build 1, scrolling and back arrow were correct. |
| 4–6 | Both upstream links, the developer profile, repository and issue tracker opened and returned correctly. The full MIT text opened locally. |
| 7–10 | The overview showed the compact credit. Third-party notices, Unicode/ICU and libjpeg-turbo were complete and responsive. Fast scrolling caused slight thumb movement without disrupting the text. |
| 11–12 | Flutter displayed the German package list. The flutter, material_ui and shared_preferences entries opened and the list retained its scroll position. |
| 13–14 | Direct drawer navigation and offline reading worked. ADB confirmed airplane mode, disabled Wi-Fi and a cold start. Local documents and package details remained available. |
| 15–17 | The English introduction and privacy draft opened correctly. The dark interface, license pages, rotation and navigation worked in English. |
| 18–19 | At maximum device font size, English/dark and German/light were readable in both orientations. The German privacy link returned the expected HTTP 404 before merge. |
| 20 | The maintainer restored the original font size and both system defaults, checked both pages in German/light and confirmed back navigation. |

### Android task investigation

During step 18 Android recorded two activities in separate tasks in one process. The stored preferences remained English and Dark. A launcher cold start restored both. Repeated launcher starts reused the same task. Alternating a force-stop and bare component start with launcher starts reproduced two Recents entries, but only one active task in the controlled rerun. This supports a launch-path explanation without proving the cause of the earlier stale UI. CONTRIBUTING.md now documents launcher-style ADB starts. The manifest and persistence code remain unchanged.

## Corrections after the device pass

- Shared navigation marks distinguish external destinations (↗) from internal pages (›). Both versions of the acknowledgement use 👍. Decorative symbols are excluded from accessibility announcements.
- Widget tests verify marks on the drawer, About, license overview and acknowledgement links in English/light and German/dark at 1.3 text scale.
- The maintainer approved [flutter_markdown_plus 2.0.2 and markdown 7.4.0](MARKDOWN-EVALUATION.md). ThirdPartyNotices formats only the bundled Markdown asset. The embedded Protocol Buffers terms remain verbatim to preserve indented conditions. Users can switch to the full original text.
- Image references render alt text only. Two local links open bundled notices. Only the Kanboard site, upstream repository and Apache 2.0 URL can open externally from Markdown, on explicit taps. All other targets are ignored.
- The reviewed change to NOTICES.Z was reproduced in the app APK. No native artifacts changed. The tests cover the original-text toggle, theme and orientation changes, image suppression, link restrictions and the complete unmodified Protocol Buffers text.

## Verification after Markdown integration

The complete local quality script passed with 95 Flutter tests (66 unchanged specification tests and 29 implementation tests), 579/602 lines covered (96.2%) and nine Python tests. Formatting, static analysis, documentation checks and API generation passed. The audit verified 58 hosted app packages, 79 audit-tool packages, 340 Gradle coordinates and scopes and 317 APK entries. The JVM native-access warning remains non-blocking.

The debug APK was installed on the Redmi A5 and launched using the launcher intent. The installed APK matched the local build by SHA-256.

### Redmi A5 retests — all seven passed

| Retest | Observed result |
| --- | --- |
| 1 | The navigation symbols clearly distinguished external links from internal pages. |
| 2 | The compact acknowledgement displayed 👍. The maintainer found the formatted notices easier to read. |
| 3 | Switching between the original text and the formatted view worked in both directions. |
| 4 | All three external links and both local license links opened the intended destinations. Returning preserved the scroll position. |
| 5 | Both views remained readable in the dark theme. Landscape mode showed no clipping, and links were easy to distinguish. |
| 6 | In airplane mode, Markdown rendering, the original view and both local license links worked without network access. |
| 7 | ADB confirmed airplane mode, disabled Wi-Fi and a cold start using the launcher intent. The dark theme, offline formatting, view switching, both local links and back navigation still worked. |

After retesting, the maintainer disabled airplane mode and restored System default for the theme.

## Final assessment

The branch is ready for maintainer review against the four criteria in §7 of the M0 acceptance checklist. Both roadmaps mark the localized About and license views complete. AGENTS.md now includes the privacy policy in the same-branch translation rule.

| Criterion | Evidence |
| --- | --- |
| Upstream acknowledgement | Both pages open with the Kanboard panel. In the maintainer-approved About layout, the two scope sections precede the thanks to Frédéric Guillot and contributors within that panel. The license overview starts directly with the thanks. Both explain the independent client relationship and put the upstream links before other credits. |
| Identity, version and resources | The device showed version 0.0.1, build 1. The developer, source, issues, English privacy draft and local licenses opened successfully. Both privacy drafts are labeled. Live verification of the German link depends on the merge. |
| Attribution review | The APK review covered generated notices, native libraries, fonts and artwork. The two approved Markdown dependencies added exactly their own license entries. |
| Localized and accessible presentation | The device checks covered English and German, light and dark themes, rotation, maximum device font size and offline use. The screens use the app's own artwork and make its independent status clear. |

## Follow-up

- After merge, open the German privacy link from the app and confirm that GitHub serves PRIVACY.de.md from main with the draft warning.
- The maintainer deferred improving Markdown link contrast in the light theme. Dark theme contrast was satisfactory. Monitor scroll thumb movement during fast scrolling in long documents.
- Before the applicable release, verify the privacy statements, contact and effective date and review the actual distribution candidate. Roadmap reorganization remains separate.
