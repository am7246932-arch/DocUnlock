# Helper scripts

Run these scripts from the repository root on Linux, macOS, or a compatible CI runner with Flutter installed:

```bash
bash scripts/check_project.sh
bash scripts/build_apk.sh debug
bash scripts/build_apk.sh release
bash scripts/build_aab.sh
```

The scripts do not install Flutter or Android SDK components. They do not configure release signing. For Google Play, configure signing securely and follow `docs/BUILD_GUIDE.md`.
