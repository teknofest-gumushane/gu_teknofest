/// Uygulama genelindeki sabitler. Arayüz metinleri burada değil ARB'dedir.
abstract final class AppConstants {
  /// Sahte veri dosyalarının klasörü (`ENV=mock`).
  static const String mockAssetDir = 'assets/mock';

  /// Sahte veri dosyalarının uzantısı.
  static const String mockAssetExtension = '.json';

  /// Kulübün iletişim e-posta adresi; gerçek adres #21'de girilecek.
  static const String contactEmail = '';

  /// Kulübün Instagram hesap adresi; gerçek adres #21'de girilecek.
  static const String instagramUrl = '';

  /// Kulübün WhatsApp davet / iletişim bağlantısı; gerçek adres #21'de
  /// girilecek.
  static const String whatsappUrl = '';

  /// Kulübün YouTube kanal adresi; gerçek adres #21'de girilecek.
  static const String youtubeUrl = '';

  /// Kulübün LinkedIn sayfa adresi; gerçek adres #21'de girilecek.
  static const String linkedinUrl = '';
}

/// Görsel dosya yolları.
abstract final class AppAssets {
  /// Resmi TEKNOFEST logosu (saydam zeminli PNG; `assets/README.md`).
  static const String logo = 'assets/images/logo.png';

  /// Üniversite logosu; dosya gelene kadar `null` (#21).
  static const String? universityLogo = null;

  /// Kampüs görseli; dosya gelene kadar `null` (#21).
  static const String? campusImage = null;
}
