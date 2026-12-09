#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Error: Flutter is not installed or is not on PATH." >&2
  exit 1
fi

MODE="${1:-release}"
case "$MODE" in
  debug|release) ;;
  *) echo "Usage: $0 [debug|release]" >&2; exit 2 ;;
esac

flutter pub get
flutter build apk "--${MODE}"
echo "APK output: build/app/outputs/flutter-apk/app-${MODE}.apk"
