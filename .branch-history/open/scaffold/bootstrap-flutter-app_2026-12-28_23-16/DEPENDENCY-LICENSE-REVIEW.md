# Bootstrap dependency and license review

**Decision — hold the IAS license gate.** This manual review covers the local Android debug APK for `io.github.manne65_hd.kanboardmodernui` version 0.0.1+1 on `scaffold/bootstrap-flutter-app`. It grants no policy exceptions. Recheck any different APK, bundle, or resolved graph before distribution.

- Artifact `build/app/outputs/flutter-apk/app-debug.apk`
- Current APK with license assets SHA-256 `ae9c6b5423c17ed8f2705164a13e3871383403141c27ee3fbd9eced8f072d45f`
- Previous notices-only APK SHA-256 `b6742880f3fd8b5c0cabec760789b802e21eab807273f500ff9a3b3752ea1e57`
- Font-free baseline SHA-256 `6f0e3e83d50e45d710b65c911f4af781d5e71e57f11589c93fd543c348845e12`
- Earlier device-tested APK SHA-256 `9ca6831140cf55f541cee09f8639453985f916d2f071d2e7f0b0cd3d35598ffe`
- Flutter 3.50.4, Dart 3.14.4, Gradle 9.5.0, Android Gradle Plugin 9.3.1, Kotlin Android plugin 2.4.20
- Policy references include Strategy 00 §§6.1–6.4 and Strategy 04 §3.1.

## Decisions and follow-up

1. **Material Icons font — resolved for this APK.** With maintainer approval, removed the unused uses-material-design flag from pubspec.yaml. The earlier device-tested APK bundled the SDK font whose accompanying license file contained CC BY 4.0. The rebuilt APK contains no font files and its FontManifest.json is an empty array. Reassess attribution if the font is reintroduced.
2. **Distribution credits packaged.** [Third-party notices](../../../../THIRD_PARTY_NOTICES.md) credits Kanboard and Frédéric Guillot first, then identifies Flutter, Dart, Material UI, FreeType, the Independent JPEG Group, Unicode/ICU, Android library families and ARM64 debug Vulkan validation layers. The document explicitly credits the FreeType Team and Independent JPEG Group and supplements Flutter’s generated notices.
3. **Native and engine review.** The document associates the Android dependencies with Apache 2.0. No separate NOTICE files surfaced in the previously inspected runtime archives or nested AAR classes.jar files. The generated archive retains Apache 2.0, Unicode v3, legacy ICU, FreeType and libjpeg-turbo texts, including Modified BSD notices. The supplementary files below preserve these terms for this build. Recheck them when the engine or distribution changes.
4. **Recipient access pending.** Packaging is verified. The bootstrap has no in-app notice viewer. Verify that recipients can access the documentation and full license texts before IAS handoff. The localized About and licenses screens remain scheduled for M0.

## Engine license assets verified for this debug APK

The maintainer approved including the following files with the product documentation. The source is Flutter 3.50.4, engine revision `9cd60c2018612c4602571f959abc20236181c996`, file `bin/cache/pkg/sky_engine/LICENSE`. To refresh, split the SDK file at lines of 80 hyphens, select records whose header lists the exact component name on its own line, then join them in source order using the original separator. Retain shared headers, whitespace and all third-party notices.

| Asset | Component | Records | SHA-256 |
| --- | --- | ---: | --- |
| [Unicode and ICU](../../../../licenses/unicode-icu.txt) | icu | 558 | `16603f5453717329ea8a0a08a6eb9bf7f9e90830c64a859e0177d09336c39ef6` |
| [libjpeg-turbo](../../../../licenses/libjpeg-turbo.txt) | libjpeg-turbo | 92 | `7a458d55b880be70ed684e4fefe2aa00e90598f6283ad6e713a8b5aff39f988d` |

- Unicode v3 allows the copyright and permission notice with the software or accompanying documentation. Legacy ICU terms call for both. Keep all notices in the APK and supply the linked files alongside the documentation. Six ICU records also credit other components.
- The installed engine's `third_party/libjpeg-turbo/BUILD.gn` lists the static libjpeg target without the TurboJPEG API implementation. The product documentation credits the Independent JPEG Group and includes the Modified BSD terms as a precaution. Avoid promotional use of contributor names.

