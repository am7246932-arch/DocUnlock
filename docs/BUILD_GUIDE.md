# Android Build Guide

## Requirements

- Flutter stable with Dart SDK satisfying `>=3.3.0 <4.0.0`.
- Android SDK and Android command-line build tools.
- A Java version supported by the Flutter-generated Android Gradle project.

## Generate Android platform files

This repository keeps generated Android platform scaffolding out of the source archive. From the repository root, run:

```bash
flutter create --platforms=android --org com.docunlock --project-name docunlock .
```

If the Android folder already exists, do not run this command unnecessarily; inspect and preserve your existing Android configuration first.

## Install dependencies and generate launcher icons

```bash
flutter pub get
dart run flutter_launcher_icons
```

## Run checks

```bash
flutter analyze
flutter test
```

A test directory may be added as the project gains automated tests. If `flutter test` reports that no tests are found, that is not a substitute for device testing.

## Build a debug APK

```bash
flutter build apk --debug
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

## Build a release APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Build an Android App Bundle

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

## Google Play signing

A Play release must be signed using a private upload keystore and matching Gradle signing configuration. Create and back up the keystore securely. Store passwords in a secure local environment or GitHub Actions Secrets. Never commit keystores, signing passwords, API keys, or other credentials to the repository.

Before publishing, verify the application ID, version, target SDK, privacy policy, store listing, screenshots, content declarations, and Google Play policy requirements.
