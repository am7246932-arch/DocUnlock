# DocUnlock

**DocUnlock** is an offline-first Android document access helper. This repository contains the Flutter application source, branding asset, and a GitHub Actions workflow for producing Android builds.

## Current MVP features

- Arabic and English interface (switch from the app bar).
- Light and dark themes.
- Select protected document files: PDF, DOC, DOCX, PPT, PPTX, XLS, XLSX.
- Import a password reference list from TXT, CSV, DOCX, or XLSX and preview the number of imported entries.
- Enter a password already known to the user and store it using Android secure storage.
- No account, backend, cloud upload, or network API is used by the app.

### Important scope notes

- The app does **not** automatically test a list of candidate passwords or attempt to bypass document protection.
- It does not yet decrypt, render, or export protected documents. After retrieving a password you already know, use a compatible document application to open the file.
- Legacy `.xls` files can be selected as target documents, but `.xls` password-list parsing is not implemented in this MVP. Save a password list as `.xlsx` first.
- The current password-list importer is a convenience parser, not a universal Office document parser. Complex layouts, formulas, merged cells, and encrypted list files may not import as expected.
- The icon is a generated brand concept. Review trademark and store listing requirements before publishing.

## Requirements

- Flutter stable (Dart SDK `>=3.3.0 <4.0.0`).
- Android SDK and Android Studio command-line tools for local Android builds.

## Prepare Android platform files

This archive keeps the Flutter source focused. Generate the standard Android Gradle wrapper and platform scaffolding once:

```bash
flutter create --platforms=android --org com.docunlock --project-name docunlock .
```

Then install dependencies and generate launcher icons:

```bash
flutter pub get
dart run flutter_launcher_icons
```

Run on a connected device:

```bash
flutter run
```

Build a test APK:

```bash
flutter build apk --release
```

Build an Android App Bundle for Google Play:

```bash
flutter build appbundle --release
```

## GitHub

Create a repository named `DocUnlock`, upload the contents of this folder, and push to the `main` branch. The workflow at `.github/workflows/android-build.yml` generates Android scaffolding, analyzes the code, and builds a debug APK artifact. A signed Play Store release requires your own upload keystore and signing configuration; never commit signing keys or passwords to GitHub.

## Privacy and security

- Imported list content is processed in memory and is not uploaded.
- A password explicitly saved by the user is stored through `flutter_secure_storage`.
- The app does not send documents or passwords to a server.
- Before a public release, commission a security review and add a clear privacy policy describing actual data handling.

## Version

`1.0.0+1` — initial MVP source package.

## Project documentation

- [Project overview](docs/PROJECT_OVERVIEW.md)
- [Feature matrix](docs/FEATURES.md)
- [Android build guide](docs/BUILD_GUIDE.md)
- [Privacy and data handling notes](docs/PRIVACY.md)
- [Helper scripts](scripts/README.md)

## Helper scripts

From the repository root, run `bash scripts/check_project.sh`, `bash scripts/build_apk.sh release`, or `bash scripts/build_aab.sh` on a machine or CI runner with Flutter and the Android build requirements installed.
