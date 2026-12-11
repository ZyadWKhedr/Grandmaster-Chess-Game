# Core Module & Android Upload Signing Reference

This directory contains core configuration, theme tokens, extensions, services, and shared widgets.

## Android Upload Key Reference (Public Metadata)

- **Alias:** `upload`
- **Owner:** `CN=Zyad Khedr, L=Alexandria, C=EG`
- **Public Certificate:** `android/upload_certificate.pem`
- **SHA-1:** `5C:1D:86:68:73:04:6A:09:0C:89:52:A1:31:27:5F:B0:BE:46:65:1E`
- **SHA-256:** `51:7B:12:19:34:0F:49:AE:49:4A:AB:CE:7A:F7:83:89:C4:8C:A1:39:A9:93:47:B9:D6:FF:A0:A1:08:7D:6B:F1`

> Keep `android/app/new-upload-key.jks` and `android/key.properties` backed up privately outside Git.

### Commands Used

Generate upload keystore:
```bash
keytool -genkeypair -v -keystore android/app/new-upload-key.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
```

Export public PEM certificate for Google Play upload key reset:
```bash
keytool -export -rfc -keystore android/app/new-upload-key.jks -alias upload -file android/upload_certificate.pem
```
