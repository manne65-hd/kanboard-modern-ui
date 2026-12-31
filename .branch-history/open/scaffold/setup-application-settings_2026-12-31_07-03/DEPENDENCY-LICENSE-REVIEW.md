# Application settings dependency review

## Scope and decision

The maintainer approved shared_preferences ^2.5.6 to persist non-secret choices across restarts without a second Dart cache. The existing storage interface isolates the dependency. The Android implementation defaults to DataStore. Do not store credentials or business data here. This review covers the local Android debug build and the three Linux-built JNI libraries extracted from the debug APK. Repeat for distribution variants and changes to resolved components.

## Dart and Flutter

The locked app adds 29 hosted packages and flutter_web_plugins from the pinned Flutter SDK. The license checker verified 56 hosted app packages and 79 hosted audit packages. New hosted packages use BSD-3-Clause except yaml (MIT). Flutter SDK notices remain bundled. The root lockfile pins the source hashes.

| Added package | Version |
|---|---|
| args | 2.7.0 |
| cli_util | 0.6.2 |
| code_assets | 2.2.0 |
| crypto | 3.0.8 |
| ffi | 2.2.0 |
| file | 7.0.1 |
| flutter_web_plugins | 0.0.0 |
| hooks | 2.2.0 |
| jni | 1.3.0 |
| jni_util | 1.0.1 |
| logging | 1.3.0 |
| objective_c | 9.6.4 |
| package_config | 3.0.0 |
| path_provider_linux | 2.2.3 |
| path_provider_platform_interface | 2.1.3 |
| path_provider_windows | 2.3.1 |
| platform | 3.2.0 |
| plugin_platform_interface | 2.1.8 |
| pub_semver | 2.2.1 |
| record_use | 1.1.1 |
| shared_preferences | 2.5.6 |
| shared_preferences_android | 2.5.5 |
| shared_preferences_foundation | 2.6.2 |
| shared_preferences_linux | 2.4.1 |
| shared_preferences_platform_interface | 2.4.2 |
| shared_preferences_web | 2.4.3 |
| shared_preferences_windows | 2.4.1 |
| web | 1.1.2 |
| xdg_directories | 1.1.0 |
| yaml | 3.1.4 |

## Android debug graph

The inventory grew from 193 to 340 coordinates. Of 147 additions, 98 are build-only, 47 runtime-only and two compile/runtime plugin projects. Thirteen existing coordinates changed scope. The inventory below uses B for build, C for compile and R for runtime. Evidence includes resolved Gradle scopes, Maven POMs and parent POMs, JAR licenses and plugin source licenses. The local project coordinates map to jni 1.3.0 and shared_preferences_android 2.5.5 in pubspec.lock. Their Gradle project versions alone do not identify their Pub releases.

## Build-tool review

On 2026-12-31, Manfred (Manne) Hoffmann approved only the two exact versions below as unmodified build tools (scope B). The approval excludes compile and runtime use, bundling and redistribution. Version or scope changes require a fresh decision.

- com.sun.activation:javax.activation:1.2.0 is a build dependency of the Android SDK repository tooling. Its JAR contains CDDL 1.1 and GPLv2 with the Classpath Exception.
- javax.annotation:javax.annotation-api:1.3.2 supplies Java annotations on the build classpath. Its JAR contains CDDL 1.0 and GPLv2 with the Classpath Exception.

Both appear under Android Gradle Plugin 8.13.1 in the shared_preferences_android buildEnvironment report. Neither appears on the app debug compile or runtime classpath. None of the 42 activation or 15 annotation class descriptors from the original JARs were found in the eight debug DEX files. This is supplementary evidence, not proof for other variants. Use only as unmodified build tools, retain their original terms and do not redistribute their JARs. Reassess on changes to version, scope or distribution.

The post-approval quality run verified 340 Gradle coordinates and scopes. The existing license allowlist is unchanged.

## Packaged components

The local APK inventory covers 315 entries. It adds 229 AppCompat images matched by name to AndroidX AppCompat 1.1.0 resources and six native libraries across arm64-v8a, armeabi-v7a and x86_64. Merged library bytes matched the jni build output and DataStore Core Android 1.2.1 AAR respectively. Packaged bytes matched the stripped build outputs. libdartjni.so includes Dart BSD code and Apache-2.0 Android JNI code. libdatastore_shared_counter.so comes from AndroidX DataStore. The compiled launcher XML still references launcher_background and ic_launcher_foreground after resource renumbering.

