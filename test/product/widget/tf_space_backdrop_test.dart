import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:gu_teknofest/product/widget/tf_shooting_star.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

double _seconds(Duration duration) =>
    duration.inMicroseconds / Duration.microsecondsPerSecond;

void main() {
  const area = Size(1440, 900);
  final twinkle = _seconds(TfMotion.starTwinkle);
  final interval = _seconds(TfMotion.shootingStarInterval);
  final streakDuration = _seconds(TfMotion.shootingStarDuration);

  group('TfStarFieldPainter · hareket', () {
    test('sıfır anında görünen yıldızlar durağan çizimin konumlarındadır', () {
      final painter = TfStarFieldPainter(density: TfStarDensity.dense, seed: 3);
      final still = painter.starsFor(area).map((s) => s.center).toSet();
      final moving = painter.starsAt(area, 0).map((s) => s.center).toSet();

      // Hareketli liste kenarlarda yarıçap kadar taşan yıldızları da içerir.
      expect(moving.containsAll(still), isTrue);
      expect(
        moving
            .difference(still)
            .every(
              (c) => c.dx < 0 || c.dx > area.width,
            ),
        isTrue,
      );
    });

    test('göz kırpma: parlaklık zamanla değişir, yıldızların evresi farklı', () {
      final painter = TfStarFieldPainter(
        density: TfStarDensity.sparse,
        seed: 0,
      );
      const layer = TfDecor.starsBase;
      (int, int) key(Offset c) => ((c.dx * 10).round(), (c.dy * 10).round());

      // Durağan opaklıklar, sıfır anındaki konuma göre.
      final still = {
        for (final s in painter.starsFor(area)) key(s.center): s.color.a,
      };

      // [t] anında her yıldızın parlaklığının durağan opaklığa oranı
      // (kayma geri alınarak eşleştirilir).
      Map<(int, int), double> ratios(double t) {
        final shift = (t * layer.drift) % layer.tile;
        return {
          for (final s in painter.starsAt(area, t))
            if (still[key(s.center - Offset(shift, 0))] case final base?)
              key(s.center - Offset(shift, 0)): s.color.a / base,
        };
      }

      final start = ratios(0);
      final half = ratios(twinkle / 2);
      final full = ratios(twinkle);
      expect(start.length, greaterThan(still.length ~/ 2));

      var changed = 0;
      for (final MapEntry(:key, :value) in start.entries) {
        final later = half[key];
        if (later != null && (later - value).abs() > 0.01) changed++;
        // Bir döngü sonra parlaklık aynıdır.
        final again = full[key];
        if (again != null) {
          expect(again, moreOrLessEquals(value, epsilon: 1e-6));
        }
      }
      expect(changed, greaterThan(start.length ~/ 2));

      // Her yıldızın kendi evresi var: aynı anda farklı oranlar.
      expect(
        start.values.map((r) => (r * 100).round()).toSet().length,
        greaterThan(3),
      );

      // Parlaklık durağan opaklığı aşmaz, (1 - derinlik) katının altına inmez.
      const floor = 1 - TfDecor.starTwinkleDepth;
      for (final t in [0.0, twinkle / 4, twinkle / 3, twinkle * 0.8]) {
        for (final ratio in ratios(t).values) {
          expect(ratio, lessThanOrEqualTo(1 + 1e-6));
          expect(ratio, greaterThanOrEqualTo(floor - 1e-6));
        }
      }
    });

    test('kayma: katmanlar farklı hızda; karo kenarı kadar kayınca desen '
        'aynı, sarma anında sıçrama yok', () {
      expect(TfDecor.starsBase.drift, greaterThan(0));
      expect(TfDecor.starsAccent.drift, isNot(TfDecor.starsBase.drift));

      final painter = TfStarFieldPainter(
        density: TfStarDensity.sparse,
        seed: 4,
      );
      const layer = TfDecor.starsBase;
      final period = layer.tile / layer.drift;

      Set<(int, int)> positions(double t) => painter
          .starsAt(area, t)
          .map((s) => ((s.center.dx * 10).round(), (s.center.dy * 10).round()))
          .toSet();

      // Bir tam karo kayma sonra konumlar başlangıçla aynı.
      expect(positions(period), positions(0));
      expect(positions(period * 2 + 3), positions(3));

      // Sarmanın hemen öncesi ve sonrası: her yıldızın bir önceki karede
      // kayma mesafesi kadar yakınında bir karşılığı vardır.
      const dt = 0.05;
      final before = painter.starsAt(area, period - dt / 2);
      final after = painter.starsAt(area, period + dt / 2);
      final maxStep = layer.drift * dt + 1e-6;
      for (final star in after) {
        if (star.center.dx < maxStep + star.radius) continue; // soldan giren
        final nearest = before
            .map((b) => (b.center - star.center).distance)
            .reduce(math.min);
        expect(nearest, lessThanOrEqualTo(maxStep), reason: '${star.center}');
      }
      // Yıldızlar sağa kayar.
      final moved =
          painter.starsAt(area, 1).first.center.dx -
          painter.starsAt(area, 0).first.center.dx;
      expect(moved, moreOrLessEquals(layer.drift, epsilon: 1e-6));
    });

    test('sarma anında parlaklık da sıçramaz (her iki katman)', () {
      for (final (density, layer) in [
        (TfStarDensity.sparse, TfDecor.starsBase),
        (TfStarDensity.dense, TfDecor.starsAccent),
      ]) {
        final painter = TfStarFieldPainter(density: density, seed: 4);
        final period = layer.tile / layer.drift;
        for (final wrap in [1, 3]) {
          const dt = 0.002;
          final before = painter.starsAt(area, period * wrap - dt / 2);
          final after = painter.starsAt(area, period * wrap + dt / 2);
          final maxStep = TfDecor.starsAccent.drift * dt + 1e-6;
          var matched = 0;
          for (final star in after) {
            if (star.center.dx < maxStep + star.radius) continue;
            final twin = before.reduce(
              (a, b) =>
                  (a.center - star.center).distance <=
                      (b.center - star.center).distance
                  ? a
                  : b,
            );
            expect(
              (twin.center - star.center).distance,
              lessThanOrEqualTo(maxStep),
            );
            expect(
              star.color.a,
              moreOrLessEquals(twin.color.a, epsilon: 1e-3),
              reason: '$density, sarma $wrap, ${star.center}',
            );
            matched++;
          }
          expect(matched, greaterThan(0));
        }
      }
    });

    test('saat değişince yeniden çizer; saat yoksa durağan ressamdır', () {
      final clock = ValueNotifier<double>(0);
      addTearDown(clock.dispose);
      final moving = TfStarFieldPainter(
        density: TfStarDensity.dense,
        seed: 0,
        clock: clock,
      );
      final still = TfStarFieldPainter(density: TfStarDensity.dense, seed: 0);

      var repaints = 0;
      moving.addListener(() => repaints++);
      clock.value = 1;
      expect(repaints, 1);
      expect(still.clock, isNull);
      expect(moving.shouldRepaint(still), isTrue);
    });
  });

  group('TfOrbitPainter · hareket', () {
    test('sıfır anında gezegenler durağan konumda; zamanla kendi halkası '
        'üzerinde döner', () {
      const size = Size(480, 480);
      for (final planet in TfDecor.heroPlanets) {
        final still = Offset(size.width * planet.x, size.height * planet.y);
        expect(
          TfOrbitPainter.planetCenterAt(size, planet, 0),
          offsetMoreOrLessEquals(still),
        );
        expect(planet.angularSpeed, isNot(0));

        final center = size.center(Offset.zero);
        final radius = (still - center).distance;
        for (final t in [1.0, 10.0, 60.0]) {
          final moved = TfOrbitPainter.planetCenterAt(size, planet, t);
          expect(
            (moved - center).distance,
            moreOrLessEquals(radius, epsilon: 1e-6),
          );
          expect((moved - still).distance, greaterThan(0));
        }
        // Yarım tur sonra merkezin karşı tarafında.
        final half = TfOrbitPainter.planetCenterAt(
          size,
          planet,
          math.pi / planet.angularSpeed.abs(),
        );
        expect(half, offsetMoreOrLessEquals(center * 2 - still));
      }
    });

    test('gezegenlerin hızları farklı', () {
      final speeds = TfDecor.heroPlanets.map((p) => p.angularSpeed).toSet();
      expect(speeds, hasLength(TfDecor.heroPlanets.length));
    });
  });

  group('TfShootingStarPainter', () {
    test('yalnız döngünün sonunda görünür, başka zaman yok', () {
      final start = interval - streakDuration;

      expect(TfShootingStarPainter.streakAt(area, 0), isNull);
      expect(TfShootingStarPainter.streakAt(area, start - 0.01), isNull);
      expect(TfShootingStarPainter.streakAt(area, interval + 0.01), isNull);

      final mid = TfShootingStarPainter.streakAt(
        area,
        start + streakDuration / 2,
      );
      expect(mid, isNotNull);
      expect(
        mid!.opacity,
        moreOrLessEquals(TfDecor.shootingStarOpacity, epsilon: 1e-6),
      );
      // Çapraz: baş kuyruğun sağında ve altında; kuyruk uzunluğu sınırlı.
      expect(mid.head.dx, greaterThan(mid.tail.dx));
      expect(mid.head.dy, greaterThan(mid.tail.dy));
      expect(
        (mid.head - mid.tail).distance,
        lessThanOrEqualTo(TfDecor.shootingStarLength + 1e-6),
      );
      // Başlangıç bölgesi alanın içinde.
      expect((Offset.zero & area).contains(mid.tail), isTrue);

      // Sonraki döngüde başka yerden geçer.
      final next = TfShootingStarPainter.streakAt(
        area,
        interval + start + streakDuration / 2,
      );
      expect(next, isNotNull);
      expect(next!.head, isNot(mid.head));
    });
  });

  group('TfSpaceBackdrop', () {
    // Saati ve yeniden kurulma sayısını yakalayan çocuk.
    Widget probe(
      List<ValueListenable<double>?> clocks,
      List<int> builds, {
      double height = 400,
    }) => SizedBox(
      height: height,
      child: Stack(
        children: [
          const Positioned.fill(child: TfStarField(animated: true)),
          const Positioned.fill(child: TfStarField(seed: 9)),
          const Positioned.fill(child: TfShootingStar()),
          Builder(
            builder: (context) {
              builds[0]++;
              clocks.add(TfSpaceBackdrop.clockOf(context));
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );

    Finder starPaint(int index) => find.descendant(
      of: find.byType(TfStarField).at(index),
      matching: find.byType(CustomPaint),
    );

    TfStarFieldPainter painterOf(WidgetTester tester, {required int index}) =>
        tester
                .widgetList<CustomPaint>(
                  find.descendant(
                    of: find.byType(TfStarField).at(index),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .first
                .painter!
            as TfStarFieldPainter;

    testWidgets('saat ilerler, yalnız süsleme yeniden çizilir; çocuk her '
        'karede yeniden kurulmaz', (tester) async {
      allowSpaceMotion();
      final clocks = <ValueListenable<double>?>[];
      final builds = [0];
      await tester.pumpApp(
        TfSpaceBackdrop(child: probe(clocks, builds)),
        settle: false,
      );

      final clock = clocks.last!;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(clock.value, greaterThan(0.3));
      expect(builds.single, 1);
      expect(tester.binding.hasScheduledFrame, isTrue);
      // Hareketli yıldız alanı saati dinler; düz yıldız alanı durağan kalır.
      expect(painterOf(tester, index: 0).clock, same(clock));
      expect(painterOf(tester, index: 1).clock, isNull);
      // Her yıldız alanı kendi çizim katmanındadır; yalnız hareketli olan
      // motora "her karede değişir" ipucu verir.
      for (final index in [0, 1]) {
        expect(
          find.descendant(
            of: find.byType(TfStarField).at(index),
            matching: find.byType(RepaintBoundary),
          ),
          findsOneWidget,
        );
        expect(
          find.ancestor(
            of: starPaint(index),
            matching: find.descendant(
              of: find.byType(TfStarField).at(index),
              matching: find.byType(RepaintBoundary),
            ),
          ),
          findsOneWidget,
        );
      }
      expect(tester.widget<CustomPaint>(starPaint(0)).willChange, isTrue);
      expect(tester.widget<CustomPaint>(starPaint(1)).willChange, isFalse);
    });

    testWidgets('bir karede en fazla spaceMaxFrameStep ilerler', (
      tester,
    ) async {
      allowSpaceMotion();
      final clocks = <ValueListenable<double>?>[];
      await tester.pumpApp(
        TfSpaceBackdrop(child: probe(clocks, [0])),
        settle: false,
      );
      await tester.pump();
      final before = clocks.last!.value;

      await tester.pump(const Duration(seconds: 5));

      expect(
        clocks.last!.value - before,
        lessThanOrEqualTo(_seconds(TfMotion.spaceMaxFrameStep) + 1e-9),
      );
    });

    testWidgets('hareket azaltma açıkken saat yok, durağan çizilir ve '
        'pumpAndSettle biter', (tester) async {
      allowSpaceMotion();
      final clocks = <ValueListenable<double>?>[];
      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: TfSpaceBackdrop(child: probe(clocks, [0])),
          ),
        ),
      );

      expect(clocks.last, isNull);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(painterOf(tester, index: 0).clock, isNull);
      expect(tester.widget<CustomPaint>(starPaint(0)).willChange, isFalse);
      // Kayan yıldız katmanı hiç kurulmaz.
      expect(
        find.descendant(
          of: find.byType(TfShootingStar),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
    });

    testWidgets('debugDisableMotion (test varsayılanı) hareketi kapatır', (
      tester,
    ) async {
      final clocks = <ValueListenable<double>?>[];
      await tester.pumpApp(TfSpaceBackdrop(child: probe(clocks, [0])));

      expect(clocks.last, isNull);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('TickerMode kapalıyken durur, açılınca sürer', (tester) async {
      allowSpaceMotion();
      final enabled = ValueNotifier<bool>(false);
      addTearDown(enabled.dispose);
      final clocks = <ValueListenable<double>?>[];
      await tester.pumpApp(
        ValueListenableBuilder<bool>(
          valueListenable: enabled,
          builder: (context, value, child) =>
              TickerMode(enabled: value, child: child!),
          child: TfSpaceBackdrop(child: probe(clocks, [0])),
        ),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(clocks.last!.value, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);

      enabled.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(clocks.last!.value, greaterThan(0));
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('ekrandan kaydırılınca durur, geri gelince sürer', (
      tester,
    ) async {
      allowSpaceMotion();
      final clocks = <ValueListenable<double>?>[];
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpApp(
        SingleChildScrollView(
          controller: controller,
          child: Column(
            children: [
              TfSpaceBackdrop(child: probe(clocks, [0])),
              const SizedBox(height: 3000),
            ],
          ),
        ),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(clocks.last!.value, greaterThan(0));

      controller.jumpTo(1500);
      await tester.pump();
      final frozen = clocks.last!.value;
      await tester.pump(const Duration(milliseconds: 50));

      expect(clocks.last!.value, frozen);
      expect(tester.binding.hasScheduledFrame, isFalse);

      // Hero'nun bir kısmı görünür olunca sürer.
      controller.jumpTo(200);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(clocks.last!.value, greaterThan(frozen));
    });

    testWidgets('ilk karede ekran dışındaysa hiç başlamaz', (tester) async {
      allowSpaceMotion();
      final clocks = <ValueListenable<double>?>[];
      await tester.pumpApp(
        SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 3000),
              TfSpaceBackdrop(child: probe(clocks, [0])),
            ],
          ),
        ),
        settle: false,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(clocks.last, isNotNull);
      expect(clocks.last!.value, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('ekran büyüyüp görünür olunca başlar', (tester) async {
      allowSpaceMotion();
      final clocks = <ValueListenable<double>?>[];
      await tester.pumpApp(
        SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 1000),
              TfSpaceBackdrop(child: probe(clocks, [0])),
            ],
          ),
        ),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(clocks.last!.value, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);

      // Ekran yüksekliği 768'den 1600'e: bant (1000–1400) görünür olur.
      tester.view.physicalSize = Size(TfTestSizes.desktop.width, 1600);
      addTearDown(tester.view.reset);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));

      expect(clocks.last!.value, greaterThan(0));
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('pencere odağı gidince (inactive) sürer: sayfa ekranda', (
      tester,
    ) async {
      allowSpaceMotion();
      final clocks = <ValueListenable<double>?>[];
      await tester.pumpApp(
        TfSpaceBackdrop(child: probe(clocks, [0])),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 50));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await tester.pump();
      final before = clocks.last!.value;
      await tester.pump(const Duration(milliseconds: 50));

      expect(clocks.last!.value, greaterThan(before));
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('uygulama arka plandayken (sekme gizli) durur', (
      tester,
    ) async {
      allowSpaceMotion();
      final clocks = <ValueListenable<double>?>[];
      await tester.pumpApp(
        TfSpaceBackdrop(child: probe(clocks, [0])),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 50));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await tester.pump();
      final frozen = clocks.last!.value;
      expect(tester.binding.hasScheduledFrame, isFalse);
      // Zaman geçse de saat donuk kalır.
      await tester.pump(const Duration(milliseconds: 200));
      expect(clocks.last!.value, frozen);

      tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(clocks.last!.value, greaterThan(frozen));
    });
  });

  group('TfShootingStar', () {
    testWidgets('saat varken hareketli katman kurar ve döngü sonunda çizgi '
        'görünür', (tester) async {
      allowSpaceMotion();
      await tester.pumpApp(
        const TfSpaceBackdrop(
          child: SizedBox(height: 400, child: TfShootingStar()),
        ),
        settle: false,
      );

      final paintFinder = find.descendant(
        of: find.byType(TfShootingStar),
        matching: find.byType(CustomPaint),
      );
      final paint = tester.widget<CustomPaint>(paintFinder);
      expect(paint.willChange, isTrue);
      final painter = paint.painter! as TfShootingStarPainter;
      final clock = painter.clock;
      expect(
        find.descendant(
          of: find.byType(TfShootingStar),
          matching: find.byType(RepaintBoundary),
        ),
        findsOneWidget,
      );

      // Çizginin ortasına kadar ilerlet (karede en fazla spaceMaxFrameStep).
      final target = interval - streakDuration / 2;
      for (var i = 0; i < 200 && clock.value < target; i++) {
        await tester.pump(TfMotion.spaceMaxFrameStep);
      }
      expect(clock.value, greaterThanOrEqualTo(target));
      expect(clock.value, lessThan(interval));
      final size = tester.getSize(paintFinder);
      expect(TfShootingStarPainter.streakAt(size, clock.value), isNotNull);
    });
  });

  group('TfSectionFrame.bare · animated', () {
    testWidgets('animated: saat, hareketli yıldızlar ve kayan yıldız eklenir', (
      tester,
    ) async {
      allowSpaceMotion();
      await tester.pumpApp(
        const TfSectionFrame.bare(
          tone: TfSectionTone.dark,
          pattern: TfSectionPattern.stars,
          animated: true,
          child: SizedBox(height: 400),
        ),
        settle: false,
      );

      expect(find.byType(TfSpaceBackdrop), findsOneWidget);
      expect(find.byType(TfShootingStar), findsOneWidget);
      expect(
        tester.widget<TfStarField>(find.byType(TfStarField)).animated,
        isTrue,
      );
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('varsayılan çerçeve durağandır (hero dışı bantlar)', (
      tester,
    ) async {
      allowSpaceMotion();
      await tester.pumpApp(
        const TfSectionFrame.bare(
          tone: TfSectionTone.dark,
          pattern: TfSectionPattern.stars,
          child: SizedBox(height: 400),
        ),
        size: TfTestSizes.wide,
      );

      expect(find.byType(TfSpaceBackdrop), findsNothing);
      expect(find.byType(TfShootingStar), findsNothing);
      expect(
        tester.widget<TfStarField>(find.byType(TfStarField)).animated,
        isFalse,
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('TfOrbitRings.hero(animated: true) saat yoksa durağan', (
      tester,
    ) async {
      await tester.pumpApp(
        const Stack(
          children: [
            Positioned.fill(child: TfOrbitRings.hero(animated: true)),
          ],
        ),
      );

      final painter =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(TfOrbitRings),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as TfOrbitPainter;
      expect(painter.clock, isNull);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });
}
