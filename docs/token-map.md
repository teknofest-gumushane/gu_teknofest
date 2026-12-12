# Token Eşlemesi

Arayüzdeki her renk, boşluk, ölçü ve süre bir token'dır; ekran koduna sayı ya da renk yazılmaz
(`CLAUDE.md` §6). Değerlerin kaynağı [`analiz.md`](analiz.md) §5'tir (renkler D-50: TEKNOFEST renk dili).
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
| `glassBorder` | `#FFFFFF` %30 | Bunların kenarlığı |
| `scrim` | `#090A18` %80 | Pencere ve çekmece arkası karartma |
| `shadow` | `#0E137A` %35 | Yumuşak gölge rengi |
| `danger` | `#DC2626` | Hata durumu |
| `success` | `#16A34A` | Başarı durumu |

Hero gradyanı: `TfGradients.hero` — sol üstten sağ alta `brandDark → deep → TfColors.heroGlow` (`#0721AC`, yalnız gradyanda).

## Boşluk — `TfSpacing.*`

| Token | Değer | | Token | Değer |
|---|---|---|---|---|
| `s2` | 2 | | `s24` | 24 |
| `s4` | 4 | | `s32` | 32 |
| `s8` | 8 | | `s40` | 40 |
| `s12` | 12 | | `s48` | 48 |
| `s16` | 16 | | `s64` | 64 |
| `s20` | 20 | | `s80` | 80 |
| | | | `s96` | 96 |

Hazır boşluk widget'ları: `TfGap.h8`, `TfGap.w16` gibi (`SizedBox` yerine).
Hazır iç boşluklar `TfInsets.*`: `all8` … `all32`, `button` (20 / 12), `navLink` (12 / 8), `drawerItem` (24 / 16), `tag` (12 / 4, düz etiket), `chip` (16 / 8, seçilebilir çip); parantezde yatay / dikey.
Sayfa kenar boşluğu: mobil `s16`, tablet `s24`, masaüstü `s32`. Bölüm dikey boşluğu: mobil `s80`, diğer `s96`.

## Köşe — `TfRadius.*`

| Token | Değer | Kullanım |
|---|---|---|
| `sm` | 8 | Küçük etiketler |
| `md` | 12 | Alanlar, küçük kartlar |
| `lg` | 16 | Kartlar |
| `xl` | 24 | Büyük kartlar, pencereler, görseller |
| `pill` | 999 | Butonlar, etiketler |

## Ölçü — `TfSizes.*`

| Token | Değer | Kullanım |
|---|---|---|
| `contentMaxWidth` | 1152 | İçerik en fazla genişliği |
| `proseMaxWidth` | 720 | Paragraf metin bloklarının en fazla genişliği |
| `heroStatsMaxWidth` | 720 | Hero istatistik kartının en fazla genişliği |
| `formMaxWidth` | 720 | Admin form içeriklerinin en fazla genişliği |
| `headerLogoLarge` | 72 | Üst bar logosu, sayfa başında |
| `headerLogoSmall` | 44 | Üst bar logosu, kaydırınca |
| `notFoundLogo` | 160 | Bulunamadı sayfasındaki logo |
| `logoPlateContentFactor` | 0.72 | Beyaz daire zeminli logoda görselin daireye oranı |
| `tapTarget` | 44 | En küçük dokunma alanı, ikon butonlar |
| `iconSm` / `iconMd` / `iconLg` / `iconXl` | 16 / 20 / 24 / 40 | İkon boyutları |
| `drawerWidth` | 320 | Çekmece menü genişliği |
| `adminSideNavWidth` | 256 | Masaüstü admin yan menü genişliği |
| `borderThin` | 1 | Kenarlık kalınlığı |
| `focusRing` | 2 | Odak çerçevesi kalınlığı |
| `cardLift` | 4 | Tıklanabilir kartın üzerine gelince yükselmesi |
| `revealOffset` | 20 | Belirme hareketinde (`TfReveal`) başlangıç dikey kayması |
| `stateMaxWidth` | 480 | Durum görünümlerinin (hata, yükleniyor, boş) en fazla genişliği |
| `dialogMaxWidth` | 560 | Açılır pencerelerin (`TfDialog`) en fazla genişliği |
| `viewerAspectRatio` | 16 / 9 | Görsel penceresindeki (`TfImageViewer`) görsel alanının en/boy oranı |
| `galleryAspectRatio` | 4 / 3 | Galeri bölümündeki görsel karolarının en/boy oranı |
| `cardImageAspectRatio` | 16 / 9 | Proje kartındaki görsel alanının en/boy oranı |
| `spinner` | 32 | Bekleme göstergesinin çapı |
| `spinnerStroke` | 3 | Bekleme göstergesinin çizgi kalınlığı |
| `buttonSpinner` | 16 | Buton içindeki bekleme göstergesinin çapı |
| `buttonSpinnerStroke` | 2 | Buton içindeki bekleme göstergesinin çizgi kalınlığı |
| `pastEventsMaxHeight` | 560 | Masaüstünde geçmiş etkinlikler listesinin en fazla yüksekliği |
| `footerLogo` | 56 | Alt bilgideki üniversite logosunun en fazla yüksekliği |
| `footerImageWidth` | 240 | Alt bilgideki kampüs görselinin en fazla genişliği |
| `memberAvatar` | 96 | Ekibimiz üye kartındaki avatar çapı |
| `adminThumbnail` | 96 | Admin galeri listesi satırındaki küçük görsel önizlemesinin genişliği |
| `authCardMaxWidth` | 440 | Yönetici giriş kartının en fazla genişliği |

## Yazı — `context.tf.text.*` (`TfTypography`)

Yazı tipi Inter (gömülü). Ağırlıklar: 400, 500, 600.

| Token | Boyut / satır | Ağırlık | Kullanım |
|---|---|---|---|
| `display` | 60 / 64 (tablet 48 / 52, mobil 36 / 40) | 600 | Ana başlık |
| `headline` | 36 / 44 (mobil 30 / 38) | 600 | Bölüm başlığı |
| `title` | 20 / 28 | 600 | Kart başlığı, marka adı |
| `bodyLarge` | 18 / 28 | 400 | Giriş metni |
| `body` | 16 / 26 | 400 | Gövde |
| `bodySmall` | 14 / 22 | 400 | İkincil metin |
| `label` | 14 / 20 | 600 | Buton, menü linki |
| `eyebrow` | 13 / 18, harf aralığı 2.6 | 600 | Bölüm üst etiketi (büyük harf) |
| `caption` | 12 / 16 | 500 | Küçük not |

Referans sitede ana başlık 700 ağırlığındadır; Inter Bold dosyası eklenene kadar 600 kullanılır
(`decisions.md` → Açık konular).

## Gölge — `TfShadows.*`

| Token | Değer |
|---|---|
| `soft` | `0 20 45 -20`, renk `shadow` |
| `header` | `0 4 16 -8`, renk `shadow` |

## Hareket — `TfMotion.*`

| Token | Değer | Kullanım |
|---|---|---|
| `fast` | 150 ms | Üzerine gelme, renk geçişi |
| `base` | 300 ms | Üst bar küçülmesi, çekmece |
| `slow` | 600 ms | Kartların aşağıdan belirmesi |
| `scroll` | 500 ms | Menüden bölüme kaydırma |
| `standard` | `easeOutCubic` | Varsayılan eğri |
| `emphasized` | `easeInOutCubic` | Kaydırma |

## Kırılma noktaları — `TfBreakpoints.*`

| Token | Değer |
|---|---|
| `tablet` | 640 |
| `tabletLarge` | 768 |
| `desktop` | 1024 |
