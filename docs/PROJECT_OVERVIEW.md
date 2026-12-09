# DocUnlock — Project Overview

## Purpose

DocUnlock is an offline-first Android utility for organizing access details for documents the user is authorized to open. It lets the user select a document, import a reference list for viewing, and securely save a password the user already knows.

## Supported file selections

- Documents: `.pdf`, `.doc`, `.docx`
- Presentations: `.ppt`, `.pptx`
- Spreadsheets: `.xls`, `.xlsx`
- Password reference imports: `.txt`, `.csv`, `.docx`, `.xlsx`

The current importer does not parse legacy `.xls` password-list files. Save those lists as `.xlsx` before importing.

## Current MVP behavior

- Arabic and English interface.
- Light and dark themes.
- Local file selection through the Android file picker.
- Import and preview of supported password-reference formats.
- Secure local storage for a password explicitly entered by the user.
- No account, backend, cloud upload, or network API is used by the app.

## Current limitations

- The app does not automatically test candidate-password lists or bypass document protection.
- The app does not currently decrypt, render, or export protected documents.
- After retrieving a password already known to the user, open the document in a compatible document application.
- Complex Office layouts, formulas, merged cells, encrypted files, and unusual encodings may not import as expected.

## Technology

- Flutter and Dart
- `file_picker` for local file selection
- `flutter_secure_storage` for explicitly saved access details
- `shared_preferences` for UI preferences
- `archive` and `xml` for DOCX text extraction
- `excel` for XLSX list extraction

See `../pubspec.yaml` for dependency constraints.
