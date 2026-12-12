import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/widget/tf_decor_layer.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';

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
///
/// Varsayılan olarak durağandır. [animated] açıksa ve üstte saati çalışan bir
/// [TfSpaceBackdrop] varsa (yalnız hero, D-52) yıldızlar göz kırpar ve
/// katmanlar farklı hızlarda yatay kayar; saat yoksa (hareket azaltma açık)
/// durağan görüntü çizilir.
class TfStarField extends StatelessWidget {
  /// Yıldız alanı oluşturur.
  const TfStarField({
    this.density = TfStarDensity.dense,
    this.seed = 0,
    this.animated = false,
    super.key,
  });

  /// Yoğunluk.
  final TfStarDensity density;

  /// Yerleşim tohumu (aynı tohum → aynı yerleşim).
  final int seed;

  /// [TfSpaceBackdrop] saatiyle hareket etsin mi (yalnız hero).
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final clock = animated ? TfSpaceBackdrop.clockOf(context) : null;
    return TfDecorLayer(
      willChange: clock != null,
      painter: TfStarFieldPainter(density: density, seed: seed, clock: clock),
    );
  }
}

/// Hareketli yıldız alanında bir yıldız: sıfır anındaki konumu, katman
/// opaklığı uygulanmış rengi ve göz kırpma evresi (0–1).
@immutable
final class _MovingStar {
  const _MovingStar({
    required this.x,
    required this.y,
    required this.radius,
    required this.color,
    required this.alpha,
    required this.phase,
  });

  final double x;
  final double y;
  final double radius;
  final Color color;
  final double alpha;
  final double phase;
}

/// [TfStarField] ressamı (testte ve başka süslemelerde doğrudan kullanılabilir).
///
/// [clock] verilirse (saniye) her değişiminde yeniden çizer (`repaint`) ve
/// yıldızları o ana göre çizer ([starsAt]); verilmezse durağandır
/// ([starsFor]).
class TfStarFieldPainter extends CustomPainter {
  /// Ressam oluşturur.
  TfStarFieldPainter({required this.density, required this.seed, this.clock})
    : super(repaint: clock);

  /// Yoğunluk.
  final TfStarDensity density;

  /// Yerleşim tohumu.
  final int seed;

  /// Hareket saati (saniye); `null` ise durağan.
  final ValueListenable<double>? clock;

  static final double _twinkleSeconds =
      TfMotion.starTwinkle.inMicroseconds / Duration.microsecondsPerSecond;

  // Hareketli çizimde yıldız listesi ölçü başına bir kez kurulur; karelerde
  // yalnız konum ve opaklık hesaplanır.
  Size? _cachedSize;
  List<(TfStarLayer, List<_MovingStar>)> _cachedLayers = const [];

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

  /// [seconds] anında [size] alanında görünen yıldızlar (hareketli çizim).
  /// Sıfır anında [starsFor]'un bütün yıldızları aynı konumdadır; ek olarak
  /// merkezi alanın hemen dışında kalıp yarıçapı kadar içeri taşan kenar
  /// yıldızları da çizilir (durağan çizim bunları atar). Her katman
  /// [TfStarLayer.drift] hızıyla sağa kayar ve karo kenarı kadar kayınca
  /// desen kendini tekrarlar: sarma anında ne konum ne parlaklık sıçrar
  /// (evre, sarma sayısına göre yan sütunun evresine kaydırılır). Her
  /// yıldızın parlaklığı kendi evresiyle [TfMotion.starTwinkle] döngüsünde
  /// [TfDecor.starTwinkleDepth] kadar azalıp artar. Çizim ve test aynı hesabı
  /// kullanır.
  List<({Offset center, double radius, Color color})> starsAt(
    Size size,
    double seconds,
  ) {
    final stars = <({Offset center, double radius, Color color})>[];
    _visitMoving(size, seconds, (center, radius, color) {
      stars.add((center: center, radius: radius, color: color));
    });
    return stars;
  }

  void _visitMoving(
    Size size,
    double seconds,
    void Function(Offset center, double radius, Color color) visit,
  ) {
    if (_cachedSize != size) {
      _cachedLayers = _movingLayersFor(size);
      _cachedSize = size;
    }
    final cycle = seconds / _twinkleSeconds;
    for (final (layer, stars) in _cachedLayers) {
      final travelled = seconds * layer.drift;
      final shift = travelled % layer.tile;
      // Karo kenarı kadar kayınca her konumu soldaki sütunun yıldızı devralır;
      // evre de sütun sütun kaydırılır ki devralan yıldız aynı parlaklıkta
      // olsun (sütun c, k sarmada = sütun c + 1, k + 1 sarmada).
      final wraps = (travelled / layer.tile).floor();
      final wrapPhase =
          (-wraps * TfDecor.seedStepX * TfDecor.twinklePhaseStep) % 1;
      for (final star in stars) {
        final x = star.x + shift;
        if (x < -star.radius || x > size.width + star.radius) continue;
        final phase = star.phase + wrapPhase;
        final wave = (1 - math.cos((cycle + phase) * math.pi * 2)) / 2;
        final twinkle = 1 - TfDecor.starTwinkleDepth * wave;
        visit(
          Offset(x, star.y),
          star.radius,
          star.color.withValues(alpha: star.alpha * twinkle),
        );
      }
    }
  }

  /// Hareketli çizimin yıldızları: kayma boyunca alanı kaplamak için solda
  /// iki, sağda bir karo fazladan kurulur. Evre karo ve yıldız sırasından
  /// türetilir (rastgelelik yok, ölçü değişince de aynı kalır).
  List<(TfStarLayer, List<_MovingStar>)> _movingLayersFor(Size size) {
    final result = <(TfStarLayer, List<_MovingStar>)>[];
    for (final (layer, extraOpacity) in layers) {
      final tile = layer.tile;
      final dx = (seed * TfDecor.seedStepX) % tile;
      final dy = (seed * TfDecor.seedStepY) % tile;
      final stars = <_MovingStar>[];
      var column = 0;
      for (var tx = -dx - tile * 2; tx < size.width + tile; tx += tile) {
        var row = 0;
        for (var ty = -dy; ty < size.height; ty += tile) {
          for (final (index, star) in layer.stars.indexed) {
            final y = ty + star.y * tile;
            if (y >= 0 && y <= size.height) {
              final step =
                  index + column * TfDecor.seedStepX + row * TfDecor.seedStepY;
              stars.add(
                _MovingStar(
                  x: tx + star.x * tile,
                  y: y,
                  radius: star.radius,
                  color: star.accent ? TfDecor.starAccent : TfDecor.star,
                  alpha: star.alpha * layer.opacity * extraOpacity,
                  phase: (step * TfDecor.twinklePhaseStep) % 1,
                ),
              );
            }
          }
          row++;
        }
        column++;
      }
      result.add((layer, stars));
    }
    return result;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    final clock = this.clock;
    if (clock == null) {
      for (final star in starsFor(size)) {
        paint.color = star.color;
        canvas.drawCircle(star.center, star.radius, paint);
      }
      return;
    }
    _visitMoving(size, clock.value, (center, radius, color) {
      paint.color = color;
      canvas.drawCircle(center, radius, paint);
    });
  }

  @override
  bool shouldRepaint(TfStarFieldPainter oldDelegate) =>
      oldDelegate.density != density ||
      oldDelegate.seed != seed ||
      oldDelegate.clock != clock;
}
