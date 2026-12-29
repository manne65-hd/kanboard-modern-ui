#!/usr/bin/env bash
# Run from any directory. Stop at the first failing check.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed .
flutter analyze --no-pub --fatal-infos --fatal-warnings
./test/implementation/check_documentation_lints.sh
flutter test --no-pub --coverage
awk -F: '
  /^LF:/ { found += $2 }
  /^LH:/ { hit += $2 }
  END {
    if (!found) { print "No executable lines in coverage report"; exit 1 }
    printf "Line coverage: %d/%d (%.1f%%)\n", hit, found, 100 * hit / found
  }
' coverage/lcov.info
dart doc .
python3 -B -m unittest discover -s test/implementation -p 'test_*.py'
python3 -B -u tool/license_audit/check.py
