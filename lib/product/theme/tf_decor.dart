import 'package:flutter/widgets.dart';

/// Süsleme katmanlarının (yıldız, yörünge, ızgara, nokta deseni, ufuk ışıması,
/// kesikli çizgi) token'ları (`docs/token-map.md` → Süsleme). Renk ve çizim
/// ölçülerini yalnız `lib/product/widget` içindeki süsleme widget'ları
/// (`TfStarField`, `TfOrbitRings`, `TfGridPattern`, `TfDotPattern`,
/// `TfHorizonGlow`, `TfGlowSpot`, `TfDashedLine`, `TfDashedBorder`,
/// `TfShootingStar`) ve bölüm
/// çerçevesi kullanır; bölümler yalnız yerleşimleri ([TfDecorPlacement]) ve
/// yerleşim oranlarını (ör. [stepConnectorInsetFactor]) kullanır. Renkler
/// D-50 paletinin saydam tonlarıdır; yeni renk yok.
abstract final class TfDecor {
  // ---------------------------------------------------------------- Renkler

  /// Koyu zemindeki süsleme halkası (`onBrand` %8).
  static const Color ringOnDark = Color(0x14FFFFFF);

  /// Koyu zemindeki belirgin halka (`onBrand` %14).
  static const Color ringOnDarkStrong = Color(0x24FFFFFF);

  /// Koyu zemindeki kesikli halka (`onBrand` %20).
  static const Color ringOnDarkDashed = Color(0x33FFFFFF);

  /// Açık zemindeki süsleme halkası (`primary` %12).
  static const Color ringOnLight = Color(0x1F1D3FD1);

  /// Açık zemindeki kesikli halka / bağlantı çizgisi (`primary` %40).
  static const Color ringOnLightDashed = Color(0x661D3FD1);

  /// Yörüngedeki eğik kırmızı elips (`accent` %38).
  static const Color orbitAccent = Color(0x61E93820);

  /// Yörünge merkezinin arkasındaki mavi ışıma (`primary` %60).
  static const Color orbitGlow = Color(0x991D3FD1);

  /// Bölüm köşesindeki yumuşak mavi ışık lekesi (`primary` %28).
  static const Color glowSpot = Color(0x471D3FD1);

  /// Izgara deseni çizgisi (`onBrand` %4).
  static const Color gridLine = Color(0x0AFFFFFF);

  /// Açık zemindeki nokta deseni (`primary` %22).
  static const Color dotOnLight = Color(0x381D3FD1);

  /// Ufuk yayının gövdesi (`brandDark` %55).
  static const Color horizonFill = Color(0x8C0A0E2E);

  /// Ufuk yayının tepesindeki parlak mavi (`primary` %42).
  static const Color horizonCore = Color(0x6B1D3FD1);

  /// Ufuk yayının üstündeki ışıma (`primary` %55).
  static const Color horizonGlow = Color(0x8C1D3FD1);

  /// Ufuk yayının ince kenar çizgisi (`onBrand` %22).
  static const Color horizonRim = Color(0x38FFFFFF);

  /// Yıldız rengi (opaklık yıldız başına [TfStar.alpha] ile verilir).
  static const Color star = Color(0xFFFFFFFF);

  /// Kırmızı yıldız (yörüngedeki "gezegen" tonunda).
  static const Color starAccent = Color(0xFFE93820);

  /// Yörüngedeki kırmızı gezegen ve onun ışıması (`accent` %80).
  static const Color planetAccent = Color(0xFFE93820);
  static const Color planetAccentGlow = Color(0xCCE93820);

  /// Yörüngedeki beyaz gezegen ve ışıması (`onBrand` %80).
  static const Color planetStar = Color(0xFFFFFFFF);
  static const Color planetStarGlow = Color(0xCCFFFFFF);

  /// Işımaların saydam bitiş renkleri (aynı ton, %0).
  static const Color orbitGlowEnd = Color(0x001D3FD1);
  static const Color planetAccentGlowEnd = Color(0x00E93820);
  static const Color planetStarGlowEnd = Color(0x00FFFFFF);

  /// Yörüngedeki mavi gezegen.
  static const Color planetPrimary = Color(0xFF1D3FD1);

  /// Gezegen halesi (`accent` %20).
  static const Color planetHaloColor = Color(0x33E93820);

  /// Maske katmanlarında opak renk (yalnız alfa kanalı kullanılır).
  static const Color maskSolid = Color(0xFF000000);

