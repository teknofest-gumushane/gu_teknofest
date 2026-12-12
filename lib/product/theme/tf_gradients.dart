import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';

/// Gradyanlar (`docs/token-map.md`).
abstract final class TfGradients {
  /// Hero arka planı: sol üstten sağ alta koyu lacivert → lacivert → parlak mavi
  /// (TEKNOFEST renk dili, #121).
  static final LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      TfColors.light.brandDark,
      TfColors.light.deep,
      TfColors.heroGlow,
    ],
  );
}
