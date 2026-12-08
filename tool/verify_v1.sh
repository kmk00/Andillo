#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
tool/make_fixtures.sh
dart format .
flutter analyze
flutter test
flutter build linux --release
echo "v1 verification passed."