The generated license archive includes jni and the shared_preferences family. THIRD_PARTY_NOTICES.md supplements the archive with AndroidX, Kotlin serialization, Okio, JNI and Protocol Buffers terms. The BSD-3-Clause text comes from the resolved datastore-preferences-external-protobuf 1.2.1 JAR, supplemented by the [upstream copyright](https://github.com/protocolbuffers/protobuf/blob/main/LICENSE). All three notice assets were checked against the APK.

## JNI reproducibility review

The first Linux pull request check for d0a355a verified the Gradle graph but reported different SHA-256 values for libdartjni.so on arm64-v8a, armeabi-v7a and x86_64. The original Linux binaries were unavailable for byte comparison. Local rebuilds reproduced the original app and probe hashes by varying the debug compilation directory. Changing the JNI source root also affected the build ID.

Two isolated macOS debug builds with separate project directories and Pub caches used stable Clang debug paths. The subsequent repository build matched both reference builds for all three ABIs. The repository obtains the SDK directory from the Android Gradle Plugin. The JNI sources, compiler debug information, linker build ID generation and audit logic remain intact.

Before updating the baseline, the previous APK was checked against its recorded hashes. For each replacement, all bytes outside the 20-byte GNU build ID value matched the previous file. No other monitored APK entry changed. The three full-file hashes in `config/licenses/apk-baseline.json` were updated and the standalone 315-entry check passed.

### Linux artifact verification

Two Linux runs of 17ecd96 reported identical full-file hashes per ABI. The temporary diagnostic in c72a111 extracted the three packaged libraries from the runner APK. Artifact `kb-mui-linux-jni-53003471633-1.zip` matched all three reported digests. The local APK matched all three existing macOS digests.

| Android ABI | macOS bytes | Linux bytes |
|---|---:|---:|
| arm64-v8a | 98,112 | 97,928 |
| armeabi-v7a | 57,664 | 57,480 |
| x86_64 | 100,368 | 100,184 |

For each pair the executable sections, data and program headers matched byte for byte. The macOS `.comment` section included one extra 184-byte Clang 19.0.1 identification string. The GNU build IDs, section size and affected file offsets also differed. These differences accounted for every byte. The comparison used in-memory copies only.

The APK baseline retains separate complete SHA-256 digests for each ABI and build host. The audit selects only the current host's digest, including all ELF metadata. The temporary upload was removed. The Linux artifact was checked locally against the new selection logic. A fresh Linux CI run is still required to verify the complete workflow.

## Coordinate changes

| Component | Previous scope | Current scope | License |
|---|---|---|---|
| androidx.activity:activity-ktx:1.8.1 | – | R | Apache-2.0 |
| androidx.annotation:annotation-jvm:1.8.1 | CR | C | Apache-2.0 |
| androidx.annotation:annotation-jvm:1.9.1 | – | R | Apache-2.0 |
| androidx.annotation:annotation:1.8.1 | CR | C | Apache-2.0 |
| androidx.annotation:annotation:1.9.1 | – | R | Apache-2.0 |
| androidx.appcompat:appcompat-resources:1.1.0 | – | R | Apache-2.0 |
| androidx.appcompat:appcompat:1.1.0 | – | R | Apache-2.0 |
| androidx.asynclayoutinflater:asynclayoutinflater:1.0.0 | – | R | Apache-2.0 |
| androidx.collection:collection-ktx:1.1.0 | – | R | Apache-2.0 |
| androidx.coordinatorlayout:coordinatorlayout:1.0.0 | – | R | Apache-2.0 |
| androidx.cursoradapter:cursoradapter:1.0.0 | – | R | Apache-2.0 |
| androidx.customview:customview:1.0.0 | CR | C | Apache-2.0 |
| androidx.customview:customview:1.1.0 | – | R | Apache-2.0 |
| androidx.databinding:databinding-common:8.13.1 | – | B | Apache-2.0 |
| androidx.databinding:databinding-compiler-common:8.13.1 | – | B | Apache-2.0 |
| androidx.datastore:datastore-android:1.2.1 | – | R | Apache-2.0 |
| androidx.datastore:datastore-core-android:1.2.1 | – | R | Apache-2.0 |
| androidx.datastore:datastore-core-okio-jvm:1.2.1 | – | R | Apache-2.0 |
| androidx.datastore:datastore-core-okio:1.2.1 | – | R | Apache-2.0 |
| androidx.datastore:datastore-core:1.2.1 | – | R | Apache-2.0 |
| androidx.datastore:datastore-preferences-android:1.2.1 | – | R | Apache-2.0 |
| androidx.datastore:datastore-preferences-core-android:1.2.1 | – | R | Apache-2.0 |
| androidx.datastore:datastore-preferences-core:1.2.1 | – | R | Apache-2.0 |
| androidx.datastore:datastore-preferences-external-protobuf:1.2.1 | – | R | BSD-3-Clause |
| androidx.datastore:datastore-preferences-proto:1.2.1 | – | R | Apache-2.0 |
| androidx.datastore:datastore-preferences:1.2.1 | – | R | Apache-2.0 |
| androidx.datastore:datastore:1.2.1 | – | R | Apache-2.0 |
| androidx.documentfile:documentfile:1.0.0 | – | R | Apache-2.0 |
| androidx.drawerlayout:drawerlayout:1.0.0 | – | R | Apache-2.0 |
| androidx.fragment:fragment-ktx:1.7.1 | – | R | Apache-2.0 |
| androidx.legacy:legacy-support-core-ui:1.0.0 | – | R | Apache-2.0 |
| androidx.legacy:legacy-support-core-utils:1.0.0 | – | R | Apache-2.0 |
| androidx.lifecycle:lifecycle-runtime-ktx:2.7.0 | – | R | Apache-2.0 |
| androidx.lifecycle:lifecycle-viewmodel-ktx:2.7.0 | – | R | Apache-2.0 |
| androidx.localbroadcastmanager:localbroadcastmanager:1.0.0 | – | R | Apache-2.0 |
| androidx.preference:preference:1.2.1 | – | R | Apache-2.0 |
| androidx.print:print:1.0.0 | – | R | Apache-2.0 |
| androidx.recyclerview:recyclerview:1.0.0 | – | R | Apache-2.0 |
| androidx.savedstate:savedstate-ktx:1.2.1 | – | R | Apache-2.0 |
| androidx.slidingpanelayout:slidingpanelayout:1.2.0 | – | R | Apache-2.0 |
| androidx.swiperefreshlayout:swiperefreshlayout:1.0.0 | – | R | Apache-2.0 |
| androidx.transition:transition:1.4.1 | – | R | Apache-2.0 |
| androidx.vectordrawable:vectordrawable-animated:1.1.0 | – | R | Apache-2.0 |
| androidx.vectordrawable:vectordrawable:1.1.0 | – | R | Apache-2.0 |
| com.android.databinding:baseLibrary:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.analytics-library:crash:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.analytics-library:protos:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.analytics-library:shared:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.analytics-library:tracker:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:aapt2-proto:8.13.1-13719691 | – | B | Apache-2.0 |
| com.android.tools.build:aaptcompiler:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:apksig:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:apkzlib:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:builder-model:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:builder-test-api:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:builder:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:bundletool:1.18.1 | – | B | Apache-2.0 |
| com.android.tools.build:gradle-api:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:gradle-common-api:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:gradle-settings-api:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:gradle:8.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:manifest-merger:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.build:transform-api:2.0.0-deprecated-use-gradle-api | – | B | Apache-2.0 |
| com.android.tools.ddms:ddmlib:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.layoutlib:layoutlib-api:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.lint:lint-model:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.lint:lint-typedef-remover:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.utp:android-device-provider-ddmlib-proto:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.utp:android-device-provider-profile-proto:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.utp:android-test-plugin-host-additional-test-output-proto:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.utp:android-test-plugin-host-apk-installer-proto:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.utp:android-test-plugin-host-coverage-proto:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.utp:android-test-plugin-host-emulator-control-proto:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.utp:android-test-plugin-host-logcat-proto:31.13.1 | – | B | Apache-2.0 |
| com.android.tools.utp:android-test-plugin-result-listener-gradle-proto:31.13.1 | – | B | Apache-2.0 |
| com.android.tools:annotations:31.13.1 | – | B | Apache-2.0 |
| com.android.tools:common:31.13.1 | – | B | Apache-2.0 |
| com.android.tools:dvlib:31.13.1 | – | B | Apache-2.0 |
| com.android.tools:repository:31.13.1 | – | B | Apache-2.0 |
| com.android.tools:sdk-common:31.13.1 | – | B | Apache-2.0 |
| com.android.tools:sdklib:31.13.1 | – | B | Apache-2.0 |
| com.android:signflinger:8.13.1 | – | B | Apache-2.0 |
| com.android:zipflinger:8.13.1 | – | B | Apache-2.0 |
| com.github.dart_lang.jni:jni:1.0 | – | CR | BSD-3-Clause |
| com.google.android:annotations:4.1.1.4 | – | B | Apache-2.0 |
| com.google.api.grpc:proto-google-common-protos:2.48.0 | – | B | Apache-2.0 |
| com.google.errorprone:error_prone_annotations:2.30.0 | – | B | Apache-2.0 |
| com.google.guava:guava:33.3.1-jre | – | B | Apache-2.0 |
| com.google.testing.platform:core-proto:0.0.9-alpha03 | – | B | Apache-2.0 |
| com.squareup.okio:okio-jvm:3.9.1 | – | R | Apache-2.0 |
| com.squareup.okio:okio:3.9.1 | – | R | Apache-2.0 |
| com.squareup:javapoet:1.10.0 | – | B | Apache-2.0 |
| com.sun.activation:javax.activation:1.2.0 | – | B | CDDL-1.1 / GPL-2.0 with Classpath Exception |
| commons-codec:commons-codec:1.11 | – | B | Apache-2.0 |
| io.flutter.plugins.sharedpreferences:shared_preferences_android:1.0-SNAPSHOT | – | CR | BSD-3-Clause |
| io.grpc:grpc-api:1.69.1 | – | B | Apache-2.0 |
| io.grpc:grpc-context:1.69.1 | – | B | Apache-2.0 |
| io.grpc:grpc-core:1.69.1 | – | B | Apache-2.0 |
| io.grpc:grpc-inprocess:1.69.1 | – | B | Apache-2.0 |
| io.grpc:grpc-netty:1.69.1 | – | B | Apache-2.0 |
| io.grpc:grpc-protobuf-lite:1.69.1 | – | B | Apache-2.0 |
| io.grpc:grpc-protobuf:1.69.1 | – | B | Apache-2.0 |
| io.grpc:grpc-stub:1.69.1 | – | B | Apache-2.0 |
| io.grpc:grpc-util:1.69.1 | – | B | Apache-2.0 |
| io.netty:netty-buffer:4.1.110.Final | – | B | Apache-2.0 |
| io.netty:netty-codec-http2:4.1.110.Final | – | B | Apache-2.0 |
| io.netty:netty-codec-http:4.1.110.Final | – | B | Apache-2.0 |
| io.netty:netty-codec-socks:4.1.110.Final | – | B | Apache-2.0 |
| io.netty:netty-codec:4.1.110.Final | – | B | Apache-2.0 |
| io.netty:netty-common:4.1.110.Final | – | B | Apache-2.0 |
| io.netty:netty-handler-proxy:4.1.110.Final | – | B | Apache-2.0 |
| io.netty:netty-handler:4.1.110.Final | – | B | Apache-2.0 |
| io.netty:netty-resolver:4.1.110.Final | – | B | Apache-2.0 |
| io.netty:netty-transport-native-unix-common:4.1.110.Final | – | B | Apache-2.0 |
| io.netty:netty-transport:4.1.110.Final | – | B | Apache-2.0 |
| io.perfmark:perfmark-api:0.27.0 | – | B | Apache-2.0 |
| javax.annotation:javax.annotation-api:1.3.2 | – | B | CDDL-1.0 / GPL-2.0 with Classpath Exception |
| org.apache.commons:commons-compress:1.21 | – | B | Apache-2.0 |
| org.codehaus.mojo:animal-sniffer-annotations:1.24 | – | B | MIT |
| org.jetbrains.kotlin:abi-tools-api:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:fus-statistics-gradle-plugin:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-build-statistics:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-build-tools-api:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-compiler-runner:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-daemon-client:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-gradle-plugin-annotations:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-gradle-plugin-api:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-gradle-plugin-idea-proto:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-gradle-plugin-idea:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-gradle-plugin:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-gradle-plugins-bom:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-klib-commonizer-api:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-native-utils:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-stdlib-common:2.4.20 | CR | C | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-stdlib-jdk7:1.8.20 | CR | C | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-stdlib-jdk7:2.2.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-stdlib-jdk8:1.8.20 | CR | C | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-stdlib-jdk8:2.2.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-tooling-core:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-util-io:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-util-klib-metadata:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlin:kotlin-util-klib:2.3.0 | – | B | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.1 | CR | C | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-coroutines-android:1.9.0 | – | R | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-coroutines-bom:1.7.1 | CR | C | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-coroutines-bom:1.9.0 | B | BR | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm:1.7.1 | CR | C | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm:1.9.0 | B | BR | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-coroutines-core:1.7.1 | CR | C | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-coroutines-core:1.9.0 | B | BR | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-serialization-bom:1.7.3 | – | R | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-serialization-core-jvm:1.7.3 | – | R | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-serialization-core:1.7.3 | – | R | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-serialization-json-jvm:1.7.3 | – | R | Apache-2.0 |
| org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3 | – | R | Apache-2.0 |
| org.ow2.asm:asm-analysis:9.8 | – | B | BSD-3-Clause |
| org.ow2.asm:asm-commons:9.8 | – | B | BSD-3-Clause |
| org.ow2.asm:asm-tree:9.8 | – | B | BSD-3-Clause |
| org.ow2.asm:asm-util:9.8 | – | B | BSD-3-Clause |
| org.ow2.asm:asm:9.8 | – | B | BSD-3-Clause |