## Build tool review

**Closed for this branch on 2026-12-29 (CET).** Manfred (Manne) Hoffmann approved decisions 1–4 below in the bootstrap branch conversation on that date. This is the decision record for Strategy 00 §§6.1 and 6.3. It covers the 143 build-only coordinates marked B in the inventory. The inventory preserves the original license declarations. The selections and limits below govern this use.

1. **JNA license selection.** Use Apache-2.0 for `net.java.dev.jna:jna:5.6.0` and `net.java.dev.jna:jna-platform:5.6.0`. Both JARs explicitly offer a choice in `META-INF/LICENSE`. The Apache option satisfies the project preference without invoking the LGPL option.
2. **Specific MPL 1.1 approval.** Approve `com.googlecode.juniversalchardet:juniversalchardet:1.0.3` solely as an unmodified build dependency of `androidx.databinding:databinding-compiler-common:9.3.1`. Its POM declares MPL 1.1. The compiler uses it for character detection. It is absent from the debug runtime graph, and the APK DEX scan found no references to `org/mozilla/universalchardet`. This approval excludes modification, incorporation in app output and redistribution of the toolchain.
3. **Component-specific terms.** Approve the exact build-only uses listed below. These transitive tools support compilation and packaging. The reviewed graph shows no runtime dependency on these coordinates. Keep upstream licenses and notices with the tools.
4. **Scope and recheck.** Reassess the affected entry on any change of version, license, integration, generated output or distribution. Review any copied code or resources separately. No license family, future version, toolchain redistribution or IAS upload is approved by this record.

| Build components covered by decision 3 | Terms and basis |
| --- | --- |
| istack-commons-runtime 3.0.8, jakarta.activation-api 1.2.1, jakarta.xml.bind-api 2.3.2, jaxb-runtime and txw2 2.3.2, stax-ex 1.8.1 | Eclipse Distribution License 1.0 (EDL). The archives carry license and notice files. |
| FastInfoset 1.2.16 | Apache-2.0 and EDL 1.0 declarations. Preserve the archive's license and notice files. |
| bcpkix-jdk18on, bcprov-jdk18on and bcutil-jdk18on 1.79 | Bouncy Castle Licence. Retain the copyright and permission notice. |
| jdom2 2.0.6 | JDOM terms in META-INF/LICENSE.txt. Retain notices and respect naming and endorsement restrictions. |
| kxml2 2.3.0 | The POM assigns BSD-style terms to org.kxml2 and public domain status to the XmlPull API in org.xmlpull.v1. These declarations apply to different code. |

### Plugin marker verification

Both marker POMs are metadata only. The Gradle Kotlin DSL marker 6.5.7 points to `org.gradle.kotlin:gradle-kotlin-dsl-plugins:6.5.7`. The Kotlin JVM marker 2.2.20 requests `org.jetbrains.kotlin:kotlin-gradle-plugin:2.2.20`. Both implementation POMs declare Apache-2.0. The inventory records the resolved Kotlin Gradle plugin versions 2.3.20 and 2.4.20 across build classpaths separately from the marker request. No marker JAR is shipped.

The runtime inventory and APK checks below remain separate. A classpath or DEX scan alone cannot rule out generated or repackaged content.

## Evidence and limits

- Current build passed offline dependency resolution, formatting, analysis, all three implementation tests and the Android debug build. The new test loads both linked files through Flutter and checks representative terms. All 650 records matched the SDK and the APK byte for byte. The packaged Markdown matched the repository copy. Compared with the notices-only APK, only the two new files, the updated Markdown and AssetManifest.bin differed. NOTICES.Z, native binaries and the dependency lockfile were unchanged. On 2026-12-29, the rebuilt APK and installed base.apk on the Redmi A5 both matched the current SHA-256 above. Startup, the visible portrait shell and resuming from Home passed.
- With the earlier notices-only asset, formatting and analysis passed, both implementation tests passed and the debug APK built successfully. The new test loads the asset via Flutter’s root bundle and checks the upstream and engine credits. The APK entry `assets/flutter_assets/THIRD_PARTY_NOTICES.md` matched the repository file byte for byte. Comparing uncompressed entries with the font-free baseline showed only this addition and a changed AssetManifest.bin. NOTICES.Z and native binaries were unchanged. The lockfile hash also matched.

