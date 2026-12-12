# Asset notları

## `images/logo.png`

Resmi TEKNOFEST logosu (Havacılık, Uzay ve Teknoloji Festivali). Kullanıcının sağladığı 1920 px dosyadan
512 px'e küçültülmüştür; çizim değiştirilmemiş, yeniden çizilmemiştir. Tarayıcı ikonları
(`web/favicon.png`, `web/icons/*`) aynı dosyadan üretilmiştir.

TEKNOFEST adı ve logosu T3 Vakfı'nın tescilli markasıdır. Logonun bu sitede kullanım izni ve kurumsal
kimlik kuralları (boşluk, zemin, en küçük boyut) kulübün sorumluluğundadır; logoyu değiştirme, kırpma,
yeniden renklendirme.

Karar: `docs/decisions.md` D-24.

## `images/universite-logo.png` *(GEÇİCİ İÇERİK — güncellenecek)*

Proje sahibinin onayıyla (#21) gerçek üniversite logosu temin edilene kadar yerleştirilen **geçici** saydam PNG amblem (`256×256`, proje renk paletiyle yerel olarak üretilmiştir; herhangi bir üçüncü taraf ya da referans siteden alınmamıştır).

- **Kaynak / izin:** Proje içinde özgün geçici çizim (proje içi kullanım).
- **Güncelleme notu:** Gerçek Gümüşhane Üniversitesi kurumsal logosu (saydam PNG) ve kullanım izni geldiğinde bu dosya değiştirilip bu bölümdeki kaynak/izin satırı güncellenecektir (`lib/core/constants/app_constants.dart` → `AppAssets.universityLogo`).

## `images/kampus.jpg` *(GEÇİCİ İÇERİK — güncellenecek)*

Proje sahibinin onayıyla (#21) izinli gerçek kampüs fotoğrafı temin edilene kadar yerleştirilen **geçici** kampüs görseli (`1200×400` JPEG, uzun kenar ≤ 1600 px; proje renk paletiyle yerel olarak üretilmiştir; herhangi bir üçüncü taraf ya da referans siteden alınmamıştır).

- **Kaynak / izin:** Proje içinde özgün geçici çizim (proje içi kullanım).
- **Güncelleme notu:** Kulübe ait ya da kullanım izni alınmış gerçek kampüs fotoğrafı (uzun kenar ≤ 1600 px) geldiğinde bu dosya değiştirilip bu bölümdeki kaynak/izin satırı güncellenecektir (`lib/core/constants/app_constants.dart` → `AppAssets.campusImage`).

## `icons/*.svg`

Sosyal medya marka ikonları tek renkli (`24×24`) SVG olarak tutulur ve `TfIcon` ile boyanır. Referans siteden dosya alınmamıştır.

| Dosya | Kaynak | Sürüm | Lisans / Kullanım Koşulu |
|---|---|---|---|
| `icons/instagram.svg` | [Simple Icons](https://github.com/simple-icons/simple-icons/blob/16.39.0/icons/instagram.svg) | `16.39.0` | CC0 1.0 (marka hakları Meta'ya aittir) |
| `icons/whatsapp.svg` | [Simple Icons](https://github.com/simple-icons/simple-icons/blob/16.39.0/icons/whatsapp.svg) | `16.39.0` | CC0 1.0 (marka hakları WhatsApp / Meta'ya aittir) |
| `icons/youtube.svg` | [Simple Icons](https://github.com/simple-icons/simple-icons/blob/16.39.0/icons/youtube.svg) | `16.39.0` | CC0 1.0 (marka hakları Google'a aittir) |
| `icons/linkedin.svg` | Simple Icons 13 ve önceki sürümlerindeki LinkedIn çizimi (sayılar iki haneye yuvarlanmış), proje sahibi onayıyla (#10, PR #44, #45). Marka kuralları: [LinkedIn Brand Guidelines](https://brand.linkedin.com/policies) | 2026-12 | LinkedIn marka kuralları: yalnızca LinkedIn Mavisi (`#0A66C2`), siyah (`#000000`) veya beyaz (`#FFFFFF`) olarak kullanılır; özel renklendirme yapılmaz. Sosyal medya ikon satırlarında beyaz `[in]` kullanımı izinlidir (`TfIconButton(filled: true)` ile `colors.onBrand` olarak çizilir). |
| `icons/nsosyal.svg` | NSosyal'ın resmi favicon'u ([nsosyal.com/assets/pwa/favicon.svg](https://nsosyal.com/assets/pwa/favicon.svg)), tek renge çevrildi | 2026-12 | Marka hakları NSosyal'a aittir. |

Karar: `docs/decisions.md` D-30.

## `mock/admin_accounts.json`

Yalnızca `ENV=mock` test hesapları; gerçek şifre içermez (`#58`). `ENV=emulator` ve `ENV=prod` ortamlarında kullanılmaz.

## `mock/club_info.json` (iletişim ve sosyal medya adresleri)

İletişim e-postası ve sosyal medya adresleri kodda sabit olarak tutulmaz; kulüp bilgisinde (`ClubInfoModel`, admin panelindeki **Ayarlar** ekranı; sahte kipte `assets/mock/club_info.json`) durur. Geçici `#21` değerleri bu dosyaya taşınmıştır; gerçek kulüp adresleri geldiğinde canlıda Ayarlar ekranından, sahte kipte bu dosyadan güncellenir.
