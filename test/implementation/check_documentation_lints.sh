#!/usr/bin/env bash
# Run after flutter pub get. Keep deliberately invalid examples outside the app.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/.dart_tool" "$work/lib"
cp analysis_options.yaml pubspec.yaml "$work/"
cp .dart_tool/package_config.json "$work/.dart_tool/"
cd "$work"
analyze_probe() {
  flutter analyze --no-pub --fatal-infos --fatal-warnings lib
}

# A clean control prevents unrelated errors from masquerading as lint failures.
printf '%s\n' '/// A documented type.' 'class Probe {}' > lib/probe.dart
analyze_probe

expect_rejection() {
  local rule=$1
  printf '%s\n' "$2" 'class Probe {}' > lib/probe.dart
  if analyze_probe > findings.log 2>&1; then
    echo "Analyzer accepted a violation of $rule." >&2
    exit 1
  fi
  if ! grep -F 'probe.dart' findings.log | grep -F "$rule"; then
    cat findings.log >&2
    exit 1
  fi
}

expect_rejection public_member_api_docs ''
expect_rejection slash_for_doc_comments '/** A documented type. */'
