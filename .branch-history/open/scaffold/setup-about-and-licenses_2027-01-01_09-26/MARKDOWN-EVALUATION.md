# Markdown renderer evaluation — approved by the maintainer on 2027-01-01

## Scope and compatibility

Use only for the bundled THIRD_PARTY_NOTICES.md. Keep MIT, Unicode/ICU and libjpeg-turbo as original plain text. Flutter's package registry remains separate. The initial evaluation ran in isolation. After approval, the app pinned flutter_markdown_plus to 2.0.2 and locked its transitive dependency markdown to 7.4.0.

An isolated copy used the existing lockfile, Flutter 3.50.4 and Dart 3.14.4. Pub added exactly two packages and changed no existing versions.

| Package | Role | License | Source |
| --- | --- | --- | --- |
| flutter_markdown_plus 2.0.2 | Direct Flutter widget renderer | BSD-3-Clause, Flutter Authors | [pub.dev](https://pub.dev/packages/flutter_markdown_plus/versions/2.0.2) |
| markdown 7.4.0 | Transitive Dart parser | BSD-3-Clause, Dart project authors | [pub.dev](https://pub.dev/packages/markdown/versions/7.4.0) |

The renderer requires Flutter >=3.47.0 and Dart ^3.13.0. Its other runtime dependencies are already present (Flutter, cupertino_ui 1.1.8, material_ui 1.14.0, meta 1.19.0 and path 1.9.1). The parser requires Dart ^3.9.0 and reuses args 2.7.0. Neither package adds a native plugin. The renderer is a community successor to flutter_markdown. Its 2.0.2 release documents the 2.0.1 implementation. Both packages ship source, tests and changelogs.

## Evidence

- Reviewed both installed LICENSE files. Retain the copyright notices, conditions and disclaimers and observe the non-endorsement clauses. Both are allowed under Strategy 00. No additional NOTICE file was found in the package roots.
- The license checker verified 58 hosted app packages and 79 audit-tool packages. The debug build succeeded. All 340 Gradle coordinates and scopes matched the existing inventory.
- The unmodified APK gate rejected exactly one inventory change, the decompressed NOTICES.Z digest. Comparing package/text pairs showed two additions and zero removals. Each new text matched its package LICENSE. All other checked entries, including native binaries, matched. The branch build reproduced this change. The original package/text pairs were preserved, the two additional texts matched the installed licenses, and the reviewed digest was then updated without changing the audit logic.
- An isolated MarkdownBody widget test rendered the bundled document in light and dark at 130% text scale in portrait and landscape. It checked the upstream credit and Protocol Buffers terms through the closing disclaimer. No device test of the renderer has been performed.

## Recommended boundaries

Use the exact reviewed versions initially. Render local content with theme-aware Flutter widgets. Override imageBuilder to disable network and file images. Handle only the existing upstream links, the Apache 2.0 URL and the two local notice files, on explicit taps. Do not fetch Markdown or render server-provided content. Preserve all license terms, including the indented BSD conditions. Keep the original file available as a fallback. Isolate the renderer in one widget so it can be replaced without affecting other documents.
