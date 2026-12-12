import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/widget/tf_dashed.dart';
import 'package:gu_teknofest/product/widget/tf_decor_layer.dart';
import 'package:gu_teknofest/product/widget/tf_grid_pattern.dart';
import 'package:gu_teknofest/product/widget/tf_horizon_glow.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  const area = Size(1440, 900);

  group('TfStarFieldPainter', () {
    test('aynı tohum aynı yerleşimi, farklı tohum farklı yerleşimi verir', () {
      List<Offset> centers(int seed) => TfStarFieldPainter(
        density: TfStarDensity.dense,
        seed: seed,
      ).starsFor(area).map((star) => star.center).toList();

      expect(centers(1), centers(1));
      expect(centers(1), isNot(centers(2)));
    });

    test('yıldızların tamamı alanın içinde', () {
      final stars = TfStarFieldPainter(
        density: TfStarDensity.dense,
        seed: 5,
      ).starsFor(area);

      expect(stars, isNotEmpty);
      for (final star in stars) {
        expect((Offset.zero & area).contains(star.center), isTrue);
      }
    });

    test('yoğun kipte kırmızı yıldız var; seyrek kipte yok ve daha soluk', () {
      final dense = TfStarFieldPainter(
        density: TfStarDensity.dense,
        seed: 0,
      ).starsFor(area);
      final sparse = TfStarFieldPainter(
        density: TfStarDensity.sparse,
        seed: 0,
      ).starsFor(area);
      final band = TfStarFieldPainter(
        density: TfStarDensity.band,
        seed: 0,
      ).starsFor(area);

      bool isAccent(Color c) =>
          c.withValues(alpha: 1) == TfDecor.starAccent.withValues(alpha: 1);
      expect(dense.any((s) => isAccent(s.color)), isTrue);
      expect(sparse.any((s) => isAccent(s.color)), isFalse);
      expect(sparse.length, lessThan(dense.length));

      double maxAlpha(List<({Offset center, double radius, Color color})> l) =>
          l.map((s) => s.color.a).reduce((a, b) => a > b ? a : b);
      expect(maxAlpha(sparse), lessThan(maxAlpha(band)));
      expect(maxAlpha(band), lessThan(maxAlpha(dense)));
    });

    test('shouldRepaint yalnız yoğunluk ya da tohum değişince', () {
      final a = TfStarFieldPainter(density: TfStarDensity.dense, seed: 1);
      expect(
        a.shouldRepaint(
          TfStarFieldPainter(density: TfStarDensity.dense, seed: 1),
        ),
        isFalse,
      );
      expect(
        a.shouldRepaint(
          TfStarFieldPainter(density: TfStarDensity.sparse, seed: 1),
        ),
        isTrue,
      );
    });
  });

  group('TfOrbitPainter', () {
    test('tonlar zemine göre renge çevrilir', () {
      final dark = TfOrbitPainter(
        rings: const [TfOrbitRing()],
        planets: const [],
        glow: false,
        onLight: false,
      );
      final light = TfOrbitPainter(
        rings: const [TfOrbitRing()],
        planets: const [],
        glow: false,
        onLight: true,
      );

      expect(dark.colorOf(TfOrbitTone.faint), TfDecor.ringOnDark);
      expect(dark.colorOf(TfOrbitTone.line), TfDecor.ringOnDarkStrong);
      expect(dark.colorOf(TfOrbitTone.dashed), TfDecor.ringOnDarkDashed);
      expect(light.colorOf(TfOrbitTone.faint), TfDecor.ringOnLight);
      expect(light.colorOf(TfOrbitTone.dashed), TfDecor.ringOnLightDashed);
      expect(light.colorOf(TfOrbitTone.accent), TfDecor.orbitAccent);
    });

    test('ring(): kesikli halkanın varsayılan tonu dashed', () {
      final dashed = TfOrbitRings.ring(dashed: true);
      final solid = TfOrbitRings.ring();

      expect(dashed.rings.single.dashed, isTrue);
      expect(dashed.rings.single.tone, TfOrbitTone.dashed);
      expect(solid.rings.single.tone, TfOrbitTone.faint);
      expect(
        TfOrbitRings.ring(tone: TfOrbitTone.line).rings.single.tone,
        TfOrbitTone.line,
      );
    });

    test('eşit halka ve gezegenlerle yeniden çizmez; değişince çizer', () {
      TfOrbitPainter painter(TfOrbitRings rings) => TfOrbitPainter(
        rings: rings.rings,
        planets: rings.planets,
        glow: rings.glow,
        onLight: rings.onLight,
      );

      // Her build'de yeni liste kurulur; değer eşitliği gereksiz çizimi önler.
      final first = painter(TfOrbitRings.ring(dashed: true));
      final second = painter(TfOrbitRings.ring(dashed: true));
      expect(identical(first.rings, second.rings), isFalse);
      expect(second.shouldRepaint(first), isFalse);
      expect(painter(TfOrbitRings.ring()).shouldRepaint(first), isTrue);
      expect(
        const TfOrbitPlanet(x: 0, y: 0, diameter: 4, kind: TfPlanetKind.star),
        const TfOrbitPlanet(x: 0, y: 0, diameter: 4, kind: TfPlanetKind.star),
      );
    });

    test('hero(): dört halka, üç gezegen ve ışıma', () {
      const hero = TfOrbitRings.hero();

      expect(hero.rings, hasLength(4));
      expect(hero.planets, hasLength(3));
      expect(hero.glow, isTrue);
      expect(
        hero.rings.where((r) => r.tone == TfOrbitTone.accent),
        hasLength(1),
      );
    });
  });

  group('TfHorizonPainter', () {
    test('yayın tepesi alttan horizonRise yukarıda, yatayda ortada', () {
      final arc = TfHorizonPainter.arcOf(area);

      expect(arc.radius, TfDecor.horizonDiameter / 2);
      expect(arc.center.dx, area.width / 2);
      expect(arc.center.dy - arc.radius, area.height - TfDecor.horizonRise);
    });
  });

  group("süsleme widget'ları", () {
    final decorations = <String, Widget>{
      'TfStarField': const TfStarField(),
      'TfStarField seyrek': const TfStarField(
        density: TfStarDensity.sparse,
        seed: 2,
      ),
      'TfOrbitRings.hero': const TfOrbitRings.hero(),
      'TfOrbitRings.ring kesikli açık': TfOrbitRings.ring(
        dashed: true,
        onLight: true,
      ),
      'TfGridPattern': const TfGridPattern(),
      'TfDotPattern': const TfDotPattern(),
      'TfHorizonGlow': const TfHorizonGlow(),
      'TfGlowSpot': const TfGlowSpot(),
      'TfDashedLine': const TfDashedLine(top: 20, insetFactor: 0.06),
    };

    for (final MapEntry(key: name, value: decoration) in decorations.entries) {
      testWidgets('$name: dokunmayı geçirir, ekran okuyucudan gizli, ayrı '
          'katmanda; dört genişlikte hatasız çizilir', (tester) async {
        final handle = tester.ensureSemantics();
        try {
          var taps = 0;
          for (final size in TfTestSizes.all) {
            await tester.pumpApp(
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: Stack(children: [Positioned.fill(child: decoration)]),
              ),
              size: size,
            );
            expect(tester.takeException(), isNull, reason: '$size');
          }

          final layer = find.byType(TfDecorLayer);
          expect(layer, findsOneWidget);
          expect(
            find.descendant(of: layer, matching: find.byType(RepaintBoundary)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: layer, matching: find.byType(IgnorePointer)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: layer, matching: find.byType(ExcludeSemantics)),
            findsOneWidget,
          );
          expect(tester.getSize(layer), TfTestSizes.wide);

          await tester.tapAt(const Offset(100, 100));
          expect(taps, 1);
        } finally {
          handle.dispose();
        }
      });
    }

    testWidgets('sürekli animasyon yok: tek karede durulur', (tester) async {
      await tester.pumpApp(
        const Stack(
          children: [
            Positioned.fill(child: TfStarField()),
            Positioned.fill(child: TfOrbitRings.hero()),
            Positioned.fill(child: TfHorizonGlow()),
          ],
        ),
        settle: false,
      );

      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('TfDecorPlacement', () {
    testWidgets('kenar değerleriyle yerleşir; dikey ortalı yerleşim bölümden '
        'büyük olsa da ortalanır', (tester) async {
      const box = Size(600, 400);
      await tester.pumpApp(
        Center(
          child: SizedBox.fromSize(
            size: box,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                TfDecor.listCardRing.positioned(
                  const ColoredBox(
                    key: ValueKey('corner'),
                    color: Colors.transparent,
                  ),
                ),
                TfDecor.socialsRingOuter.positioned(
                  const ColoredBox(
                    key: ValueKey('centered'),
                    color: Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final origin = tester.getTopLeft(find.byType(Stack).first);
      final corner = tester.getRect(find.byKey(const ValueKey('corner')));
      expect(
        corner.size,
        Size(
          TfDecor.listCardRing.width,
          TfDecor.listCardRing.height,
        ),
      );
      expect(corner.top - origin.dy, TfDecor.listCardRing.top);
      expect(
        origin.dx + box.width - corner.right,
        TfDecor.listCardRing.right,
      );

      final centered = tester.getRect(find.byKey(const ValueKey('centered')));
      expect(centered.height, TfDecor.socialsRingOuter.height);
      expect(centered.center.dy, moreOrLessEquals(origin.dy + box.height / 2));
      expect(
        origin.dx + box.width - centered.right,
        TfDecor.socialsRingOuter.right,
      );
    });
  });
}
