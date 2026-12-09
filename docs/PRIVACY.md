# Privacy and Data Handling Notes

## Current app behavior

The current MVP is designed to operate locally. It does not configure an application backend, account system, cloud upload, or network API.

- The user selects files through the Android file picker.
- Imported reference-list contents are processed locally for the in-app preview.
- A password is stored only when the user explicitly enters and saves it; the app uses `flutter_secure_storage`.
- UI preferences are stored locally using `shared_preferences`.

## Important release work

This document is a technical summary, not a legal privacy policy or a guarantee about every third-party library or operating-system behavior. Before public distribution:

1. Review the behavior of every dependency and any future SDK.
2. Test storage, backup, logs, screenshots, and temporary-file handling on supported Android versions.
3. Publish a complete privacy policy at a stable public URL.
4. Complete the Google Play Data safety form accurately for the final release build.
5. Re-check this document whenever data handling changes.
