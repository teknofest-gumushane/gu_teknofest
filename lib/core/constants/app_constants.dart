/// Uygulama genelindeki sabitler. Arayüz metinleri burada değil ARB'dedir.
abstract final class AppConstants {
  /// Sahte veri dosyalarının klasörü (`ENV=mock`).
  static const String mockAssetDir = 'assets/mock';

  /// Sahte veri dosyalarının uzantısı.
  static const String mockAssetExtension = '.json';

  /// Kulübün iletişim e-posta adresi.
  ///
  /// GEÇİCİ İÇERİK (#21): Gerçek kulüp e-posta adresi geldiğinde güncellenecek.
  static const String contactEmail = 'iletisim@example.com';

  /// Kulübün Instagram hesap adresi.
  ///
  /// GEÇİCİ İÇERİK (#21): Gerçek Instagram bağlantısı geldiğinde güncellenecek
  /// (hesap yoksa boş bırakılır).
  static const String instagramUrl = 'https://example.com/instagram';

  /// Kulübün WhatsApp davet / iletişim bağlantısı.
  ///
  /// GEÇİCİ İÇERİK (#21): Gerçek WhatsApp bağlantısı geldiğinde güncellenecek
  /// (hesap yoksa boş bırakılır).
  static const String whatsappUrl = 'https://example.com/whatsapp';

  /// Kulübün YouTube kanal adresi.
  ///
  /// GEÇİCİ İÇERİK (#21): Gerçek YouTube bağlantısı geldiğinde güncellenecek
  /// (hesap yoksa boş bırakılır).
  static const String youtubeUrl = 'https://example.com/youtube';

  /// Kulübün LinkedIn sayfa adresi.
  ///
  /// GEÇİCİ İÇERİK (#21): Gerçek LinkedIn bağlantısı geldiğinde güncellenecek
  /// (hesap yoksa boş bırakılır).
  static const String linkedinUrl = 'https://example.com/linkedin';
}

/// Görsel dosya yolları.
abstract final class AppAssets {
  /// Resmi TEKNOFEST logosu (saydam zeminli PNG; `assets/README.md`).
  static const String logo = 'assets/images/logo.png';

  /// Üniversite logosu (saydam zeminli PNG; `assets/README.md`).
  ///
  /// GEÇİCİ İÇERİK (#21): Gerçek üniversite logosu (PNG) ve izin bilgisi
  /// geldiğinde `assets/images/universite-logo.png` dosyası güncellenecek.
  static const String universityLogo = 'assets/images/universite-logo.png';

  /// Kampüs görseli (`assets/README.md`).
  ///
  /// GEÇİCİ İÇERİK (#21): İzinli gerçek kampüs fotoğrafı (uzun kenar <= 1600
  /// px) geldiğinde `assets/images/kampus.jpg` dosyası güncellenecek.
  static const String campusImage = 'assets/images/kampus.jpg';
}
