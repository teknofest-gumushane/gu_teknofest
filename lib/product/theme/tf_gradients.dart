import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';

/// Gradyanlar (`docs/token-map.md`).
///
/// CSS açıları yaklaşık [Alignment] çiftleriyle karşılanır: 135° sol üst →
/// sağ alt, 120° / 145° / 150° bu yönün biraz yatık / dik halleri.
abstract final class TfGradients {
  static const Color _transparentBrandDark = Color(0x000A0E2E);
  static const Color _transparentPrimary = Color(0x001D3FD1);
  static const Color _brandDark85 = Color(0xD90A0E2E);
  static const Color _brandDark90 = Color(0xE60A0E2E);

  /// Hero arka planı: sol üstten sağ alta koyu lacivert → lacivert → parlak mavi
  /// (TEKNOFEST renk dili, #121; uzay görünümü D-51: duraklar 0 / .55 / 1).
  static final LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      TfColors.light.brandDark,
      TfColors.light.deep,
      TfColors.heroGlow,
    ],
    stops: const [0, 0.55, 1],
  );

  /// Öne çıkan etkinlik kartı (145°): primary → deep → brandDark.
  static final LinearGradient featureCard = LinearGradient(
    begin: const Alignment(-0.57, -0.82),
    end: const Alignment(0.57, 0.82),
    colors: [
      TfColors.light.primary,
      TfColors.light.deep,
      TfColors.light.brandDark,
    ],
    stops: const [0, 0.58, 1],
  );

  /// Ekibe katılım paneli (120°): brandDark → deep → heroGlow.
  static final LinearGradient joinPanel = LinearGradient(
    begin: const Alignment(-0.87, -0.5),
    end: const Alignment(0.87, 0.5),
    colors: [
      TfColors.light.brandDark,
      TfColors.light.deep,
      TfColors.heroGlow,
    ],
    stops: const [0, 0.6, 1],
  );

  /// Üye kartının üst şeridi (135°): brandDark → deep → primary.
  static final LinearGradient memberBand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      TfColors.light.brandDark,
      TfColors.light.deep,
      TfColors.light.primary,
    ],
    stops: const [0, 0.55, 1],
  );

  /// Adım kartı ikonu ve üye avatarı (135°): primary → deep.
  static final LinearGradient stepIcon = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [TfColors.light.primary, TfColors.light.deep],
  );

  /// Hakkımızda onay listesi kartı (150°): deep → brandDark.
  static final LinearGradient listCard = LinearGradient(
    begin: const Alignment(-0.5, -0.87),
    end: const Alignment(0.5, 0.87),
    colors: [TfColors.light.deep, TfColors.light.brandDark],
    stops: const [0, 0.72],
  );

  /// Alt bilginin üstündeki ince ışık çizgisi (yatay): saydam → primary →
  /// accent → primary → saydam.
  static final LinearGradient footerLine = LinearGradient(
    colors: [
      _transparentPrimary,
      TfColors.light.primary,
      TfColors.light.accent,
      TfColors.light.primary,
      _transparentPrimary,
    ],
    stops: const [0, 0.3, 0.5, 0.7, 1],
  );

  /// Geçmiş etkinlik zaman çizelgesinin dikey çizgisi: primary → `bandLine`.
  static final LinearGradient timelineLine = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [TfColors.light.primary, TfColors.light.bandLine],
  );

  /// Proje kartı görselinin altını karartan gradyan (alttan yukarı).
  static const LinearGradient cardImageScrim = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [_brandDark85, _transparentBrandDark],
    stops: [0, 0.55],
  );

  /// Galeri karosunun başlık şeridi gradyanı (alttan yukarı).
  static const LinearGradient tileScrim = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [_brandDark90, _transparentBrandDark],
    stops: [0, 0.55],
  );
}