  /// Maske katmanlarında saydam renk.
  static const Color maskClear = Color(0x00000000);

  /// Kayan yıldızın kuyruk ucu (beyaz %0; baş [star] rengindedir).
  static const Color shootingStarTail = Color(0x00FFFFFF);

  // ---------------------------------------------------------------- Ölçüler

  /// Izgara deseni hücre kenarı.
  static const double gridCell = 56;

  /// Izgara maskesinin merkezi (genişlik / yükseklik oranı olarak).
  static const Alignment gridMaskCenter = Alignment(0, -0.3);

  /// Izgara maskesinin tam opak kaldığı oran.
  static const double gridMaskSolidStop = 0.2;

  /// Izgara maskesinin tamamen saydamlaştığı oran.
  static const double gridMaskFadeStop = 0.75;

  /// Nokta deseni aralığı.
  static const double dotSpacing = 20;

  /// Nokta deseni nokta yarıçapı.
  static const double dotRadius = 1.2;

  /// Ufuk yayının çapı.
  static const double horizonDiameter = 2400;

  /// Ufuk yayının tepesinin hero altından yüksekliği.
  static const double horizonRise = 150;

  /// Ufuk yayı üstündeki ışımanın yayılma mesafesi.
  static const double horizonGlowExtent = 90;

  /// Ufuk tepesindeki parlak mavinin yarıçap oranı (çapa göre).
  static const double horizonCoreFactor = 0.25;

  /// Işık lekesinin saydamlaştığı oran.
  static const double glowSpotFadeStop = 0.65;

  /// Yörünge ışımasının saydamlaştığı oran.
  static const double orbitGlowFadeStop = 0.66;

  /// Yörünge ışımasının kutuya göre çap oranı (`inset: 8%`).
  static const double orbitGlowFactor = 0.84;

  /// Kesikli halkanın çizgi ve boşluk uzunluğu.
  static const double dashLength = 6;
  static const double dashGap = 5;

  /// Hakkımızda adım dizisindeki kesikli bağlantı çizgisinin iki yandan
  /// girintisi, kutu genişliğine oranla (CSS `left/right: 6%`).
  static const double stepConnectorInsetFactor = 0.06;

  /// Yörünge gezegeni çevresindeki hale kalınlığı.
  static const double planetHalo = 4;

  /// Yörünge gezegeninin beyaz kenarlığı.
  static const double planetBorder = 2;

  /// Kırmızı / beyaz gezegen ışımasının yarıçapı.
  static const double planetGlowRadius = 18;

  /// Ufuk ışımasının yukarı kayması (CSS `0 -30px`).
  static const double horizonGlowShift = 30;

  // ---------------------------------------------------------------- Yörünge

  /// Hero yörünge kompozisyonunun halkaları (önizleme `.orbit .ring`).
  static const List<TfOrbitRing> heroRings = [
    TfOrbitRing(tone: TfOrbitTone.line),
    TfOrbitRing(
      widthFactor: 0.76,
      heightFactor: 0.76,
      tone: TfOrbitTone.dashed,
      dashed: true,
    ),
    TfOrbitRing(widthFactor: 0.52, heightFactor: 0.52),
    TfOrbitRing(
      widthFactor: 1.12,
      heightFactor: 0.36,
      rotation: -0.314,
      tone: TfOrbitTone.accent,
    ),
  ];

  /// Hero yörüngesindeki üç küçük gezegen. Konumlar hareketin başlangıcıdır
  /// (durağan görüntü); hareketli hero'da (D-52) her gezegen kendi halkası
  /// üzerinde [TfOrbitPlanet.angularSpeed] hızıyla döner: dış halkadaki yavaş,
  /// içteki hızlı, ortadaki ters yönde.
  static const List<TfOrbitPlanet> heroPlanets = [
    TfOrbitPlanet(
      x: 0.883,
      y: 0.179,
      diameter: 12,
      kind: TfPlanetKind.accent,
      angularSpeed: 0.05,
    ),
    TfOrbitPlanet(
      x: 0.143,
      y: 0.63,
      diameter: 8,
      kind: TfPlanetKind.star,
      angularSpeed: -0.075,
    ),
    TfOrbitPlanet(
      x: 0.63,
      y: 0.725,
      diameter: 10,
      kind: TfPlanetKind.primary,
      angularSpeed: 0.11,
    ),
  ];

  // ---------------------------------------------------------------- Yıldızlar

