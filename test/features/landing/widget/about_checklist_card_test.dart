import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/widget/about_checklist_card.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  const items = [
    'TEKNOFEST yarışmalarını takip ediyoruz.',
    'Proje takımlarında buluşmayı destekliyoruz.',
    'Atölyeler düzenliyoruz.',
  ];

  Widget buildCard() => const SingleChildScrollView(
    child: AboutChecklistCard(items: items),
  );

  group('AboutChecklistCard', () {
    testWidgets('her madde ve önünde bir onay ikonu görünür', (tester) async {
      await tester.pumpApp(buildCard());

      for (final item in items) {
        expect(find.text(item), findsOneWidget);
      }
      final icons = tester.widgetList<TfIcon>(find.byType(TfIcon)).toList();
      expect(icons, hasLength(items.length));
      for (final icon in icons) {
        expect(icon.icon, TfIcons.check);
        expect(icon.semanticLabel, isNull);
      }
    });

    testWidgets('koyu gradyan zemin, gölge ve yuvarlak köşe', (tester) async {
      await tester.pumpApp(buildCard());

      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(AboutChecklistCard),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = box.decoration as BoxDecoration;
      expect(decoration.gradient, TfGradients.listCard);
      expect(decoration.boxShadow, TfShadows.listCard);
      expect(decoration.borderRadius, TfRadius.xlAll);
    });

    testWidgets('seyrek yıldızlar ve köşe halkası süs olarak çizilir', (
      tester,
    ) async {
      await tester.pumpApp(buildCard());

      final stars = tester.widget<TfStarField>(find.byType(TfStarField));
      expect(stars.density, TfStarDensity.sparse);
      expect(find.byType(TfOrbitRings), findsOneWidget);
    });

    testWidgets('onay dairesi checkIcon ölçüsünde', (tester) async {
      await tester.pumpApp(buildCard());

      final disc = find.ancestor(
        of: find.byType(TfIcon).first,
        matching: find.byType(Container),
      );
      expect(
        tester.getSize(disc.first),
        const Size.square(TfSizes.checkIcon),
      );
    });

    testWidgets('maddeler arasında çizgi; ilk maddenin üstünde yok', (
      tester,
    ) async {
      await tester.pumpApp(buildCard());

      final first = tester.getRect(find.text(items[0]));
      final second = tester.getRect(find.text(items[1]));
      expect(second.top, greaterThan(first.bottom));

      final rows = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(AboutChecklistCard),
              matching: find.byType(Container),
            ),
          )
          .where((c) => c.padding != null)
          .toList();
      expect(rows, hasLength(items.length));
      expect(rows.first.decoration, isNull);
      for (final row in rows.skip(1)) {
        expect(row.decoration, isA<BoxDecoration>());
      }
    });

    for (final size in TfTestSizes.all) {
      testWidgets('$size genişliğinde taşma yok', (tester) async {
        await tester.pumpApp(buildCard(), size: size);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
