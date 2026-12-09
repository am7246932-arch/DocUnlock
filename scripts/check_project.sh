#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Error: Flutter is not installed or is not on PATH." >&2
  exit 1
fi

flutter --version
flutter pub get
flutter analyze
if [ -d test ]; then
  flutter test
else
  echo "No test/ directory yet; skipping flutter test."
fi
