/// Sabit ölçüler (`docs/token-map.md`). Boşluklar `TfSpacing`'tedir.
abstract final class TfSizes {
  /// İçerik en fazla genişliği.
  static const double contentMaxWidth = 1152;

  /// Paragraf metin bloklarının okunabilirlik için en fazla genişliği.
  static const double proseMaxWidth = 720;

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

  /// Buton dışındaki küçük satır ikonu: onay glifi, konum ikonu.
  static const double iconSmMd = 18;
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

  /// Açılır pencerelerin (`TfDialog`: görsel penceresi, katılım formu, KVKK
  /// metni, onay penceresi) en fazla genişliği.
  static const double dialogMaxWidth = 1040;

  /// Görsel penceresindeki (`TfImageViewer`) görsel alanının en/boy oranı.
  static const double viewerAspectRatio = 16 / 9;

  /// Görsel penceresindeki görsel alanının en fazla yüksekliği, ekran
  /// yüksekliğinin oranı olarak; pencere alçak ekranda da sığar.
  static const double viewerImageMaxHeightFactor = 0.5;

  /// Galeri bölümündeki görsel karolarının en/boy oranı.
  static const double galleryAspectRatio = 4 / 3;

  /// Proje kartındaki görsel alanının en/boy oranı.
  static const double cardImageAspectRatio = 16 / 9;

  /// Alt bilgideki kampüs görselinin en/boy oranı.
  static const double campusImageAspectRatio = 3;

  /// Bekleme göstergesinin çapı.
  static const double spinner = 32;

  /// Bekleme göstergesinin çizgi kalınlığı.
  static const double spinnerStroke = 3;

  /// Buton içindeki bekleme göstergesinin çapı.
  static const double buttonSpinner = 16;

  /// Buton içindeki bekleme göstergesinin çizgi kalınlığı.
  static const double buttonSpinnerStroke = 2;

  /// Bulunamadı sayfasındaki logonun kenarı.
  static const double notFoundLogo = 160;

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

  // ------------------------------------------------ Uzay görünümü (#123)

  /// Bölüm üst etiketindeki kırmızı çizginin genişliği.
  static const double eyebrowBar = 28;

  /// Alt bilgi sütun başlığındaki kırmızı çizginin genişliği.
  static const double eyebrowBarShort = 16;

  /// Kırmızı vurgu çizgilerinin kalınlığı (üst etiket, menü linki altı).
  static const double accentBarThickness = 2;

  /// Hero'nun en az yüksekliği: ekran yüksekliğinden çıkarılan üst bar payı.
  static const double heroHeaderAllowance = 84;

  /// Hero yörünge kompozisyonunun en fazla kenarı (yalnız masaüstü).
  static const double heroOrbitMaxSize = 440;

  /// Yörünge merkezindeki beyaz logo dairesinin kutuya oranı (`inset: 30%`).
  static const double orbitCoreFactor = 0.4;

  /// Yörünge dairesindeki logonun daireye oranı.
  static const double orbitLogoFactor = 0.78;

  /// Hero rozetindeki ("Güncel", üst hap) kırmızı noktanın çapı.
  static const double pillDot = 8;

  /// Küçük rozet noktası çapı.
  static const double badgeDot = 6;

  /// "Başvurular açık" canlı noktasının çapı.
  static const double liveDot = 12;

  /// Nokta çevresindeki hale kalınlığı (`TfShadows.halo`).
  static const double haloWidth = 4;

  /// Büyük buton yüksekliği (hero, katılım paneli).
  static const double buttonHeightLarge = 48;

  /// Büyük butondaki ikonun boyutu.
  static const double buttonIconLarge = 18;

  /// Butondaki ileri okunun üzerine gelince kayma mesafesi.
  static const double iconNudge = 3;

  /// Bölüm başlığının yanındaki aracın (ör. arama kutusu) en fazla genişliği.
  static const double sectionTrailingMaxWidth = 360;

  /// Arama kutusunun yüksekliği.
  static const double searchFieldHeight = 48;

  /// Hakkımızda onay ikonunun çapı.
  static const double checkIcon = 32;

  /// Adım kartı ikon karosunun kenarı.
  static const double stepIcon = 52;

  /// Adım kartı ikonunun boyutu.
  static const double stepIconGlyph = 26;

  /// Zaman çizelgesi noktasının çapı.
  static const double timelineDot = 16;

  /// Zaman çizelgesi noktasının içindeki kırmızı çekirdeğin çapı.
  static const double timelineDotCore = 6;

  /// Zaman çizelgesi dikey çizgisinin kalınlığı.
  static const double timelineLine = 2;

  /// Zaman çizelgesi kartlarının soldan girintisi (nokta + boşluk).
  static const double timelineGutter = 34;

  /// Zaman çizelgesi kartının üzerine gelince yükselmesi.
  static const double timelineLift = 2;

  /// Sosyal medya karosunun en fazla kenarı.
  static const double socialTile = 84;

  /// Sosyal medya karosundaki ikonun en fazla boyutu.
  static const double socialTileIcon = 28;

  /// Sosyal karoda ikon boyutunun karo kenarına oranı.
  static const double socialTileIconFactor = 0.34;

  /// Üye kartı avatar çapı (uzay görünümü).
  static const double avatar = 88;

  /// Avatarın beyaz kenarlığı.
  static const double avatarBorder = 4;

  /// Avatar çevresindeki kesikli yörünge halkasının avatardan uzaklığı.
  static const double avatarOrbitInset = 11;

  /// Üye kartının üst gradyan şeridinin yüksekliği.
  static const double memberBandHeight = 76;

  /// Üye kartının esnek temel ve en fazla genişliği.
  static const double memberCardBasis = 176;
  static const double memberCardMaxWidth = 260;

  /// Mobilde (640 px altı) üye kartının esnek temel genişliği.
  static const double memberCardBasisMobile = 160;

  /// Galeri mozaik satır yüksekliği: mobil (ekranın %30'u, 120–170).
  static const double galleryRowFactorMobile = 0.30;
  static const double galleryRowMinMobile = 120;
  static const double galleryRowMaxMobile = 170;

  /// Galeri mozaik satır yüksekliği: tablet ve üstü (ekranın %18'i, 150–230).
  static const double galleryRowFactor = 0.18;
  static const double galleryRowMin = 150;
  static const double galleryRowMax = 230;

  /// Galeri karosu başlığındaki büyütme ikonu dairesinin çapı.
  static const double tileActionSize = 36;

  /// Üzerine gelince görsel yakınlaşma oranı (kart, galeri).
  static const double imageHoverScale = 1.05;

  /// Küçük resimde üzerine gelince yakınlaşma oranı.
  static const double thumbHoverScale = 1.07;

  /// Proje kartlarının ızgarada en az genişliği.
  static const double projectCardMinWidth = 300;

  /// Üst bar logo dairesi: başta, kaydırınca, mobilde.
  static const double headerPlate = 56;
  static const double headerPlateSmall = 44;
  static const double headerPlateMobile = 48;

  /// Alt bilgideki logo ve üniversite dairesinin çapı.
  static const double footerPlate = 64;

  static const double borderThin = 1;
  static const double focusRing = 2;
}
