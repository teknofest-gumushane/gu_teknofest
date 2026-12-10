/// Uygulama genelindeki sabitler. Arayüz metinleri burada değil ARB'dedir.
/// İletişim e-postası ve sosyal medya adresleri kulüp bilgisinde
/// (`ClubInfoModel`, sahte kipte `assets/mock/club_info.json`) tutulur.
abstract final class AppConstants {
  /// Sahte veri dosyalarının klasörü (`ENV=mock`).
  static const String mockAssetDir = 'assets/mock';

  /// Sahte veri dosyalarının uzantısı.
  static const String mockAssetExtension = '.json';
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
