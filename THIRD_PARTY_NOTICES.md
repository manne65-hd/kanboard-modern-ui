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

- AndroidX libraries from the Android Open Source Project
- Kotlin standard library, Kotlin coroutines and JetBrains annotations
- Google Guava ListenableFuture
- KeepSafe ReLinker
- JSpecify annotations

The Flutter Android embedding and engine have their own notices in the Flutter distribution. The debug build also includes the Khronos Vulkan Validation Layers on ARM64. See the `vulkan-validation-layers` entries in the bundled archive.
