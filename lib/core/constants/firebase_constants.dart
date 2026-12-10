/// Firebase emülatörü için sabit ayar değerleri.
///
/// `demo-` önekli proje kimliği emülatörlerin hiçbir gerçek Firebase hizmetine
/// bağlanmamasını garanti eder (D-40); buradaki anahtar ve kimlik değerleri
/// yerel emülatör içindir, gizli değildir.
abstract final class FirebaseConstants {
  /// Yerel emülatör proje kimliği (`firebase/.firebaserc` ile eşitlenir).
  static const String emulatorProjectId = 'demo-gu-teknofest';

  /// Emülatörün kabul ettiği sahte API anahtarı (gerçek anahtar değildir).
  static const String emulatorApiKey = 'demo-api-key';

  /// Emülatör için sahte web uygulama kimliği.
  static const String emulatorAppId = '1:0:web:0';

  /// Emülatör için sahte mesajlaşma gönderici kimliği.
  static const String emulatorSenderId = '0';

  /// Emülatör için depolama kovası adı.
  static const String emulatorStorageBucket = 'demo-gu-teknofest.appspot.com';

  /// Emülatör hub durum adresi (`tool/dev.sh --env emulator` bu adresi yoklar).
  static const String emulatorHubUrl = 'http://127.0.0.1:4400/emulators';
}
