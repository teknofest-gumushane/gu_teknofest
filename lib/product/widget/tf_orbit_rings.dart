import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_dashed.dart';
import 'package:gu_teknofest/product/widget/tf_decor_layer.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';

/// Yörünge süslemesi: daireler, eğik elipsler ve isteğe bağlı küçük
/// gezegenler. Bulunduğu kutuyu doldurur; halka ölçüleri kutuya oranladır.
///
/// - [TfOrbitRings.hero]: hero'daki logo yörüngesi (dört halka, üç gezegen,
///   arkada mavi ışıma). Logo dairesi ayrıca ortaya konur
///   ([TfSizes.orbitCoreFactor]).
/// - [TfOrbitRings.ring]: bölüm köşelerindeki tek halka; yerleşim
///   `TfDecor.*Ring` ([TfDecorPlacement]) ile verilir.
///
/// [onLight] açık zeminde halkaları `primary` tonlarıyla çizer.
///
/// Varsayılan olarak durağandır. [animated] açıksa ve üstte saati çalışan,
/// tam hareketli ([TfSpaceMotion.full]) bir [TfSpaceBackdrop] varsa (yalnız
/// hero, D-52) gezegenler kendi halkaları
/// üzerinde [TfOrbitPlanet.angularSpeed] hızıyla döner; sıfır anı durağan
/// görüntüdür. Hareketliyken ışıma ve halkalar durağan bir katmanda, yalnız
/// gezegenler saati dinleyen ayrı bir katmanda çizilir. Yalnız göz kırpma
/// kipinde ([TfSpaceMotion.twinkle], koyu bantlar) halkalar durağandır.
class TfOrbitRings extends StatelessWidget {
  /// Serbest yörünge kompozisyonu.
  const TfOrbitRings({
    required this.rings,
    this.planets = const [],
    this.glow = false,
    this.onLight = false,
    this.animated = false,
    super.key,
  });

  /// Hero logo yörüngesi.
  const TfOrbitRings.hero({this.animated = false, super.key})
    : rings = TfDecor.heroRings,
      planets = TfDecor.heroPlanets,
      glow = true,
      onLight = false;

  /// Tek halka; [dashed] ise kesikli. [tone] verilmezse düz halkada
  /// [TfOrbitTone.faint], kesikli halkada [TfOrbitTone.dashed].
  TfOrbitRings.ring({
    bool dashed = false,
    TfOrbitTone? tone,
    this.onLight = false,
    super.key,
  }) : rings = [
         TfOrbitRing(
           dashed: dashed,
           tone: tone ?? (dashed ? TfOrbitTone.dashed : TfOrbitTone.faint),
         ),
       ],
       planets = const [],
       glow = false,
       animated = false;

  /// Halkalar.
  final List<TfOrbitRing> rings;

  /// Gezegenler.
  final List<TfOrbitPlanet> planets;

  /// Merkezin arkasında mavi ışıma.
  final bool glow;

  /// Açık zemin tonları.
  final bool onLight;

  /// [TfSpaceBackdrop] saatiyle gezegenler dönsün mü (yalnız hero).
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final clock = animated ? TfSpaceBackdrop.fullMotionClockOf(context) : null;
    if (clock == null) {
      return TfDecorLayer(
        painter: TfOrbitPainter(
          rings: rings,
          planets: planets,
          glow: glow,
          onLight: onLight,
        ),
      );
    }
    // Hareketliyken yalnız gezegenler her karede çizilir: ışıma ve halkalar
    // (kesikli halka dahil) saati dinlemeyen ayrı, önbellekli katmandadır.
    return Stack(
      fit: StackFit.expand,
      children: [
        TfDecorLayer(
          painter: TfOrbitPainter(
            rings: rings,
            planets: const [],
            glow: glow,
            onLight: onLight,
          ),
        ),
        TfDecorLayer(
          willChange: true,
          painter: TfOrbitPainter(
            rings: const [],
            planets: planets,
            glow: false,
            onLight: onLight,
            clock: clock,
          ),
        ),
      ],
    );
  }
}

/// [TfOrbitRings] ressamı. [clock] verilirse (saniye) her değişiminde
/// yeniden çizer (`repaint`) ve gezegenleri o ana göre yerleştirir
/// ([planetCenterAt]).
class TfOrbitPainter extends CustomPainter {
  /// Ressam oluşturur.
  TfOrbitPainter({
    required this.rings,
    required this.planets,
    required this.glow,
    required this.onLight,
    this.clock,
  }) : super(repaint: clock);

