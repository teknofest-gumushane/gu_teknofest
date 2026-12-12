import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_shooting_star.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';

/// Koyu bantların "yalnız sakin göz kırpma" kuralını (D-52) denetler: [of]
/// altında [TfSpaceMotion.twinkle] kipinde tek bir [TfSpaceBackdrop] ve tek
/// bir hareketli yıldız alanı vardır; yıldız alanı saati dinler ama kaymaz
/// (`drift` kapalı), saat birkaç karede ilerler. Kayan yıldız çizilmez,
/// yörünge halkaları durağandır.
///
/// Hareket `allowSpaceMotion()` ile açılmış ve widget `settle: false` ile
/// çizilmiş olmalıdır.
Future<void> expectTwinkleOnly(WidgetTester tester, Finder of) async {
  Finder under(Type type) => find.descendant(
    of: of,
    matching: find.byType(type, skipOffstage: false),
    skipOffstage: false,
  );

  expect(under(TfSpaceBackdrop), findsOneWidget);
  expect(
    tester.widget<TfSpaceBackdrop>(under(TfSpaceBackdrop)).motion,
    TfSpaceMotion.twinkle,
  );
  expect(under(TfStarField), findsOneWidget);
  expect(tester.widget<TfStarField>(under(TfStarField)).animated, isTrue);

  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: under(TfStarField),
      matching: find.byType(CustomPaint, skipOffstage: false),
      skipOffstage: false,
    ),
  );
  final painter = paint.painter! as TfStarFieldPainter;
  final clock = painter.clock;
  expect(clock, isNotNull);
  expect(painter.drift, isFalse);
  expect(paint.willChange, isTrue);

  // Kayan yıldız yok; halkalar saat dinlemez.
  expect(
    find.descendant(
      of: under(TfShootingStar),
      matching: find.byType(CustomPaint, skipOffstage: false),
      skipOffstage: false,
    ),
    findsNothing,
  );
  for (final orbit in tester.widgetList<CustomPaint>(
    find.descendant(
      of: under(TfOrbitRings),
      matching: find.byType(CustomPaint, skipOffstage: false),
      skipOffstage: false,
    ),
  )) {
    expect((orbit.painter! as TfOrbitPainter).clock, isNull);
  }

  final before = clock!.value;
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
  expect(clock.value, greaterThan(before));
}

/// Hareket azaltma açıkken [of] altındaki yıldız alanı durağandır: saat yok,
/// durağan ressam (bugünkü görüntü), kare istenmez.
void expectStillStars(WidgetTester tester, Finder of) {
  final painters = tester
      .widgetList<CustomPaint>(
        find.descendant(
          of: find.descendant(
            of: of,
            matching: find.byType(TfStarField, skipOffstage: false),
            skipOffstage: false,
          ),
          matching: find.byType(CustomPaint, skipOffstage: false),
          skipOffstage: false,
        ),
      )
      .map((paint) => paint.painter! as TfStarFieldPainter);
  expect(painters, isNotEmpty);
  for (final painter in painters) {
    expect(painter.clock, isNull);
  }
  expect(tester.binding.hasScheduledFrame, isFalse);
}

/// Hareket azaltma açıkken [of] altındaki yalnız harekette çizilen yıldız
/// alanı (`TfStarField(motionOnly: true)`) hiçbir şey çizmez: bant #125'ten
/// önceki gibi yıldızsızdır, kare istenmez.
void expectNoStarsWithoutMotion(WidgetTester tester, Finder of) {
  final field = find.descendant(
    of: of,
    matching: find.byType(TfStarField, skipOffstage: false),
    skipOffstage: false,
  );
  expect(field, findsOneWidget);
  expect(tester.widget<TfStarField>(field).motionOnly, isTrue);
  expect(
    find.descendant(
      of: field,
      matching: find.byType(CustomPaint, skipOffstage: false),
      skipOffstage: false,
    ),
    findsNothing,
  );
  expect(tester.binding.hasScheduledFrame, isFalse);
}

/// Ekranı hareket azaltma tercihi açıkmış gibi çizer.
Widget reduceMotion(Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child,
  ),
);