  /// Birinci yıldız katmanı (260 px karo; önizlemedeki `.stars`).
  static const TfStarLayer starsBase = TfStarLayer(
    tile: 260,
    opacity: 1,
    drift: 5,
    stars: [
      TfStar(x: 0.12, y: 0.18, radius: 1.35, alpha: 0.85),
      TfStar(x: 0.63, y: 0.09, radius: 1.35, alpha: 0.55),
      TfStar(x: 0.82, y: 0.47, radius: 1.55, alpha: 0.75),
      TfStar(x: 0.37, y: 0.71, radius: 1.2, alpha: 0.45),
      TfStar(x: 0.91, y: 0.88, radius: 1.35, alpha: 0.8),
      TfStar(x: 0.24, y: 0.52, radius: 1.1, alpha: 0.35),
      TfStar(x: 0.52, y: 0.36, radius: 1.1, alpha: 0.5),
    ],
  );

  /// İkinci yıldız katmanı (410 px karo, bir kırmızı yıldız; `.stars.s2`).
  static const TfStarLayer starsAccent = TfStarLayer(
    tile: 410,
    opacity: 0.8,
    drift: 10,
    stars: [
      TfStar(x: 0.08, y: 0.64, radius: 1.65, alpha: 0.7),
      TfStar(x: 0.46, y: 0.22, radius: 1.35, alpha: 0.4),
      TfStar(x: 0.71, y: 0.76, radius: 1.55, alpha: 0.85, accent: true),
      TfStar(x: 0.88, y: 0.14, radius: 1.35, alpha: 0.6),
      TfStar(x: 0.30, y: 0.94, radius: 1.35, alpha: 0.5),
    ],
  );

  /// Hero'ya özel üçüncü yıldız katmanı (300 px karo, küçük ve soluk
  /// yıldızlar): yalnız hareketli hero yıldız alanında
  /// (`TfStarDensity.hero`, hareket açıkken) çizilir ve hero'daki yıldız
  /// sayısını yaklaşık %50 artırır. Durağan çizimlere (hareket azaltma,
  /// seyrek ve şerit yıldızlar) girmez. İki katmanın arasındaki hızla kayar.
  static const TfStarLayer starsHeroExtra = TfStarLayer(
    tile: 300,
    opacity: 0.9,
    drift: 7,
    stars: [
      TfStar(x: 0.05, y: 0.33, radius: 1.1, alpha: 0.6),
      TfStar(x: 0.29, y: 0.07, radius: 1, alpha: 0.45),
      TfStar(x: 0.43, y: 0.58, radius: 1.25, alpha: 0.7),
      TfStar(x: 0.67, y: 0.27, radius: 1, alpha: 0.5),
      TfStar(x: 0.76, y: 0.83, radius: 1.15, alpha: 0.65),
      TfStar(x: 0.18, y: 0.86, radius: 1.05, alpha: 0.4),
    ],
  );

  /// Seyrek yıldız alanının opaklığı (`.stars.sparse`).
  static const double starsSparseOpacity = 0.45;

  /// Üye kartı şeridindeki yıldızların opaklığı.
  static const double starsBandOpacity = 0.7;

  /// Tohumdan karo kaydırması üretirken kullanılan çarpanlar (tekrarlanabilir
  /// ama bölümden bölüme farklı yerleşim).
  static const int seedStepX = 97;
  static const int seedStepY = 61;

  // ------------------------------------- Hareketli uzay arka planı (D-52)

  /// Göz kırpmanın derinliği: yıldız parlaklığı kendi opaklığının
  /// `1 - starTwinkleDepth` katına iner, sonra yeniden tam parlaklığa çıkar.
  static const double starTwinkleDepth = 0.6;

  /// Göz kırpma evresi ve kayan yıldız konumu üretirken kullanılan adım
  /// (altın oranın kesirli kısmı): ardışık yıldızların evreleri birbirinden
  /// uzak düşer, rastgelelik yoktur.
  static const double twinklePhaseStep = 0.618034;

  /// Kayan yıldızın başlangıç bölgesi (alan genişliği / yüksekliğine oran).
  static const Rect shootingStarStartArea = Rect.fromLTRB(
    0.08,
    0.06,
    0.62,
    0.4,
  );

  /// Kayan yıldızın yönü (yataydan aşağı, radyan; soldan sağa iner).
  static const double shootingStarAngle = 0.42;

  /// Kayan yıldızın baş noktasının toplam yolu.
  static const double shootingStarTravel = 260;