  final List<TfOrbitRing> rings;
  final List<TfOrbitPlanet> planets;
  final bool glow;
  final bool onLight;

  /// Hareket saati (saniye); `null` ise durağan.
  final ValueListenable<double>? clock;

  /// [planet]'in [seconds] anında [size] kutusundaki merkezi: başlangıç
  /// konumu kutu merkezi etrafında `angularSpeed × seconds` kadar döndürülür
  /// (kutuya oranlı koordinatlarda; böylece gezegen kendi halkasından
  /// ayrılmaz). Sıfır anında durağan konumdur.
  static Offset planetCenterAt(
    Size size,
    TfOrbitPlanet planet,
    double seconds,
  ) {
    final angle = planet.angularSpeed * seconds;
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    final ox = planet.x - 0.5;
    final oy = planet.y - 0.5;
    return Offset(
      size.width * (0.5 + ox * cos - oy * sin),
      size.height * (0.5 + ox * sin + oy * cos),
    );
  }

  /// [tone]'un bu zemindeki rengi.
  Color colorOf(TfOrbitTone tone) => switch (tone) {
    TfOrbitTone.faint => onLight ? TfDecor.ringOnLight : TfDecor.ringOnDark,
    TfOrbitTone.line =>
      onLight ? TfDecor.ringOnLight : TfDecor.ringOnDarkStrong,
    TfOrbitTone.dashed =>
      onLight ? TfDecor.ringOnLightDashed : TfDecor.ringOnDarkDashed,
    TfOrbitTone.accent => TfDecor.orbitAccent,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    if (glow) _paintGlow(canvas, size, center);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = TfSizes.borderThin
      ..isAntiAlias = true;
    for (final ring in rings) {
      stroke.color = colorOf(ring.tone);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        // Çizgi kutunun içinde kalsın (CSS kenarlığı kutunun içindedir).
        width: size.width * ring.widthFactor - TfSizes.borderThin,
        height: size.height * ring.heightFactor - TfSizes.borderThin,
      );
      final path = Path()..addOval(rect);
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(ring.rotation)
        ..drawPath(ring.dashed ? dashPath(path) : path, stroke)
        ..restore();
    }
    final clock = this.clock;
    for (final planet in planets) {
      _paintPlanet(
        canvas,
        clock == null
            ? Offset(size.width * planet.x, size.height * planet.y)
            : planetCenterAt(size, planet, clock.value),
        planet,
      );
    }
  }

  void _paintGlow(Canvas canvas, Size size, Offset center) {
    final radius = size.shortestSide * TfDecor.orbitGlowFactor / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [TfDecor.orbitGlow, TfDecor.orbitGlowEnd],
        stops: [0, TfDecor.orbitGlowFadeStop],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  void _paintPlanet(Canvas canvas, Offset center, TfOrbitPlanet planet) {
    final radius = planet.diameter / 2;
    final paint = Paint()..isAntiAlias = true;
    switch (planet.kind) {
      case TfPlanetKind.accent:
        _paintSoftGlow(
          canvas,
          center,
          TfDecor.planetAccentGlow,
          TfDecor.planetAccentGlowEnd,
        );
        paint.color = TfDecor.planetHaloColor;
        canvas.drawCircle(center, radius + TfDecor.planetHalo, paint);
        paint.color = TfDecor.planetAccent;
        canvas.drawCircle(center, radius, paint);
      case TfPlanetKind.star:
        _paintSoftGlow(
          canvas,
          center,
          TfDecor.planetStarGlow,
          TfDecor.planetStarGlowEnd,
        );
        paint.color = TfDecor.planetStar;
        canvas.drawCircle(center, radius, paint);
      case TfPlanetKind.primary:
        paint.color = TfDecor.planetStar;
        canvas.drawCircle(center, radius, paint);
        paint.color = TfDecor.planetPrimary;
        canvas.drawCircle(center, radius - TfDecor.planetBorder, paint);
    }
  }

  void _paintSoftGlow(Canvas canvas, Offset center, Color color, Color end) {
    final rect = Rect.fromCircle(
      center: center,
      radius: TfDecor.planetGlowRadius,
    );
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, end],
      ).createShader(rect);
    canvas.drawCircle(center, TfDecor.planetGlowRadius, paint);
  }

  @override
  bool shouldRepaint(TfOrbitPainter oldDelegate) =>
      !listEquals(oldDelegate.rings, rings) ||
      !listEquals(oldDelegate.planets, planets) ||
      oldDelegate.glow != glow ||
      oldDelegate.onLight != onLight ||
      oldDelegate.clock != clock;
}