- After removing the font, Flutter offline dependency resolution, analysis, the widget test (1 passed) and the debug APK build succeeded. The lockfile hash stayed unchanged. SHA-256 comparison of uncompressed ZIP entries against the previous APK showed only the removal of MaterialIcons-Regular.otf and the updated FontManifest.json. All 11 launcher resources, native binaries and NOTICES.Z were unchanged. The earlier inventory below therefore remains applicable.
- Earlier device checks used the build with the icon font. The maintainer confirmed repeated launches and landscape operation on the Redmi A5. The initial rotation issue was no longer present after a device restart. Its cause is unknown. The intermediate font-free baseline was inspected locally only.

- Read pubspec.lock and the matching package LICENSE files. All 27 hosted packages had a package label and matching license text in the decompressed APK asset `assets/flutter_assets/NOTICES.Z` after whitespace normalization. There were 24 BSD-3-Clause and three Apache-2.0 packages. The root MIT and Flutter SDK BSD texts also matched. SDK packages are flutter (direct), flutter_test (development), flutter_localizations and sky_engine (transitive). The maintainer approved material_ui for Material 3 in the generated shell. Strategy 00 specifies flutter_lints.
- Compared the SDK sky_engine/LICENSE records to the APK archive by component labels and whitespace-normalized text. All 1,661 source records were represented, including Vulkan validation notices. Records may share license text. This checks preservation of notices, not individual approval of every license. Retain the engine notices intact.
- Queried Gradle offline using :app:dependencies with debugRuntimeClasspath and Gradle resolutionResult.allComponents for debug compile/runtime and settings/project buildscript classpaths. Matched cached Maven POM licenses recursively through parents. Counts exclude project roots. Of 49 runtime coordinates, 45 declare Apache 2.0 and four are Flutter embedding or engine artifacts covered by the SDK notice set. The compile graph resolves core-ktx differently from runtime. The 143 build-only entries include plugin metadata. POM declarations are evidence, not a byte-level inventory of shaded code or a review of every host SDK executable.
- Verified libflutter.so for armeabi-v7a, arm64-v8a and x86_64 plus libVkLayer_khronos_validation.so for arm64-v8a. Each matched its Flutter artifact at the merged stage, and each APK entry matched the corresponding stripped Gradle output. The SDK's LICENSE.flutter_jar_zip.md points to sky_engine/LICENSE. The supplied launcher SVG and derived resources are project artwork. No third-party launcher artwork was introduced.
- Before handoff, record decisions above, repeat the archive checks and capture the final candidate hash. No release artifact, Play upload, automated license gate or independent specification test was part of this review.

## Hosted Dart packages

| Package | Version | Scope | License | Text found in APK |
| --- | --- | --- | --- | --- |
| async | 2.13.1 | transitive | BSD-3-Clause | True |
| boolean_selector | 2.1.2 | transitive | BSD-3-Clause | True |
| characters | 1.4.1 | transitive | BSD-3-Clause | True |
| clock | 1.1.3 | transitive | Apache-2.0 | True |
| collection | 1.19.1 | transitive | BSD-3-Clause | True |
| cupertino_ui | 1.1.8 | transitive | BSD-3-Clause | True |
| fake_async | 1.3.3 | transitive | Apache-2.0 | True |
| flutter_lints | 6.0.0 | direct dev | BSD-3-Clause | True |
| intl | 0.20.3 | transitive | BSD-3-Clause | True |
| leak_tracker | 11.0.2 | transitive | BSD-3-Clause | True |
| leak_tracker_flutter_testing | 3.0.10 | transitive | BSD-3-Clause | True |
| leak_tracker_testing | 3.0.2 | transitive | BSD-3-Clause | True |
| lints | 6.1.0 | transitive | BSD-3-Clause | True |
| listen | 1.0.1 | transitive | BSD-3-Clause | True |
| matcher | 0.12.20 | transitive | BSD-3-Clause | True |
| material_color_utilities | 0.13.0 | transitive | Apache-2.0 | True |
| material_ui | 1.14.0 | direct main | BSD-3-Clause | True |
| meta | 1.19.0 | transitive | BSD-3-Clause | True |
| path | 1.9.1 | transitive | BSD-3-Clause | True |
| source_span | 1.10.2 | transitive | BSD-3-Clause | True |
| stack_trace | 1.12.2 | transitive | BSD-3-Clause | True |
| stream_channel | 2.1.4 | transitive | BSD-3-Clause | True |
| string_scanner | 1.4.1 | transitive | BSD-3-Clause | True |
| term_glyph | 1.2.2 | transitive | BSD-3-Clause | True |
| test_api | 0.7.14 | transitive | BSD-3-Clause | True |
| vector_math | 2.4.3 | transitive | BSD-3-Clause | True |
| vm_service | 15.4.0 | transitive | BSD-3-Clause | True |