  /// Kayan yıldızın kuyruk uzunluğu.
  static const double shootingStarLength = 120;

  /// Kayan yıldızın çizgi kalınlığı.
  static const double shootingStarWidth = 1.4;

  /// Kayan yıldızın en parlak anındaki opaklığı.
  static const double shootingStarOpacity = 0.85;

  // ---------------------------------------------------------------- Yerleşim

  /// Hero sol üstündeki büyük yay halkası.
  static const TfDecorPlacement heroArc = TfDecorPlacement(
    width: 1200,
    height: 1200,
    left: -420,
    top: -760,
  );

  /// Hakkımızda: sol alttaki halka.
  static const TfDecorPlacement aboutRing = TfDecorPlacement(
    width: 560,
    height: 560,
    left: -300,
    bottom: -320,
  );

  /// Hakkımızda: sağ üstteki nokta deseni.
  static const TfDecorPlacement aboutDots = TfDecorPlacement(
    width: 340,
    height: 230,
    top: 48,
    right: -40,
  );

  /// Ekibimiz: sol alttaki nokta deseni.
  static const TfDecorPlacement teamDots = TfDecorPlacement(
    width: 340,
    height: 230,
    left: -40,
    bottom: 56,
  );

  /// Hakkımızda listesi kartının sağ üst köşesindeki halka.
  static const TfDecorPlacement listCardRing = TfDecorPlacement(
    width: 260,
    height: 260,
    right: -110,
    top: -110,
  );

  /// Projeler: sağ üstteki ışık lekesi.
  static const TfDecorPlacement projectsGlow = TfDecorPlacement(
    width: 620,
    height: 620,
    right: -200,
    top: -200,
  );

  /// Projeler: soldaki büyük halka.
  static const TfDecorPlacement projectsRing = TfDecorPlacement(
    width: 900,
    height: 900,
    left: -560,
    top: 120,
  );

  /// Öne çıkan etkinlik kartı: dış halka.
  static const TfDecorPlacement featureRingOuter = TfDecorPlacement(
    width: 300,
    height: 300,
    right: -120,
    top: -120,
  );

  /// Öne çıkan etkinlik kartı: iç (kesikli) halka.
  static const TfDecorPlacement featureRingInner = TfDecorPlacement(
    width: 190,
    height: 190,
    right: -65,
    top: -65,
  );

  /// Galeri: sağ alttaki halka.
  static const TfDecorPlacement galleryRing = TfDecorPlacement(
    width: 700,
    height: 700,
    right: -420,
    bottom: -380,
  );

  /// Katılım paneli: dış halka.
  static const TfDecorPlacement joinRingOuter = TfDecorPlacement(
    width: 340,
    height: 340,
    right: -90,
    top: -170,
  );

  /// Katılım paneli: iç (kesikli) halka.
  static const TfDecorPlacement joinRingInner = TfDecorPlacement(
    width: 220,
    height: 220,
    right: -30,
    top: -110,
  );

  /// Sosyal medya: dikeyde ortalı dış halka.
  static const TfDecorPlacement socialsRingOuter = TfDecorPlacement(
    width: 520,
    height: 520,
    right: -140,
    centerVertically: true,
  );

  /// Sosyal medya: dikeyde ortalı iç (kesikli) halka.
  static const TfDecorPlacement socialsRingInner = TfDecorPlacement(
    width: 360,
    height: 360,
    right: -60,
    centerVertically: true,
  );
}

/// Yörünge halkasının renk tonu; açık / koyu zemine göre renge çevrilir.
enum TfOrbitTone {
  /// En soluk halka (koyu: `onBrand` %8, açık: `primary` %12).
  faint,

  /// Belirgin halka (koyu: `onBrand` %14, açık: `primary` %12).
  line,

  /// Kesikli halka tonu (koyu: `onBrand` %20, açık: `primary` %40).
  dashed,

  /// Eğik kırmızı elips (`accent` %38).
  accent,
}

/// Yörünge gezegeni türü.
enum TfPlanetKind {
  /// Kırmızı, haleli ve ışımalı.
  accent,

  /// Beyaz, ışımalı.
  star,

  /// Mavi, beyaz kenarlıklı.
  primary,
}

/// Bir yörünge halkası (ya da elipsi): kutuya oranla ölçüsü ve dönüşü.
@immutable
final class TfOrbitRing {
  /// Halka tanımı. Varsayılan: kutuyu dolduran düz daire.
  const TfOrbitRing({
    this.widthFactor = 1,
    this.heightFactor = 1,
    this.rotation = 0,
    this.dashed = false,
    this.tone = TfOrbitTone.faint,
  });

