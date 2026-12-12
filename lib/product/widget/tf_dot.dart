import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';

/// Renkli yuvarlak durum / işaret noktası (rozet noktası, canlı noktası,
/// zaman çizelgesi noktası).
///
/// - [color]: dolgu; `null` ise içi boş (yalnız [ring]).
/// - [halo]: noktanın çevresinde [TfSizes.haloWidth] kalınlığında hale
///   (`TfShadows.halo`).
/// - [ring]: [ringWidth] kalınlığında kenar çizgisi.
/// - [coreColor]: ortada [coreSize] çaplı ikinci nokta (ör. zaman çizelgesi).
///
/// Nokta süslemedir; ekran okuyucudan gizlenir. Anlamı yanındaki metin taşır.
class TfDot extends StatelessWidget {
  /// Nokta oluşturur.
  const TfDot({
    required this.size,
    this.color,
    this.halo,
    this.ring,
    this.ringWidth = TfSizes.borderThin,
    this.coreColor,
    this.coreSize = 0,
    super.key,
  });

  /// Çap.
  final double size;

  /// Dolgu rengi; `null` ise saydam.
  final Color? color;

  /// Hale rengi; `null` ise hale yok.
  final Color? halo;

  /// Kenar rengi; `null` ise kenar yok.
  final Color? ring;

  /// Kenar kalınlığı.
  final double ringWidth;

  /// Ortadaki çekirdek noktanın rengi; `null` ise çekirdek yok.
  final Color? coreColor;

  /// Çekirdek noktanın çapı.
  final double coreSize;

  @override
  Widget build(BuildContext context) {
    final ring = this.ring;
    final halo = this.halo;
    final coreColor = this.coreColor;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: ring == null
              ? null
              : Border.all(color: ring, width: ringWidth),
          boxShadow: halo == null ? null : TfShadows.halo(halo),
        ),
        child: coreColor == null
            ? null
            : Container(
                width: coreSize,
                height: coreSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: coreColor,
                ),
              ),
      ),
    );
  }
}
