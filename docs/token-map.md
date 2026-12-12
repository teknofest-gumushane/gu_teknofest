# Token Eşlemesi

Arayüzdeki her renk, boşluk, ölçü ve süre bir token'dır; ekran koduna sayı ya da renk yazılmaz
(`CLAUDE.md` §6). Değerlerin kaynağı [`analiz.md`](analiz.md) §5'tir (renkler D-50: TEKNOFEST renk dili; uzay görünümünün ölçü ve süslemeleri D-51).
Token'lar `lib/product/theme/` içinde tanımlıdır. Yeni token eklerken bu tabloyu da güncelle.

## Renkler — `context.tf.colors.*` (`TfColors`)

| Token | Değer | Kullanım |
|---|---|---|
| `brandDark` | `#0A0E2E` | Üst bar, alt bilgi, gradyan başlangıcı |
| `primary` | `#1D3FD1` | Butonlar, linkler, etiketler, odak çerçevesi |
| `deep` | `#0E137A` | Başlıklar, koyu metin, gradyan ortası |
| `accent` | `#E93820` | Bölüm üst etiketleri, üzerine gelme, rozetler |
| `surface` | `#EEF6FA` | Sayfa arka planı |
| `card` | `#FFFFFF` | Kartlar, pencereler, çekmece |
| `text` | `#0A0F2C` | Gövde metni |
| `textMuted` | `#0E137A` %70 | İkincil metin |
| `textSubtle` | `#0E137A` %60 | Açıklama, ipucu |
| `onBrand` | `#FFFFFF` | Koyu zemin / gradyan üstündeki metin |
| `onBrandMuted` | `#FFFFFF` %80 | Koyu zemin üstünde ikincil metin, menü linkleri |
| `headerBackground` | `#0A0E2E` %95 | Yapışkan üst bar |
| `border` | `#1D3FD1` %20 | Kart ve alan kenarlıkları |
| `divider` | `#DCE7F0` | Ayırıcı çizgiler |
| `glass` | `#FFFFFF` %10 | Koyu zemin üstündeki yarı saydam yüzeyler |
| `glassBorder` | `#FFFFFF` %30 | Bunların kenarlığı; koyu bantta zaman çizelgesi kartının üzerine gelince kenarlığı (önizlemedeki %30, `bandLineHover`'dan daha soluk) |
| `scrim` | `#090A18` %80 | Pencere ve çekmece arkası karartma |
| `shadow` | `#0E137A` %35 | Yumuşak gölge rengi |
| `danger` | `#DC2626` | Hata durumu |
| `success` | `#16A34A` | Başarı durumu |
| `onBrandSubtle` | `#FFFFFF` %64 | Koyu zeminde soluk metin: istatistik etiketi, ipucu, çekmece numarası |
| `bandCard` | `#FFFFFF` %4 | Koyu bant üstündeki kart zemini |
| `bandFill` | `#FFFFFF` %6 | Koyu bantta hap, arama kutusu, sosyal karo zemini |
| `bandHover` | `#FFFFFF` %8 | Koyu bantta üzerine gelme zemini, rozet zemini |
| `bandLine` | `#FFFFFF` %12 | Koyu bantta ince çizgi, kart kenarlığı, ayraç |
| `bandLineStrong` | `#FFFFFF` %24 | Koyu bantta belirgin kenarlık: hayalet buton, çip, sosyal karo |
| `bandLineHover` | `#FFFFFF` %50 | Koyu bantta üzerine gelince kenarlık |
| `bandDeep` | `#0C1050` | Deep tonlu koyu bant zemini (`deep` %45, `brandDark` üstünde) |
| `borderLight` | `#1D3FD1` %16 | Açık zemindeki kart kenarlığı (adım, üye kartı) |
| `borderLightHover` | `#1D3FD1` %45 | Açık zemindeki kartın üzerine gelince kenarlığı |
| `primaryTint` | `#1D3FD1` %6 | Açık zeminde `outline` butonun üzerine gelme zemini |
| `primaryLine` | `#1D3FD1` %30 | `outline` buton çerçevesi; koyu bantta etiket zemini |
| `primaryLineStrong` | `#1D3FD1` %70 | Koyu bantta etiket kenarlığı, arama odak halkası |
| `primaryHalo` | `#1D3FD1` %25 | Birincil nokta / ikon halesi (`TfShadows.halo`) |
| `accentHalo` | `#E93820` %20 | Kırmızı nokta halesi |
| `successHalo` | `#16A34A` %22 | Yeşil durum noktası halesi |

Kırmızı (`accent`) açık zeminde yalnız çizgi ve noktada kullanılır, küçük metinde değil (kontrast);
açık zeminde üst etiket metni `deep`'tir.

## Gradyanlar — `TfGradients.*`

| Token | Yön | Renkler (duraklar) | Kullanım |
|---|---|---|---|
| `hero` | 135° | `brandDark → deep → heroGlow` (0 / .55 / 1) | Hero zemini (`TfColors.heroGlow` `#0721AC`, yalnız gradyanda) |
| `featureCard` | 145° | `primary → deep → brandDark` (0 / .58 / 1) | Öne çıkan etkinlik kartı |
| `joinPanel` | 120° | `brandDark → deep → heroGlow` (0 / .6 / 1) | Ekibe katılım paneli |
| `memberBand` | 135° | `brandDark → deep → primary` (0 / .55 / 1) | Üye kartı üst şeridi |
| `stepIcon` | 135° | `primary → deep` | Adım ikonu karosu, üye avatarı |
| `listCard` | 150° | `deep → brandDark` (0 / .72) | Hakkımızda onay listesi kartı |
| `footerLine` | yatay | saydam → `primary` → `accent` → `primary` → saydam (0 / .3 / .5 / .7 / 1) | Alt bilginin üst ışık çizgisi (2 px) |
| `timelineLine` | dikey | `primary → bandLine` | Zaman çizelgesi çizgisi |
| `cardImageScrim` | alttan | `brandDark` %85 → saydam (0 / .55) | Proje kartı görselinin altı |
| `tileScrim` | alttan | `brandDark` %90 → saydam (0 / .55) | Galeri karosu başlık şeridi |

## Boşluk — `TfSpacing.*`

| Token | Değer | | Token | Değer |
|---|---|---|---|---|
| `s2` | 2 | | `s22` | 22 |
| `s4` | 4 | | `s24` | 24 |
| `s6` | 6 | | `s28` | 28 |
| `s8` | 8 | | `s32` | 32 |
| `s10` | 10 | | `s40` | 40 |
| `s12` | 12 | | `s48` | 48 |
| `s14` | 14 | | `s56` | 56 |
| `s16` | 16 | | `s64` | 64 |
| `s18` | 18 (Hakkımızda paragraf arası) | | `s80` | 80 |
| `s20` | 20 | | `s96` | 96 |

Hazır boşluk widget'ları: `TfGap.h4` … `h64` (4, 8, 12, 16, 20, 24, 32, 40, 48, 64), `TfGap.w4` … `w40` (4, 8, 12, 16, 20, 24, 32, 40) (`SizedBox` yerine).
Hazır iç boşluklar `TfInsets.*`: `all8` … `all32`, `button` (20 / 12), `buttonLarge` (22 / 12), `navLink` (12 / 8), `drawerItem` (24 / 16), `tag` (12 / 4, düz etiket), `tagBand` (10 / 4, koyu bant etiketi), `chip` (16 / 8, seçilebilir çip), `pill` (14 / 6, hero üst hapı), `badge` (12 / 4, "Güncel" rozeti); parantezde yatay / dikey.
Sayfa kenar boşluğu: mobil `s16`, tablet `s24`, masaüstü `s32`. Bölüm dikey boşluğu: mobil `s80`, diğer `s96`.

## Köşe — `TfRadius.*`

| Token | Değer | Kullanım |
|---|---|---|
| `sm` | 8 | Küçük etiketler |
| `md` | 12 | Alanlar, küçük kartlar |
| `lg` | 16 | Kartlar |
| `xl` | 24 | Büyük kartlar, pencereler, görseller |
| `pill` | 999 | Butonlar, etiketler |
| `thumb` | 10 | Etkinlik küçük resimleri |
| `iconTile` | 14 | Adım kartı ikon karosu |
| `card` | 20 | Koyu bant kartları, üye kartı, boş durum çerçevesi |
| `cardInner` | 19 (`card` − `borderThin`) | Kenarlıklı kartın iç kırpması (üye kartı) |
| `socialTile` | 22 | Sosyal medya karosu |

Her birinin `…All` (`BorderRadius`) karşılığı vardır: `thumbAll`, `iconTileAll`, `cardAll`, `cardInnerAll`, `socialTileAll`.

## Ölçü — `TfSizes.*`

| Token | Değer | Kullanım |
|---|---|---|
| `contentMaxWidth` | 1152 | İçerik en fazla genişliği |
| `proseMaxWidth` | 720 | Paragraf metin bloklarının en fazla genişliği |
| `formMaxWidth` | 720 | Admin form içeriklerinin en fazla genişliği |
| `headerLogoLarge` | 72 | Üst bar logosu, sayfa başında |
| `headerLogoSmall` | 44 | Üst bar logosu, kaydırınca |
| `notFoundLogo` | 160 | Bulunamadı sayfasındaki logo |
| `logoPlateContentFactor` | 0.72 | Beyaz daire zeminli logoda görselin daireye oranı |
| `tapTarget` | 44 | En küçük dokunma alanı, ikon butonlar |
| `iconSm` / `iconMd` / `iconLg` / `iconXl` | 16 / 20 / 24 / 40 | İkon boyutları |
| `iconSmMd` | 18 | Buton dışındaki küçük satır ikonu (onay glifi, konum ikonu) |
| `drawerWidth` | 320 | Çekmece menü genişliği |
| `adminSideNavWidth` | 256 | Masaüstü admin yan menü genişliği |
| `borderThin` | 1 | Kenarlık kalınlığı |
| `focusRing` | 2 | Odak çerçevesi kalınlığı |
| `cardLift` | 4 | Tıklanabilir kartın üzerine gelince yükselmesi |
| `revealOffset` | 20 | Belirme hareketinde (`TfReveal`) başlangıç dikey kayması |
| `stateMaxWidth` | 480 | Durum görünümlerinin (hata, yükleniyor, boş) en fazla genişliği |
| `dialogMaxWidth` | 1040 | Açılır pencerelerin (`TfDialog`: görsel penceresi, katılım formu, KVKK metni, onay) en fazla genişliği |
| `viewerAspectRatio` | 16 / 9 | Görsel penceresindeki (`TfImageViewer`) görsel alanının en/boy oranı |
| `viewerImageMaxHeightFactor` | 0.5 | Görsel alanının en fazla yüksekliği, ekran yüksekliğinin oranı |
| `galleryAspectRatio` | 4 / 3 | Galeri bölümündeki görsel karolarının en/boy oranı |
| `cardImageAspectRatio` | 16 / 9 | Proje kartındaki görsel alanının en/boy oranı |
| `campusImageAspectRatio` | 3 | Alt bilgideki kampüs görselinin en/boy oranı |
| `spinner` | 32 | Bekleme göstergesinin çapı |
| `spinnerStroke` | 3 | Bekleme göstergesinin çizgi kalınlığı |
| `buttonSpinner` | 16 | Buton içindeki bekleme göstergesinin çapı |
| `buttonSpinnerStroke` | 2 | Buton içindeki bekleme göstergesinin çizgi kalınlığı |
| `footerImageWidth` | 240 | Alt bilgideki kampüs görselinin en fazla genişliği |
| `memberAvatar` | 96 | Ekibimiz üye kartındaki avatar çapı |
| `adminThumbnail` | 96 | Admin galeri listesi satırındaki küçük görsel önizlemesinin genişliği |
| `authCardMaxWidth` | 440 | Yönetici giriş kartının en fazla genişliği |
| `eyebrowBar` / `eyebrowBarShort` | 28 / 16 | Bölüm üst etiketi / alt bilgi sütun başlığı önündeki kırmızı çizgi |
| `accentBarThickness` | 2 | Kırmızı vurgu çizgilerinin kalınlığı |
| `heroHeaderAllowance` | 84 | Hero en az yüksekliği = ekran yüksekliği − bu pay |
| `heroOrbitMaxSize` | 440 | Hero yörünge kompozisyonunun en fazla kenarı (yalnız masaüstü) |
| `orbitCoreFactor` / `orbitLogoFactor` | 0.4 / 0.78 | Yörünge merkezindeki beyaz dairenin kutuya, logonun daireye oranı |
| `pillDot` / `badgeDot` / `liveDot` | 8 / 6 / 12 | Hap, rozet ve "başvurular açık" noktaları |
| `haloWidth` | 4 | Nokta halesi kalınlığı (`TfShadows.halo`) |
| `buttonHeightLarge` | 48 | Büyük buton yüksekliği (`TfButtonSize.large`) |
| `buttonIconLarge` | 18 | Büyük butondaki ikon |
| `iconNudge` | 3 | Butondaki ileri okun üzerine gelince kayması |
| `sectionTrailingMaxWidth` | 360 | Bölüm başlığı yanındaki aracın (arama) en fazla genişliği |
| `searchFieldHeight` | 48 | Arama kutusu yüksekliği |
| `checkIcon` | 32 | Hakkımızda onay ikonu dairesi |
| `stepIcon` / `stepIconGlyph` | 52 / 26 | Adım kartı ikon karosu / ikonu |
| `timelineDot` / `timelineDotCore` | 16 / 6 | Zaman çizelgesi noktası / kırmızı çekirdeği |
| `timelineLine` / `timelineGutter` | 2 / 34 | Zaman çizelgesi çizgisi / kartların sol girintisi |
| `timelineLift` | 2 | Zaman çizelgesi kartının üzerine gelince yükselmesi |
| `socialTile` / `socialTileIcon` | 84 / 28 | Sosyal medya karosu en fazla kenarı / ikonu |
| `socialTileIconFactor` | 0.34 | Karoda ikonun kenara oranı (20–28 arası) |
| `avatar` / `avatarBorder` / `avatarOrbitInset` | 88 / 4 / 11 | Uzay görünümü üye avatarı, beyaz kenarlığı, kesikli halkanın uzaklığı |
| `memberBandHeight` | 76 | Üye kartı üst gradyan şeridi |
| `memberCardBasis` / `memberCardMaxWidth` | 176 / 260 | Üye kartının esnek temel / en fazla genişliği |
| `memberCardBasisMobile` | 160 | Mobilde (640 px altı) üye kartının esnek temel genişliği |
| `galleryRowFactorMobile` / `galleryRowMinMobile` / `galleryRowMaxMobile` | 0.30 / 120 / 170 | Mobilde mozaik satır yüksekliği (ekran genişliğinin oranı, sınırlar) |
| `galleryRowFactor` / `galleryRowMin` / `galleryRowMax` | 0.18 / 150 / 230 | Tablet ve üstünde mozaik satır yüksekliği |
| `tileActionSize` | 36 | Galeri karosundaki büyütme ikonu dairesi |
| `imageHoverScale` / `thumbHoverScale` | 1.05 / 1.07 | Üzerine gelince görsel yakınlaşması |
| `projectCardMinWidth` | 300 | Proje kartlarının ızgarada en az genişliği |
| `headerPlate` / `headerPlateSmall` / `headerPlateMobile` | 56 / 44 / 48 | Üst bar logo dairesi: başta / kaydırınca / mobilde |
| `footerPlate` | 64 | Alt bilgi logo ve üniversite dairesi |

## Yazı — `context.tf.text.*` (`TfTypography`)

Yazı tipi Inter (gömülü). Ağırlıklar: 400, 500, 600.

| Token | Boyut / satır | Ağırlık | Kullanım |
|---|---|---|---|
| `headline` | 36 / 44 (mobil 30 / 38) | 600 | Bölüm başlığı |
| `title` | 20 / 28 | 600 | Kart başlığı, marka adı |
| `bodyLarge` | 18 / 28 | 400 | Giriş metni |
| `body` | 16 / 26 | 400 | Gövde |
| `bodySmall` | 14 / 22 | 400 | İkincil metin |
| `label` | 14 / 20 | 600 | Buton, menü linki |
| `eyebrow` | 13 / 18, harf aralığı 2.6 | 600 | Bölüm üst etiketi (büyük harf) |
| `caption` | 12 / 16 | 500 | Küçük not, koyu bant etiketi |
| `heroDisplay` | 76 / 79 (tablet 56 / 58, mobil 40 / 42), harf aralığı −0.025 em | 600 | Hero ana başlığı (uzay) |
| `sectionTitle` | 40 / 46 (mobil ve tablet 30 / 35), −0.02 em | 600 | Bölüm başlığı (uzay, `TfSectionFrame` tone) |
| `statNumber` | 56 / 56 (tablet 44, mobil 36), −0.02 em | 600 | Hero istatistik rakamı |
| `dateDisplay` | 72 / 65 (mobil ve tablet 56 / 50), −0.03 em | 600 | Öne çıkan etkinlik gün rakamı |
| `panelTitle` | 30 / 36 (mobil 24 / 29) | 600 | Katılım paneli başlığı |
| `featureTitle` | 26 / 34 (mobil 22 / 29) | 600 | Öne çıkan etkinlik başlığı |
| `heroLead` | 20 / 32 (mobil ve tablet 17 / 27) | 400 | Hero alt metni |
| `lead` | 19 / 31 (mobil ve tablet 17 / 28) | 400 | Hakkımızda giriş paragrafı |
| `titleSmall` | 18 / 26 | 600 | Üye adı, marka adı |
| `bodyMedium` | 15 / 24 | 400 | Liste maddesi, kart açıklaması |
| `labelLarge` | 15 / 20 | 600 | Büyük buton yazısı |
| `eyebrowNumber` | 13 / 18, harf aralığı 1.04 | 600 | Bölüm numarası ("01") |
| `overline` | 12 / 16, harf aralığı 1.68 | 600 | Küçük büyük harfli etiket: istatistik, tarih, rozet, alt bilgi başlığı |
| `avatarInitials` | 26 / 32, harf aralığı 0.52 | 600 | Avatar baş harfleri |

Referans sitede ana başlık 700 ağırlığındadır; Inter Bold dosyası eklenene kadar 600 kullanılır
(`decisions.md` → Açık konular).

## Gölge — `TfShadows.*`

| Token | Değer | Kullanım |
|---|---|---|
| `soft` | `0 20 45 -20`, renk `shadow` | Açık zemindeki kart (adım kartı) üzerine gelince, yumuşak kart gölgesi |
| `header` | `0 4 16 -8`, renk `shadow` | Kaydırınca yapışkan üst bar |
| `buttonPrimary` / `buttonAccent` | `0 12 32 -14`, `primary` %95 / `accent` %90 | Birincil buton ışıması / üzerine gelince (`TfButton(glow: true)`) |
| `bandCardHover` | `0 0 0 1` `primary` %60 + `0 24 60 -24` `primary` %80 | Koyu bant kartı (proje) üzerine gelince |
| `tileHover` | `0 0 0 1` `primary` %95 + `0 20 50 -20` `primary` %85 | Galeri karosu üzerine gelince / odakta |
| `timelineHover` | `0 20 50 -30`, `primary` %90 | Zaman çizelgesi kartı üzerine gelince |
| `socialTileHover` | `0 16 40 -14`, `primary` %95 | Sosyal karo üzerine gelince |
| `featureCard` | `0 40 80 -40`, `primary` %95 | Öne çıkan etkinlik kartı |
| `listCard` / `joinPanel` | `0 30 60 -30`, `deep` %60 / %70 | Onay listesi kartı / katılım paneli |
| `memberCardHover` | `0 20 45 -20`, `deep` %40 | Üye kartı üzerine gelince |
| `stepIcon` | `0 10 24 -10`, `primary` %85 | Adım ikonu karosu |
| `avatar` | `0 10 24 -10`, `deep` %60 | Üye avatarı |
| `orbitCore` | `0 0 0 10` beyaz %6, `0 0 0 22` beyaz %3, `0 30 80 -10` `deep` %90, `0 0 110` `primary` %65 | Hero yörüngesindeki beyaz logo dairesi |
| `halo(renk)` | `0 0 0 haloWidth`, verilen renk | Nokta halesi (`accentHalo`, `primaryHalo`, `successHalo`) |

Açık zemindeki kartın (adım kartı) üzerine gelme gölgesi `soft`'tur.

## Süsleme — `TfDecor.*` (`lib/product/theme/tf_decor.dart`)

Yıldız, yörünge, ızgara, nokta deseni ve ufuk ışıması yalnız süslemedir: `IgnorePointer`, `ExcludeSemantics`,
`RepaintBoundary` içinde `CustomPaint` (`TfDecorLayer`), rastgelelik yok, bulanıklık filtresi yok (D-33). Süslemeler
durağandır; istisnalar açıkça istenir (D-52). Hareketli bant kendi `TfSpaceBackdrop` saatiyle sarılır (`TfSectionFrame(motion: …)`;
katılım paneli ve alt bilgi doğrudan `TfSpaceBackdrop(motion: TfSpaceMotion.twinkle)`); `TfStarField(animated: true)`,
`TfOrbitRings.hero(animated: true)` ve `TfShootingStar` saati `CustomPainter(repaint: …)` ile dinler (bant başına tek `Ticker`,
yalnız süsleme katmanı yeniden çizilir). İki kip vardır (`TfSpaceMotion`):

- `full` (yalnız hero, `TfSectionPattern.heroStars`): yıldızlar göz kırpar ve kayar, hero'ya özel ek katman (`starsHeroExtra`)
  çizilir, yörüngede gezegenler döner, kayan yıldız geçer.
- `twinkle` (Projeler, Sosyal medya, katılım paneli, alt bilgi): seyrek yıldızlar yalnız yerinde göz kırpar; kayma, yörünge ve
  kayan yıldız yoktur, halkalar ve ışık lekesi durağandır.

Kartlar (etkinlik, üye, Hakkımızda listesi) ve diğer bantlar (Galeri, Etkinlikler) durağandır. Hareket azaltma açıkken,
`TickerMode` kapalıyken, sekme arka plandayken ve bant ekranda değilken o bandın saati durur; hareket azaltmada durağan görüntü
çizilir (hero dahil bugünkü görüntü; ek katman yalnız harekette). Önceden yıldızı olmayan Projeler bandı ve alt bilgide yıldızlar
yalnız saat çalışırken çizilir (`TfStarField(motionOnly: true)`, `TfSectionFrame(patternMotionOnly: true)`); hareket azaltmada
bu iki bant yıldızsızdır. Görünürlük kaydırmada ve çizilen her karenin sonunda yeniden ölçülür: üstteki içerik kaydırmadan
uzayıp kısalınca da bant durur ya da başlar.
Renkleri paletin saydam tonlarıdır ve yalnız süsleme widget'larında kullanılır.

| Token | Değer | Kullanım |
|---|---|---|
| `ringOnDark` / `ringOnDarkStrong` / `ringOnDarkDashed` | beyaz %8 / %14 / %20 | Koyu zemindeki halkalar (`TfOrbitTone.faint / line / dashed`) |
| `ringOnLight` / `ringOnLightDashed` | `primary` %12 / %40 | Açık zemindeki halkalar |
| `orbitAccent` | `accent` %38 | Hero yörüngesindeki eğik elips |
| `orbitGlow` | `primary` %60 → saydam (.66) | Hero yörünge merkezi ışıması |
| `glowSpot` | `primary` %28 → saydam (.65) | Bölüm köşesindeki ışık lekesi (`TfGlowSpot`) |
| `gridLine` / `gridCell` | beyaz %4 / 56 | Izgara deseni (`TfGridPattern`), maske merkezi (50 %, 35 %), opak .2 → saydam .75 |
| `dotOnLight` / `dotSpacing` / `dotRadius` | `primary` %22 / 20 / 1.2 | Açık zemin nokta deseni (`TfDotPattern`) |
| `horizonFill` / `horizonCore` / `horizonGlow` / `horizonRim` | `brandDark` %55 / `primary` %42 / `primary` %55 / beyaz %22 | Hero ufuk yayı (`TfHorizonGlow`) |
| `horizonDiameter` / `horizonRise` / `horizonGlowExtent` | 2400 / 150 / 90 | Ufuk yayı çapı, tepesinin alttan yüksekliği, ışıma yayılımı |
| `starsBase` / `starsAccent` | 260 px karo, 7 yıldız, kayma 5 px/sn / 410 px karo, 5 yıldız (biri kırmızı), %80, kayma 10 px/sn | Yıldız katmanları (`TfStarField`); kayma (`TfStarLayer.drift`) yalnız tam hareketli hero'da |
| `starsHeroExtra` | 300 px karo, 6 küçük yıldız, %90, kayma 7 px/sn | Yalnız hero'nun hareketli yıldız alanında (`TfStarDensity.hero`, `full` kip) ek katman: hero'da yaklaşık %50 daha çok yıldız; durağan çizimlere ve diğer yoğunluklara girmez |
| `starsSparseOpacity` / `starsBandOpacity` | 0.45 / 0.7 | Seyrek / şerit yıldız yoğunluğu |
| `dashLength` / `dashGap` | 6 / 5 | Kesikli halka ve çizgilerin çizgi / boşluk uzunluğu (tek kural `dashPath`; `TfDashedLine`, `TfDashedBorder`, kesikli `TfOrbitRings`) |
| `stepConnectorInsetFactor` | 0.06 | Hakkımızda adım dizisi kesikli çizgisinin iki yandan girintisi (kutu genişliğine oran) |
| `star` / `starAccent` | beyaz / `accent` | Yıldız noktaları |
| `planetAccent` / `planetStar` / `planetPrimary` (+ `…Glow`, `…GlowEnd`, `planetHaloColor`) | `accent` / beyaz / `primary`; ışıma %80 → saydam, hale `accent` %20 | Yörünge gezegenleri |
| `planetHalo` / `planetBorder` / `planetGlowRadius` | 4 / 2 / 18 | Gezegen halesi, beyaz kenarlığı, ışıma yarıçapı |
| `orbitGlowEnd` / `orbitGlowFadeStop` / `orbitGlowFactor` | `primary` saydam / .66 / .84 | Hero yörünge ışımasının bitiş rengi, kaybolma durağı, kutuya oranı |
| `glowSpotFadeStop` | .65 | `TfGlowSpot` kaybolma durağı |
| `maskSolid` / `maskClear` / `gridMaskCenter` / `gridMaskSolidStop` / `gridMaskFadeStop` | siyah / saydam / (0, −0.3) / .2 / .75 | Izgara deseninin kenara doğru kaybolma maskesi |
| `horizonCoreFactor` / `horizonGlowShift` | .25 / 30 | Ufuk yayı çekirdeğinin oranı, ışımanın kayması |
| `seedStepX` / `seedStepY` | 97 / 61 | Yıldız deseni tohumuna göre karo kaydırma adımı |
| `heroRings` / `heroPlanets` | 4 halka (biri kesikli, biri −18° eğik kırmızı elips) / 3 gezegen (dönüş 0.05 / −0.075 / 0.11 rad/sn, `TfOrbitPlanet.angularSpeed`) | `TfOrbitRings.hero()`; dönüş yalnız hareketli hero'da |
| `starTwinkleDepth` | 0.6 | Göz kırpma derinliği: parlaklık yıldızın opaklığının %40'ına iner, yeniden %100'e çıkar |
| `twinklePhaseStep` | 0.618034 | Göz kırpma evresi ve kayan yıldız başlangıcı için adım (altın oran kesri; rastgelelik yok) |
| `shootingStarStartArea` | (0.08, 0.06) → (0.62, 0.4) | Kayan yıldızın başlangıç bölgesi (alana oran) |
| `shootingStarAngle` / `shootingStarTravel` / `shootingStarLength` / `shootingStarWidth` | 0.42 rad / 260 / 120 / 1.4 | Kayan yıldızın yönü (soldan sağa iner), yolu, kuyruğu, kalınlığı |
| `shootingStarOpacity` / `shootingStarTail` | 0.85 / beyaz %0 | Kayan yıldızın en parlak opaklığı (baş `star`) ve kuyruk ucu |

Süsleme yerleşimleri (`TfDecorPlacement`, `placement.positioned(child)` ile `Stack` içine): `heroArc`, `aboutRing`,
`aboutDots`, `teamDots`, `listCardRing`, `projectsGlow`, `projectsRing`, `featureRingOuter`, `featureRingInner`,
`galleryRing`, `joinRingOuter`, `joinRingInner`, `socialsRingOuter`, `socialsRingInner` (değerler `tf_decor.dart`'tadır; sözleşme o dosya ve bu tablodur, D-51).

## Hareket — `TfMotion.*`

| Token | Değer | Kullanım |
|---|---|---|
| `fast` | 150 ms | Üzerine gelme, renk geçişi |
| `base` | 300 ms | Üst bar küçülmesi, çekmece |
| `slow` | 600 ms | Kartların aşağıdan belirmesi |
| `scroll` | 500 ms | Menüden bölüme kaydırma |
| `standard` | `easeOutCubic` | Varsayılan eğri |
| `emphasized` | `easeInOutCubic` | Kaydırma |
| `starTwinkle` | 6 sn | Yıldızların göz kırpma döngüsü (hero ve koyu bantlar, D-52) |
| `shootingStarInterval` / `shootingStarDuration` | 4 sn / 900 ms | Hero'da kayan yıldız aralığı (döngü sonunda bir kez) ve görünme süresi |
| `spaceMaxFrameStep` | 100 ms | Uzay saatinin bir karede en fazla ilerlemesi (aradan sonra sıçrama yok) |

## Kırılma noktaları — `TfBreakpoints.*`

| Token | Değer |
|---|---|
| `tablet` | 640 |
| `tabletLarge` | 768 |
| `desktop` | 1024 |
