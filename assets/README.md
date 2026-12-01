# Asset notları

## `images/logo.png`

Resmi TEKNOFEST logosu (Havacılık, Uzay ve Teknoloji Festivali). Kullanıcının sağladığı 1920 px dosyadan
512 px'e küçültülmüştür; çizim değiştirilmemiş, yeniden çizilmemiştir. Tarayıcı ikonları
(`web/favicon.png`, `web/icons/*`) aynı dosyadan üretilmiştir.

TEKNOFEST adı ve logosu T3 Vakfı'nın tescilli markasıdır. Logonun bu sitede kullanım izni ve kurumsal
kimlik kuralları (boşluk, zemin, en küçük boyut) kulübün sorumluluğundadır; logoyu değiştirme, kırpma,
yeniden renklendirme.

Karar: `docs/decisions.md` D-24.

## `icons/*.svg`

Sosyal medya marka ikonları tek renkli (`24×24`) SVG olarak tutulur ve `TfIcon` ile boyanır. Referans siteden dosya alınmamıştır.

| Dosya | Kaynak | Sürüm | Lisans / Kullanım Koşulu |
|---|---|---|---|
| `icons/instagram.svg` | [Simple Icons](https://github.com/simple-icons/simple-icons/blob/16.39.0/icons/instagram.svg) | `16.39.0` | CC0 1.0 (marka hakları Meta'ya aittir) |
| `icons/whatsapp.svg` | [Simple Icons](https://github.com/simple-icons/simple-icons/blob/16.39.0/icons/whatsapp.svg) | `16.39.0` | CC0 1.0 (marka hakları WhatsApp / Meta'ya aittir) |
| `icons/youtube.svg` | [Simple Icons](https://github.com/simple-icons/simple-icons/blob/16.39.0/icons/youtube.svg) | `16.39.0` | CC0 1.0 (marka hakları Google'a aittir) |
| `icons/linkedin.svg` | Simple Icons 13 ve önceki sürümlerindeki LinkedIn çizimi (sayılar iki haneye yuvarlanmış), proje sahibi onayıyla (#10, PR #44, #45). Marka kuralları: [LinkedIn Brand Guidelines](https://brand.linkedin.com/policies) | 2026-12 | LinkedIn marka kuralları: yalnızca LinkedIn Mavisi (`#0A66C2`), siyah (`#000000`) veya beyaz (`#FFFFFF`) olarak kullanılır; özel renklendirme yapılmaz. Sosyal medya ikon satırlarında beyaz `[in]` kullanımı izinlidir (`TfIconButton(filled: true)` ile `colors.onBrand` olarak çizilir). |

Karar: `docs/decisions.md` D-30.