  /// Kutu genişliğine oranla genişlik.
  final double widthFactor;

  /// Kutu yüksekliğine oranla yükseklik.
  final double heightFactor;

  /// Merkez etrafında dönüş (radyan).
  final double rotation;

  /// Kesikli çizgi mi.
  final bool dashed;

  /// Renk tonu.
  final TfOrbitTone tone;

  @override
  bool operator ==(Object other) =>
      other is TfOrbitRing &&
      other.widthFactor == widthFactor &&
      other.heightFactor == heightFactor &&
      other.rotation == rotation &&
      other.dashed == dashed &&
      other.tone == tone;

  @override
  int get hashCode =>
      Object.hash(widthFactor, heightFactor, rotation, dashed, tone);
}

/// Yörüngedeki küçük bir gezegen: kutuya oranla merkezi, çapı ve türü.
@immutable
final class TfOrbitPlanet {
  /// Gezegen tanımı.
  const TfOrbitPlanet({
    required this.x,
    required this.y,
    required this.diameter,
    required this.kind,
    this.angularSpeed = 0,
  });

  final double x;
  final double y;
  final double diameter;
  final TfPlanetKind kind;

  /// Hareketli yörüngede halka üzerindeki dönüş hızı (radyan / saniye;
  /// negatif: ters yön). Durağan çizimde kullanılmaz.
  final double angularSpeed;

  @override
  bool operator ==(Object other) =>
      other is TfOrbitPlanet &&
      other.x == x &&
      other.y == y &&
      other.diameter == diameter &&
      other.kind == kind &&
      other.angularSpeed == angularSpeed;

  @override
  int get hashCode => Object.hash(x, y, diameter, kind, angularSpeed);
}

/// Bir yıldız: karo içindeki konumu (0–1), yarıçapı ve opaklığı.
@immutable
final class TfStar {
  /// Yıldız tanımı.
  const TfStar({
    required this.x,
    required this.y,
    required this.radius,
    required this.alpha,
    this.accent = false,
  });

  /// Karo genişliğine oranla yatay konum.
  final double x;

  /// Karo yüksekliğine oranla dikey konum.
  final double y;

  /// Yarıçap (mantıksal piksel).
  final double radius;

  /// Opaklık (0–1).
  final double alpha;

  /// Kırmızı (accent) yıldız mı.
  final bool accent;
}

/// Tekrarlanan bir yıldız karosu.
@immutable
final class TfStarLayer {
  /// Katman tanımı.
  const TfStarLayer({
    required this.tile,
    required this.opacity,
    required this.stars,
    this.drift = 0,
  });

  /// Karo kenarı (mantıksal piksel).
  final double tile;

  /// Hareketli yıldız alanında yatay kayma hızı (mantıksal piksel / saniye).
  /// Katmanlar farklı hızda kayar (derinlik); durağan çizimde kullanılmaz.
  final double drift;

  /// Katmanın toplam opaklığı.
  final double opacity;

  /// Karodaki yıldızlar.
  final List<TfStar> stars;
}

/// Bir süsleme öğesinin bölüm içindeki yeri ve ölçüsü (CSS `position:
/// absolute` karşılığı). Negatif kenar değerleri öğeyi bölümün dışına taşırır;
/// bölüm çerçevesi taşan kısmı kırpar.
@immutable
final class TfDecorPlacement {
  /// Yerleşim tanımı.
  const TfDecorPlacement({
    required this.width,
    required this.height,
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.centerVertically = false,
  });

  final double width;
  final double height;
  final double? left;
  final double? top;
  final double? right;
  final double? bottom;

  /// `true` ise öğe dikeyde ortalanır ([top] / [bottom] yok sayılır).
  final bool centerVertically;

  /// [child]'ı bu yerleşimle bir `Stack` içine koyar.
  Widget positioned(Widget child) {
    if (centerVertically) {
      return Positioned(
        left: left,
        right: right,
        top: 0,
        bottom: 0,
        width: width,
        // Bölüm halkadan alçaksa halka iki yandan eşit taşar.
        child: OverflowBox(
          minHeight: height,
          maxHeight: height,
          child: child,
        ),
      );
    }
    return Positioned(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      width: width,
      height: height,
      child: child,
    );
  }
}
