/// Sabit ölçüler (`docs/token-map.md`). Boşluklar `TfSpacing`'tedir.
abstract final class TfSizes {
  /// İçerik en fazla genişliği.
  static const double contentMaxWidth = 1152;

  /// Paragraf metin bloklarının okunabilirlik için en fazla genişliği.
  static const double proseMaxWidth = 720;

  /// Hero istatistik kartının en fazla genişliği.
  static const double heroStatsMaxWidth = 720;

  /// Admin form içeriklerinin en fazla genişliği.
  static const double formMaxWidth = 720;

  /// Üst bar logosu, sayfa başında.
  static const double headerLogoLarge = 72;

  /// Üst bar logosu, sayfa kaydırılınca.
  static const double headerLogoSmall = 44;

  /// Üst barın küçülmeye başladığı kaydırma miktarı.
  static const double headerShrinkOffset = 24;

  /// En küçük dokunma alanı; ikon butonların kenarı.
  static const double tapTarget = 44;

  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 40;

  /// Çekmece menü genişliği.
  static const double drawerWidth = 320;

  /// Masaüstü admin yan menü genişliği.
  static const double adminSideNavWidth = 256;

  /// "Yakında" kartının en fazla genişliği.
  static const double comingSoonMaxWidth = 480;

  /// Durum görünümlerinin (hata, yükleniyor, boş) en fazla genişliği.
  static const double stateMaxWidth = 480;

  /// Açılır pencerelerin (`TfDialog`) en fazla genişliği.
  static const double dialogMaxWidth = 560;

  /// Görsel penceresindeki (`TfImageViewer`) görsel alanının en/boy oranı.
  static const double viewerAspectRatio = 16 / 9;

  /// Galeri bölümündeki görsel karolarının en/boy oranı.
  static const double galleryAspectRatio = 4 / 3;

  /// Proje kartındaki görsel alanının en/boy oranı.
  static const double cardImageAspectRatio = 16 / 9;

  /// Bekleme göstergesinin çapı.
  static const double spinner = 32;

  /// Bekleme göstergesinin çizgi kalınlığı.
  static const double spinnerStroke = 3;

  /// Buton içindeki bekleme göstergesinin çapı.
  static const double buttonSpinner = 16;

  /// Buton içindeki bekleme göstergesinin çizgi kalınlığı.
  static const double buttonSpinnerStroke = 2;

  /// Masaüstünde geçmiş etkinlikler listesinin en fazla yüksekliği.
  static const double pastEventsMaxHeight = 560;

  /// Bulunamadı sayfasındaki logonun kenarı.
  static const double notFoundLogo = 160;

  /// Alt bilgideki üniversite logosunun en fazla yüksekliği.
  static const double footerLogo = 56;

  /// Alt bilgideki kampüs görselinin en fazla genişliği.
  static const double footerImageWidth = 240;

  /// Ekibimiz üye kartındaki avatar çapı.
  static const double memberAvatar = 96;

  /// Admin galeri listesi satırındaki küçük görsel önizlemesinin genişliği.
  static const double adminThumbnail = 96;

  /// Yönetici giriş kartının en fazla genişliği.
  static const double authCardMaxWidth = 440;

  /// Beyaz daire zeminli logoda görselin daireye oranı: kare görsel dairenin
  /// içine kırpılmadan sığar.
  static const double logoPlateContentFactor = 0.72;

  /// Tıklanabilir kartın üzerine gelince yükseldiği mesafe.
  static const double cardLift = 4;

  /// Belirme hareketinde (`TfReveal`) öğenin başladığı dikey kayma mesafesi.
  static const double revealOffset = 20;

  static const double borderThin = 1;
  static const double focusRing = 2;
}
