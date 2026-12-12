import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_decor_layer.dart';

/// Hero'nun altında ufukta parlayan büyük "gezegen" yayı (önizleme
/// `.horizon`): tepesi alttan [TfDecor.horizonRise] yukarıda, çapı
/// [TfDecor.horizonDiameter] olan bir daire; üstünde mavi ışıma, tepesinde
/// parlak mavi, ince açık kenar çizgisi. Bulanıklık filtresi yoktur (D-33);
/// ışıma radyal gradyandır. Hero'nun tamamını doldurur (`Positioned.fill`).
class TfHorizonGlow extends StatelessWidget {
  /// Ufuk ışıması oluşturur.
  const TfHorizonGlow({super.key});

  @override
  Widget build(BuildContext context) =>
      TfDecorLayer(painter: TfHorizonPainter());
}

/// [TfHorizonGlow] ressamı.
class TfHorizonPainter extends CustomPainter {
  /// Yayın merkezi ve yarıçapı ([size] alanında).
  static ({Offset center, double radius}) arcOf(Size size) {
    const radius = TfDecor.horizonDiameter / 2;
    return (
      center: Offset(
        size.width / 2,
        size.height - TfDecor.horizonRise + radius,
      ),
      radius: radius,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    const radius = TfDecor.horizonDiameter / 2;
    const outer = radius + TfDecor.horizonGlowExtent;
    const coreRadius = TfDecor.horizonDiameter * TfDecor.horizonCoreFactor;
    final center = arcOf(size).center;
    final glowCenter = center.translate(0, -TfDecor.horizonGlowShift);
    final top = center.translate(0, -radius);

    // 1. Yayın üstündeki mavi ışıma. 2. Gövde. 3. Tepedeki parlak mavi
    // (gövdeye kırpılır). 4. İnce kenar çizgisi.
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [
          TfDecor.horizonGlow,
          TfDecor.horizonGlow,
          TfDecor.orbitGlowEnd,
        ],
        stops: [0, radius / outer, 1],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: outer));
    final core = Paint()
      ..shader = const RadialGradient(
        colors: [TfDecor.horizonCore, TfDecor.orbitGlowEnd],
      ).createShader(Rect.fromCircle(center: top, radius: coreRadius));
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = TfSizes.borderThin
      ..color = TfDecor.horizonRim
      ..isAntiAlias = true;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawCircle(glowCenter, outer, glow)
      ..drawCircle(center, radius, Paint()..color = TfDecor.horizonFill)
      ..save()
      ..clipPath(
        Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      )
      ..drawCircle(top, coreRadius, core)
      ..restore()
      ..drawCircle(center, radius, rim)
      ..restore();
  }

  @override
  bool shouldRepaint(TfHorizonPainter oldDelegate) => false;
}

/// Bölüm köşesindeki yumuşak mavi ışık lekesi (önizleme `.glow-deco`).
/// Yerleşimi `TfDecor.projectsGlow` ile verilir.
class TfGlowSpot extends StatelessWidget {
  /// Işık lekesi oluşturur.
  const TfGlowSpot({super.key});

  @override
  Widget build(BuildContext context) => TfDecorLayer(painter: TfGlowPainter());
}

/// [TfGlowSpot] ressamı.
class TfGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          colors: [TfDecor.glowSpot, TfDecor.orbitGlowEnd],
          stops: [0, TfDecor.glowSpotFadeStop],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(TfGlowPainter oldDelegate) => false;
}
