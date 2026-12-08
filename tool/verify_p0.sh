#!/usr/bin/env bash
# Verify the P0 baseline: fixtures, formatting, analysis, tests and Linux build.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "== fixtures"
tool/make_fixtures.sh

echo "== format"
dart format .

echo "== analyze"
flutter analyze

echo "== tests"
flutter test

echo "== build"
flutter build linux --debug

echo "P0 verification passed."
