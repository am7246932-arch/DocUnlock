#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Error: Flutter is not installed or is not on PATH." >&2
  exit 1
fi

flutter pub get
flutter build appbundle --release
echo "AAB output: build/app/outputs/bundle/release/app-release.aab"
echo "Reminder: configure and verify private upload-key signing before Play Store release."
