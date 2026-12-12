import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/widget/about_step_card.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  const title = 'Takımını kur';
  const body = 'Proje fikrini paylaş.';

  Widget buildCard({double width = 280}) => Center(
    child: SizedBox(
      width: width,
      child: const AboutStepCard(
        icon: TfIcons.group,
        number: '01',
        title: title,
        body: body,
      ),
    ),
  );

  BoxDecoration decorationOf(WidgetTester tester) {
    final container = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(AboutStepCard),
        matching: find.byType(AnimatedContainer),
      ),
    );
    return container.decoration! as BoxDecoration;
  }

  double liftOf(WidgetTester tester) {
    final container = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(AboutStepCard),
        matching: find.byType(AnimatedContainer),
      ),
    );
    return container.transform!.getTranslation().y;
  }

  group('AboutStepCard', () {
    testWidgets('ikon, numara, başlık ve açıklama görünür', (tester) async {
      await tester.pumpApp(buildCard());

      expect(find.text('01'), findsOneWidget);
      expect(find.text(title), findsOneWidget);
      expect(find.text(body), findsOneWidget);
      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.icon, TfIcons.group);
      expect(icon.size, TfSizes.stepIconGlyph);
      expect(icon.semanticLabel, isNull);
    });

    testWidgets('varsayılan: açık kenarlık, gölge yok, yükselme yok', (
      tester,
    ) async {
      await tester.pumpApp(buildCard());

      final decoration = decorationOf(tester);
      final border = decoration.border! as Border;
      expect(border.top.color, TfColors.light.borderLight);
      expect(decoration.boxShadow, isEmpty);
      expect(liftOf(tester), 0);
    });

    testWidgets('üzerine gelince yükselir, kenarlık koyulaşır, gölge alır', (
      tester,
    ) async {
      await tester.pumpApp(buildCard());

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(AboutStepCard)));
      await tester.pumpAndSettle();

      final decoration = decorationOf(tester);
      final border = decoration.border! as Border;
      expect(border.top.color, TfColors.light.borderLightHover);
      expect(decoration.boxShadow, TfShadows.soft);
      expect(liftOf(tester), -TfSizes.cardLift);

      await gesture.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(liftOf(tester), 0);
      expect(decorationOf(tester).boxShadow, isEmpty);
    });

    testWidgets('hareket azaltılınca üzerine gelme geçişi anlıktır', (
      tester,
    ) async {
      await tester.pumpApp(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: buildCard(),
        ),
      );

      final container = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(AboutStepCard),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(container.duration, Duration.zero);
    });

    testWidgets('numara gizli, başlık header olarak bildirilir', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(buildCard());

        expect(find.bySemanticsLabel('01'), findsNothing);
        expect(
          tester.getSemantics(find.text(title)),
          matchesSemantics(label: title, isHeader: true),
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets("320 px'te dar kartta taşma yok", (tester) async {
      await tester.pumpApp(
        buildCard(width: 288),
        size: TfTestSizes.mobile,
      );
      expect(tester.takeException(), isNull);
    });
  });

  test('bağlantı çizgisi ikon karosu ortası hizasında', () {
    expect(AboutStepCard.connectorTop, TfSpacing.s24 + TfSizes.stepIcon / 2);
  });
}
