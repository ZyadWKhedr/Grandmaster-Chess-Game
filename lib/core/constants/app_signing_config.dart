/// Public Android App Signing upload certificate metadata.
///
/// The private keystore (`android/app/new-upload-key.jks`) and credentials
/// (`android/key.properties`) are intentionally gitignored and must never be
/// committed to version control.
class AppSigningConfig {
  const AppSigningConfig._();

  static const String uploadKeyAlias = 'upload';
  static const String certificateOwner = 'CN=Zyad Khedr, L=Alexandria, C=EG';
  static const String publicCertificatePath = 'android/upload_certificate.pem';
  static const String certificateSha1 =
      '5C:1D:86:68:73:04:6A:09:0C:89:52:A1:31:27:5F:B0:BE:46:65:1E';
  static const String certificateSha256 =
      '51:7B:12:19:34:0F:49:AE:49:4A:AB:CE:7A:F7:83:89:C4:8C:A1:39:A9:93:47:B9:D6:FF:A0:A1:08:7D:6B:F1';
}
