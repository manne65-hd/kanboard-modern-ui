# Implementation Report — Prepare release signing

## In progress

The maintainer created the dedicated upload key outside Git and confirmed that the restored encrypted backup opened with the expected alias and certificate. The restored file matched the original byte for byte and was removed. The previous local properties generator was removed. No local key.properties file was present.

Gradle uses dedicated JKS signing for release builds. The approved interactive helper in tool/build_release.py resolves locked dependencies before prompting, refuses non-interactive or echoed input and supplies runtime signing inputs through the build environment. The helper requests a single-use Gradle process and disables configuration and build caches. Build subprocesses can access the credentials. Only sign trusted code. Machine-specific instructions are kept outside the repository. No Branch Guide deviations.

## Strategy update

The maintainer approved a US export review in `.Strategy/04-release-and-store-checklist.md` §§4.2 and 5. M1 introduces network encryption and credential storage beyond the current scaffold. Review both before implementing either feature and document the assessment and any required actions. The review remains open.

The maintainer approved disabling the Google Play installer check while retaining Play App Signing. `.Strategy/04-release-and-store-checklist.md` §§2.3 and 4.5 document the decision and the pre-upload check to preserve alternative distribution options. The maintainer toggled the setting off. The maintainer’s Play Console screenshot confirmed zero of one automatic protection services active before upload.

## Checks and remaining work

- The offline Gradle debug build succeeded without credentials. The release prerequisite stopped at verifyUploadSigning without a password as intended.
- All 12 Python implementation tests passed, including three helper tests using synthetic input and mocked processes.

## First signed candidate

The maintainer built the AAB locally in 121.0 seconds. The reviewed file is 50,327,211 bytes with SHA-256 `6f342f737188393e1bd006f55a8ff89b7c79a16d4849f4b3b06cccefb423d6d8`. The hash was unchanged after verification.

- Bundletool 1.18.3 validation passed. The base manifest declares `io.github.manne65_hd.kanboardmodernui`, version `0.0.1`, code 1, minimum SDK 24 and target SDK 36. No debug flag or Internet permission was present.
- Jarsigner verified the signature. The self-signed 2048-bit RSA certificate matches the local upload certificate and expires on 2054-05-19. Its SHA-256 fingerprint is `B4:93:80:43:B0:EF:F9:41:6C:76:4C:3D:36:CA:C3:78:DE:47:13:21:D7:58:79:3D:3D:7F:0F:9B:C5:9B:D7:9D`.
- Jarsigner reported no trusted CA path, no timestamp, unsigned POSIX attributes and a JarInputStream discrepancy. The JAR manifest is the final ZIP entry. A verifying JarFile read every payload entry to EOF and found exactly one matching signer on each of 401 entries, excluding the three signature metadata files. All 404 paths were unique and ZIP integrity passed.

## Release component review

- The existing checks passed for 58 hosted project packages, 79 audit-tool packages and 317 debug APK inventory entries. A separate local Gradle inventory used release compile/runtime configurations. All 340 coordinates and scopes matched the approved graph after substituting only the four Flutter release variants at the same engine revision in memory. Of 91 runtime coordinates, 84 were Apache-2.0, three BSD-3-Clause and four covered by Flutter notices. No baseline changes or additional license approvals were needed.
- All 12 Flutter assets matched the checked debug APK, including the generated license archive. The project license, third-party notices, Unicode/ICU and libjpeg-turbo texts matched repository bytes. No bundled font files or debug Vulkan layer binaries were found. Of 216 PNGs, 206 matched debug bytes. All ten repackaged launcher images matched source pixels visually, with only fully transparent pixel RGB differences in the largest foreground.
- ARM64, ARMv7 and x86-64 each contain the app AOT library, Flutter engine, Dart JNI and DataStore counter. All 12 binaries matched stripped release outputs. DataStore matched the debug inventory. The merged engine binaries matched the installed release SDK archives and JNI matched the plugin outputs. Applying NDK strip to the merged engine and JNI inputs reproduced all six packaged binaries byte for byte.
- These candidate checks were performed locally. The repository automation still targets the debug APK. Review any rebuilt candidate separately.

## Local quality checks

The full `tool/check_quality.sh` run passed. Formatting checked 35 files without changes. Strict analysis, documentation lint probes, API documentation, all 95 Flutter tests (579/602 lines covered, 96.2%) and 12 Python tests passed. The debug build and license checks verified 79 tool packages, 58 project packages, 340 Gradle coordinates and scopes and 317 APK inventory entries. The JVM native-access warning was non-blocking. The signed AAB retained the exact SHA-256 digest recorded above after the debug rebuild.

## Internal Testing checkpoint

The maintainer published version 0.0.1 (build 1) to Google Play Internal Testing on 1 January 2027 at 19:24 CET. Play Console showed the track as active and the release as available to internal testers, with Play App Signing enabled and automatic protection disabled. The maintainer confirmed successful Play Store installations on the Redmi A5 and Redmi Note 15 Pro 5G. Both launchers displayed the correct icon and app name. The store listing still displayed temporary information.

M0 acceptance remains open pending startup, language and theme persistence across restarts, and offline license access on both Play installations. Publication to the internal track does not establish completion of Google review or production approval.