## Android and build inventory

R = debug runtime graph, C = debug compile graph, B = build classpaths only. These are resolved components, including metadata and constraints, not a count of binaries shipped. Declarations include inherited POM licenses.

| Scope | Resolved coordinate | Declaration or evidence |
| --- | --- | --- |
| CR | androidx.activity:activity:1.8.1 | Apache-2.0 |
| CR | androidx.annotation:annotation-experimental:1.4.0 | Apache-2.0 |
| CR | androidx.annotation:annotation-jvm:1.8.1 | Apache-2.0 |
| CR | androidx.annotation:annotation:1.8.1 | Apache-2.0 |
| CR | androidx.arch.core:core-common:2.2.0 | Apache-2.0 |
| CR | androidx.arch.core:core-runtime:2.2.0 | Apache-2.0 |
| CR | androidx.collection:collection:1.1.0 | Apache-2.0 |
| R | androidx.concurrent:concurrent-futures:1.1.0 | Apache-2.0 |
| R | androidx.core:core-ktx:1.13.1 | Apache-2.0 |
| CR | androidx.core:core:1.13.1 | Apache-2.0 |
| CR | androidx.customview:customview:1.0.0 | Apache-2.0 |
| CR | androidx.exifinterface:exifinterface:1.4.1 | Apache-2.0 |
| CR | androidx.fragment:fragment:1.7.1 | Apache-2.0 |
| R | androidx.interpolator:interpolator:1.0.0 | Apache-2.0 |
| CR | androidx.lifecycle:lifecycle-common-java8:2.7.0 | Apache-2.0 |
| CR | androidx.lifecycle:lifecycle-common:2.7.0 | Apache-2.0 |
| CR | androidx.lifecycle:lifecycle-livedata-core-ktx:2.7.0 | Apache-2.0 |
| CR | androidx.lifecycle:lifecycle-livedata-core:2.7.0 | Apache-2.0 |
| CR | androidx.lifecycle:lifecycle-livedata:2.7.0 | Apache-2.0 |
| CR | androidx.lifecycle:lifecycle-process:2.7.0 | Apache-2.0 |
| CR | androidx.lifecycle:lifecycle-runtime:2.7.0 | Apache-2.0 |
| CR | androidx.lifecycle:lifecycle-viewmodel-savedstate:2.7.0 | Apache-2.0 |
| CR | androidx.lifecycle:lifecycle-viewmodel:2.7.0 | Apache-2.0 |
| CR | androidx.loader:loader:1.0.0 | Apache-2.0 |
| R | androidx.profileinstaller:profileinstaller:1.3.1 | Apache-2.0 |
| CR | androidx.savedstate:savedstate:1.2.1 | Apache-2.0 |
| CR | androidx.startup:startup-runtime:1.1.1 | Apache-2.0 |
| CR | androidx.tracing:tracing:1.2.0 | Apache-2.0 |
| CR | androidx.versionedparcelable:versionedparcelable:1.1.1 | Apache-2.0 |
| CR | androidx.viewpager:viewpager:1.0.0 | Apache-2.0 |
| R | androidx.window.extensions.core:core:1.0.0 | Apache-2.0 |
| CR | androidx.window:window-java:1.2.0 | Apache-2.0 |
| CR | androidx.window:window:1.2.0 | Apache-2.0 |
| CR | com.getkeepsafe.relinker:relinker:1.4.5 | Apache-2.0 |
| R | com.google.guava:listenablefuture:1.0 | Apache-2.0 |
| CR | io.flutter:arm64_v8a_debug:1.0.0-9cd60c2018612c4602571f959abc20236181c996 | Flutter SDK and engine notices |
| CR | io.flutter:armeabi_v7a_debug:1.0.0-9cd60c2018612c4602571f959abc20236181c996 | Flutter SDK and engine notices |
| CR | io.flutter:flutter_embedding_debug:1.0.0-9cd60c2018612c4602571f959abc20236181c996 | Flutter SDK and engine notices |
| CR | io.flutter:x86_64_debug:1.0.0-9cd60c2018612c4602571f959abc20236181c996 | Flutter SDK and engine notices |
| CR | org.jetbrains.kotlin:kotlin-stdlib-common:2.4.20 | Apache-2.0 |
| CR | org.jetbrains.kotlin:kotlin-stdlib-jdk7:1.8.20 | Apache-2.0 |
| CR | org.jetbrains.kotlin:kotlin-stdlib-jdk8:1.8.20 | Apache-2.0 |
| CR | org.jetbrains.kotlin:kotlin-stdlib:2.4.20 | Apache-2.0 |
| CR | org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.1 | Apache-2.0 |
| CR | org.jetbrains.kotlinx:kotlinx-coroutines-bom:1.7.1 | Apache-2.0 |
| CR | org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm:1.7.1 | Apache-2.0 |
| CR | org.jetbrains.kotlinx:kotlinx-coroutines-core:1.7.1 | Apache-2.0 |
| CR | org.jetbrains:annotations:23.0.0 | Apache-2.0 |
| CR | org.jspecify:jspecify:1.0.0 | Apache-2.0 |
| C | androidx.core:core-ktx:1.2.0 | Apache-2.0 |
| B | androidx.databinding:databinding-common:9.3.1 | Apache-2.0 |
| B | androidx.databinding:databinding-compiler-common:9.3.1 | Apache-2.0 |
| B | com.android.application:com.android.application.gradle.plugin:9.3.1 | Apache-2.0 |
| B | com.android.databinding:baseLibrary:9.3.1 | Apache-2.0 |
| B | com.android.tools.analytics-library:crash:32.3.1 | Apache-2.0 |
| B | com.android.tools.analytics-library:protos:32.3.1 | Apache-2.0 |
| B | com.android.tools.analytics-library:shared:32.3.1 | Apache-2.0 |
| B | com.android.tools.analytics-library:tracker:32.3.1 | Apache-2.0 |
| B | com.android.tools.build.jetifier:jetifier-core:1.0.0-beta10 | Apache-2.0 |
| B | com.android.tools.build.jetifier:jetifier-processor:1.0.0-beta10 | Apache-2.0 |
| B | com.android.tools.build:aapt2-proto:9.3.1-15703166 | Apache-2.0 |
| B | com.android.tools.build:aaptcompiler:9.3.1 | Apache-2.0 |
| B | com.android.tools.build:apksig:9.3.1 | Apache-2.0 |
| B | com.android.tools.build:apkzlib:9.3.1 | Apache-2.0 |
| B | com.android.tools.build:builder-model:9.3.1 | Apache-2.0 |
| B | com.android.tools.build:builder-test-api:9.3.1 | Apache-2.0 |
| B | com.android.tools.build:builder:9.3.1 | Apache-2.0 |
| B | com.android.tools.build:bundletool:1.18.3 | Apache-2.0 |
| B | com.android.tools.build:gradle-api:9.3.1 | Apache-2.0 |
| B | com.android.tools.build:gradle-common-api:9.3.1 | Apache-2.0 |
| B | com.android.tools.build:gradle-settings-api:9.3.1 | Apache-2.0 |
| B | com.android.tools.build:gradle:9.3.1 | Apache-2.0 |
| B | com.android.tools.build:manifest-merger:32.3.1 | Apache-2.0 |
| B | com.android.tools.ddms:ddmlib:32.3.1 | Apache-2.0 |
| B | com.android.tools.layoutlib:layoutlib-api:32.3.1 | Apache-2.0 |
| B | com.android.tools.lint:lint-model:32.3.1 | Apache-2.0 |
| B | com.android.tools.lint:lint-typedef-remover:32.3.1 | Apache-2.0 |
| B | com.android.tools.utp:gradle-work-action-api:32.3.1 | Apache-2.0 |
| B | com.android.tools:annotations:32.3.1 | Apache-2.0 |
| B | com.android.tools:common:32.3.1 | Apache-2.0 |
| B | com.android.tools:dvlib:32.3.1 | Apache-2.0 |
| B | com.android.tools:repository:32.3.1 | Apache-2.0 |
| B | com.android.tools:sdk-common:32.3.1 | Apache-2.0 |
| B | com.android.tools:sdklib:32.3.1 | Apache-2.0 |
| B | com.android:signflinger:9.3.1 | Apache-2.0 |
| B | com.android:zipflinger:9.3.1 | Apache-2.0 |
| B | com.google.auto.value:auto-value-annotations:1.6.2 | Apache-2.0 |
| B | com.google.code.findbugs:jsr305:3.0.2 | Apache-2.0 |
| B | com.google.code.gson:gson:2.11.0 | Apache-2.0 |
| B | com.google.crypto.tink:tink:1.7.0 | Apache-2.0 |
| B | com.google.dagger:dagger:2.28.3 | Apache-2.0 |
| B | com.google.errorprone:error_prone_annotations:2.27.0 | Apache-2.0 |
| B | com.google.errorprone:error_prone_annotations:2.36.0 | Apache-2.0 |
| B | com.google.flatbuffers:flatbuffers-java:1.12.0 | Apache-2.0 |
| B | com.google.guava:failureaccess:1.0.2 | Apache-2.0 |
| B | com.google.guava:guava:33.4.0-jre | Apache-2.0 |
| B | com.google.guava:listenablefuture:9999.0-empty-to-avoid-conflict-with-guava | Apache-2.0 |
| B | com.google.j2objc:j2objc-annotations:3.0.0 | Apache-2.0 |
| B | com.google.jimfs:jimfs:1.1 | Apache-2.0 |
| B | com.google.protobuf:protobuf-java-util:3.25.5 | BSD-3-Clause |
| B | com.google.protobuf:protobuf-java:3.25.5 | BSD-3-Clause |
| B | com.googlecode.juniversalchardet:juniversalchardet:1.0.3 | Mozilla Public License 1.1 (MPL 1.1) |
| B | com.squareup:javapoet:1.13.0 | Apache-2.0 |
| B | com.squareup:javawriter:2.5.0 | Apache-2.0 |
| B | com.sun.istack:istack-commons-runtime:3.0.8 | Eclipse Distribution License - v 1.0 |
| B | com.sun.xml.fastinfoset:FastInfoset:1.2.16 | Apache License, Version 2.0, Eclipse Distribution License - v 1.0 |
| B | commons-codec:commons-codec:1.17.1 | Apache-2.0 |
| B | commons-io:commons-io:2.16.1 | Apache-2.0 |
| B | commons-logging:commons-logging:1.2 | Apache-2.0 |
| B | dev.flutter.plugin:gradle:1.0.0 | Flutter SDK (BSD-3-Clause) |
| B | jakarta.activation:jakarta.activation-api:1.2.1 | EDL 1.0 |
| B | jakarta.xml.bind:jakarta.xml.bind-api:2.3.2 | Eclipse Distribution License - v 1.0 |
| B | javax.inject:javax.inject:1 | Apache-2.0 |
| B | net.java.dev.jna:jna-platform:5.6.0 | LGPL, version 2.1, Apache License v2.0 |
| B | net.java.dev.jna:jna:5.6.0 | LGPL, version 2.1, Apache License v2.0 |
| B | net.sf.jopt-simple:jopt-simple:4.9 | The MIT License |
| B | net.sf.kxml:kxml2:2.3.0 | BSD style, Public Domain |
| B | org.apache.commons:commons-compress:1.27.1 | Apache-2.0 |
| B | org.apache.commons:commons-lang3:3.16.0 | Apache-2.0 |
| B | org.apache.httpcomponents:httpclient:4.5.14 | Apache-2.0 |
| B | org.apache.httpcomponents:httpcore:4.4.16 | Apache-2.0 |
| B | org.apache.httpcomponents:httpmime:4.5.6 | Apache-2.0 |
| B | org.bitbucket.b_c:jose4j:0.9.5 | Apache-2.0 |
| B | org.bouncycastle:bcpkix-jdk18on:1.79 | Bouncy Castle Licence |
| B | org.bouncycastle:bcprov-jdk18on:1.79 | Bouncy Castle Licence |
| B | org.bouncycastle:bcutil-jdk18on:1.79 | Bouncy Castle Licence |
| B | org.checkerframework:checker-qual:3.43.0 | The MIT License |
| B | org.glassfish.jaxb:jaxb-runtime:2.3.2 | Eclipse Distribution License - v 1.0 |
| B | org.glassfish.jaxb:txw2:2.3.2 | Eclipse Distribution License - v 1.0 |
| B | org.gradle.kotlin.kotlin-dsl:org.gradle.kotlin.kotlin-dsl.gradle.plugin:6.5.7 | Metadata only. See plugin marker verification above. |
| B | org.gradle.kotlin:gradle-kotlin-dsl-plugins:6.5.7 | Apache-2.0 |
| B | org.jdom:jdom2:2.0.6 | Similar to Apache License but with the acknowledgment clause removed |
| B | org.jetbrains.kotlin.android:org.jetbrains.kotlin.android.gradle.plugin:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin.jvm:org.jetbrains.kotlin.jvm.gradle.plugin:2.2.20 | Metadata only. See plugin marker verification above. |
| B | org.jetbrains.kotlin:abi-tools-api:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:fus-statistics-gradle-plugin:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:fus-statistics-gradle-plugin:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-assignment:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-build-statistics:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-build-statistics:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-build-tools-api:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-build-tools-api:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-compiler-runner:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-compiler-runner:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-daemon-client:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-daemon-client:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugin-annotations:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugin-annotations:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugin-api:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugin-api:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugin-idea-proto:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugin-idea-proto:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugin-idea:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugin-idea:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugin:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugin:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugins-bom:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-gradle-plugins-bom:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-klib-commonizer-api:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-klib-commonizer-api:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-native-utils:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-native-utils:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-reflect:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-sam-with-receiver:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-stdlib-jdk7:2.2.10 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-stdlib-jdk8:2.2.10 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-stdlib:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-tooling-core:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-tooling-core:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-util-io:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-util-io:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-util-klib-metadata:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-util-klib-metadata:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-util-klib:2.3.20 | Apache-2.0 |
| B | org.jetbrains.kotlin:kotlin-util-klib:2.4.20 | Apache-2.0 |
| B | org.jetbrains.kotlinx:kotlinx-coroutines-bom:1.9.0 | Apache-2.0 |
| B | org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm:1.8.0 | Apache-2.0 |
| B | org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm:1.9.0 | Apache-2.0 |
| B | org.jetbrains.kotlinx:kotlinx-coroutines-core:1.9.0 | Apache-2.0 |
| B | org.jetbrains.kotlinx:kotlinx-serialization-bom:1.11.0 | Apache-2.0 |
| B | org.jetbrains.kotlinx:kotlinx-serialization-core-jvm:1.11.0 | Apache-2.0 |
| B | org.jetbrains.kotlinx:kotlinx-serialization-core:1.11.0 | Apache-2.0 |
| B | org.jetbrains.kotlinx:kotlinx-serialization-json-jvm:1.11.0 | Apache-2.0 |
| B | org.jetbrains.kotlinx:kotlinx-serialization-json:1.11.0 | Apache-2.0 |
| B | org.jetbrains:annotations:13.0 | Apache-2.0 |
| B | org.jvnet.staxex:stax-ex:1.8.1 | Eclipse Distribution License - v 1.0 |
| B | org.ow2.asm:asm-analysis:9.9 | BSD-3-Clause |
| B | org.ow2.asm:asm-commons:9.9 | BSD-3-Clause |
| B | org.ow2.asm:asm-tree:9.9 | BSD-3-Clause |
| B | org.ow2.asm:asm-util:9.9 | BSD-3-Clause |
| B | org.ow2.asm:asm:9.9 | BSD-3-Clause |
| B | org.slf4j:slf4j-api:1.7.30 | MIT License |
| B | org.tensorflow:tensorflow-lite-metadata:0.2.0 | Apache-2.0 |
