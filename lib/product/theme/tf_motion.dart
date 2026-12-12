import 'package:flutter/animation.dart';

/// Süre ve eğriler (`docs/token-map.md`).
abstract final class TfMotion {
  /// Üzerine gelme, renk geçişi.
  static const Duration fast = Duration(milliseconds: 150);

  /// Üst bar küçülmesi, çekmece.
  static const Duration base = Duration(milliseconds: 300);

  /// Kartların aşağıdan belirmesi.
  static const Duration slow = Duration(milliseconds: 600);

  /// Menüden bölüme kaydırma.
  static const Duration scroll = Duration(milliseconds: 500);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeInOutCubic;

  // ------------------------------------- Hareketli uzay arka planı (D-52)

  /// Bir yıldızın göz kırpma döngüsü (parlaklık azalıp yeniden artar).
  static const Duration starTwinkle = Duration(seconds: 6);

  /// İki kayan yıldız arasındaki süre (döngünün sonunda bir kez geçer;
  /// yalnız hero).
  static const Duration shootingStarInterval = Duration(seconds: 4);

  /// Kayan yıldızın görünür kaldığı süre.
  static const Duration shootingStarDuration = Duration(milliseconds: 900);

  /// Uzay saatinin bir karede en fazla ilerleyeceği süre: sekme arka plandan
  /// dönünce ya da takılan bir kareden sonra yıldızlar sıçramaz.
  static const Duration spaceMaxFrameStep = Duration(milliseconds: 100);
}
