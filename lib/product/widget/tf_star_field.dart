import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/widget/tf_decor_layer.dart';

/// [TfStarField] yoğunluğu.
enum TfStarDensity {
  /// İki katman (biri kırmızı yıldızlı): hero.
  dense,

  /// Tek katman, soluk: koyu kartlar, bantlar.
  sparse,

  /// Tek katman, orta: üye kartının üst şeridi.
  band,
}

/// Nokta yıldızlardan oluşan gece gökyüzü süslemesi.
///
/// Yıldızlar [TfDecor.starsBase] (ve yoğun kipte [TfDecor.starsAccent])
/// karolarının tekrarıdır; rastgelelik yoktur, aynı [seed] her zaman aynı
/// yerleşimi verir. [seed] karo başlangıcını kaydırır: yan yana bölümler aynı
/// deseni tekrarlamaz. Bulunduğu alanı doldurur (genelde `Positioned.fill`).
class TfStarField extends StatelessWidget {
  /// Yıldız alanı oluşturur.
  const TfStarField({
    this.density = TfStarDensity.dense,
    this.seed = 0,
    super.key,
  });

  /// Yoğunluk.
  final TfStarDensity density;

  /// Yerleşim tohumu (aynı tohum → aynı yerleşim).
  final int seed;

  @override
  Widget build(BuildContext context) => TfDecorLayer(
    painter: TfStarFieldPainter(density: density, seed: seed),
  );
}

/// [TfStarField] ressamı (testte ve başka süslemelerde doğrudan kullanılabilir).
class TfStarFieldPainter extends CustomPainter {
  /// Ressam oluşturur.
  TfStarFieldPainter({required this.density, required this.seed});

  /// Yoğunluk.
  final TfStarDensity density;

  /// Yerleşim tohumu.
  final int seed;

  /// Bu yoğunlukta çizilen katmanlar ve katman başına ek opaklık.
  List<(TfStarLayer, double)> get layers => switch (density) {
    TfStarDensity.dense => const [
      (TfDecor.starsBase, 1),
      (TfDecor.starsAccent, 1),
    ],
    TfStarDensity.sparse => const [
      (TfDecor.starsBase, TfDecor.starsSparseOpacity),
    ],
    TfStarDensity.band => const [
      (TfDecor.starsBase, TfDecor.starsBandOpacity),
    ],
  };

  /// [size] alanına düşen yıldızların merkezleri, yarıçapları ve renkleri.
  /// Çizim ve test aynı listeyi kullanır.
  List<({Offset center, double radius, Color color})> starsFor(Size size) {
    final stars = <({Offset center, double radius, Color color})>[];
    for (final (layer, extraOpacity) in layers) {
      final tile = layer.tile;
      final dx = (seed * TfDecor.seedStepX) % tile;
      final dy = (seed * TfDecor.seedStepY) % tile;
      for (var tx = -dx; tx < size.width; tx += tile) {
        for (var ty = -dy; ty < size.height; ty += tile) {
          for (final star in layer.stars) {
            final center = Offset(tx + star.x * tile, ty + star.y * tile);
            if (center.dx < 0 ||
                center.dy < 0 ||
                center.dx > size.width ||
                center.dy > size.height) {
              continue;
            }
            final base = star.accent ? TfDecor.starAccent : TfDecor.star;
            stars.add((
              center: center,
              radius: star.radius,
              color: base.withValues(
                alpha: star.alpha * layer.opacity * extraOpacity,
              ),
            ));
          }
        }
      }
    }
    return stars;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    for (final star in starsFor(size)) {
      paint.color = star.color;
      canvas.drawCircle(star.center, star.radius, paint);
    }
  }

  @override
  bool shouldRepaint(TfStarFieldPainter oldDelegate) =>
      oldDelegate.density != density || oldDelegate.seed != seed;
}
