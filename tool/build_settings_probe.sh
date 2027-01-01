#!/usr/bin/env bash
# Build a separate debug APK without changing production Gradle settings.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git ls-files -z android | tar --null -T - -cf - | tar -xf - -C "$work"
cp -R lib licenses l10n.yaml pubspec.yaml pubspec.lock LICENSE THIRD_PARTY_NOTICES.md "$work/"
cp test/implementation/scaffold/settings_device_probe.dart "$work/lib/main.dart"
cd "$work"
python3 - <<'PY'
from pathlib import Path
gradle = Path('android/app/build.gradle.kts')
text = gradle.read_text()
app_id = 'applicationId = "io.github.manne65_hd.kanboardmodernui"'
if text.count(app_id) != 1:
    raise SystemExit('Unexpected application ID. Review probe isolation.')
gradle.write_text(text.replace(app_id, app_id[:-1] + '.settingsprobe"'))
manifest = Path('android/app/src/main/AndroidManifest.xml')
text = manifest.read_text().replace('android:label="Kanboard Modern-UI"',
    'android:allowBackup="false" android:label="KB-MUI Settings Probe"')
if 'android:allowBackup="false"' not in text:
    raise SystemExit('Unexpected probe manifest.')
manifest.write_text(text)
PY
# Only the isolated copy gets an executable probe entry point.
printf '\nFuture<void> main() => runSettingsProbe();\n' >> lib/main.dart
flutter pub get --offline --enforce-lockfile
flutter build apk --debug --no-pub
mkdir -p "$root/build/settings-probe"
cp build/app/outputs/flutter-apk/app-debug.apk "$root/build/settings-probe/probe.apk"
