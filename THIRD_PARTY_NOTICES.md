# Kanboard Modern-UI — Third-party notices

## Kanboard

[Kanboard](https://kanboard.org/) was created by **Frédéric Guillot** and is maintained with its [contributors](https://github.com/kanboard/kanboard). Kanboard Modern-UI is an independent client inspired by their work. It is not an official Kanboard product, fork or replacement.

## Flutter and Dart

Kanboard Modern-UI uses Flutter, the Dart runtime and the Material UI library. The Android package includes Flutter’s generated license archive at `assets/flutter_assets/NOTICES.Z`. It contains copyright notices and license texts for Flutter, Dart, Dart packages and components of the Flutter engine. These acknowledgements supplement that archive.

### Text rendering and images

This software is based in part on the work of the FreeType Team.

This software is based in part on the work of the Independent JPEG Group.

The engine archive includes the FreeType Project License. The [libjpeg-turbo notices](licenses/libjpeg-turbo.txt) include the Independent JPEG Group and Modified BSD terms.

### Unicode and ICU

Copyright © 2016-2025 Unicode, Inc.

The engine uses ICU for internationalization and Unicode support. The [Unicode and ICU notices](licenses/unicode-icu.txt) include the Unicode License v3, earlier ICU copyright and permission notices and third-party terms.

## Android libraries

The Android runtime dependencies include the following projects under the [Apache License, Version 2.0](https://www.apache.org/licenses/LICENSE-2.0). The license text is also included in the bundled license archive.

- AndroidX libraries, including DataStore and Preference, from the Android Open Source Project
- Kotlin standard library, Kotlin coroutines, Kotlin serialization and JetBrains annotations
- Google Guava ListenableFuture
- Okio by Square
- KeepSafe ReLinker
- JSpecify annotations

The Flutter Android embedding and engine have their own notices in the Flutter distribution. The debug build also includes the Khronos Vulkan Validation Layers on ARM64. See the `vulkan-validation-layers` entries in the bundled archive.

### Android preferences

The shared_preferences plugin uses AndroidX DataStore. The native Dart JNI bridge includes code generated from the Android NDK JNI header (Copyright (C) 2006 The Android Open Source Project, Apache License 2.0) and Dart API code (Copyright (c) 2020, the Dart project authors, BSD-3-Clause). See the jni license in the bundled archive.

### Protocol Buffers in AndroidX DataStore

The following terms apply to the Protocol Buffers code in datastore-preferences-external-protobuf.

Copyright 2008 Google Inc.  All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are
met:

    * Redistributions of source code must retain the above copyright
notice, this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above
copyright notice, this list of conditions and the following disclaimer
in the documentation and/or other materials provided with the
distribution.
    * Neither the name of the copyright holder nor the names of its
contributors may be used to endorse or promote products derived from
this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
"AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
