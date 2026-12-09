# Feature Matrix

| Feature | Current MVP status | Notes |
|---|---|---|
| Arabic / English interface | Implemented | Language can be switched in the app bar. |
| Light / dark themes | Implemented | Theme preference is stored locally. |
| Select PDF, DOC, DOCX, PPT, PPTX, XLS, XLSX | Implemented | File selection only; not document decryption or rendering. |
| Import TXT and CSV lists | Implemented | Simple delimiter-based text parsing. |
| Import DOCX lists | Implemented | Extracts text runs from `word/document.xml`. |
| Import XLSX lists | Implemented | Reads cell values from workbook sheets. |
| Import legacy XLS lists | Not implemented | Convert the list to XLSX first. |
| Save a known password securely | Implemented | Uses the platform secure-storage plugin. |
| Automatically test password candidates | Not included | The app does not perform password guessing or bypass protection. |
| Decrypt / preview / export protected files | Not implemented | Use a compatible document app after entering a known password. |
| Offline-first operation | Implemented by current app design | No app backend or network API is configured. |

Update this table whenever implementation changes. Do not describe planned features as released functionality.
