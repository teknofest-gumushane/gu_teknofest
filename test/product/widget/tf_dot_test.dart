import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_dot.dart';

import '../../helpers/pump_app.dart';

void main() {
  const colors = TfColors.light;

  BoxDecoration outer(WidgetTester tester) =>
      tester
              .widget<Container>(
                find
                    .descendant(
                      of: find.byType(TfDot),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

  group('TfDot', () {
    testWidgets('dolu nokta: çap, renk, hale; ekran okuyucudan gizli', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(
          Center(
            child: TfDot(
              size: TfSizes.pillDot,
              color: colors.accent,
              halo: colors.accentHalo,
            ),
          ),
        );

        expect(
          tester.getSize(find.byType(TfDot)),
          const Size.square(TfSizes.pillDot),
        );
        final decoration = outer(tester);
        expect(decoration.shape, BoxShape.circle);
        expect(decoration.color, colors.accent);
        expect(decoration.boxShadow, TfShadows.halo(colors.accentHalo));
        expect(decoration.border, isNull);
        expect(
          find.descendant(
            of: find.byType(TfDot),
            matching: find.byType(ExcludeSemantics),
          ),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('halka nokta: içi boş, kenar renk ve kalınlığı; hale yok', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfDot(
            size: TfSizes.pillDot,
            ring: colors.accent,
            ringWidth: TfSizes.accentBarThickness,
          ),
        ),
      );

      final decoration = outer(tester);
      expect(decoration.color, isNull);
      expect(decoration.boxShadow, isNull);
      final border = decoration.border! as Border;
      expect(border.top.color, colors.accent);
      expect(border.top.width, TfSizes.accentBarThickness);
    });

    testWidgets('çekirdekli nokta: ortada coreSize çaplı ikinci nokta', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfDot(
            size: TfSizes.timelineDot,
            color: colors.bandDeep,
            ring: colors.primary,
            ringWidth: TfSizes.timelineLine,
            halo: colors.primaryHalo,
            coreColor: colors.accent,
            coreSize: TfSizes.timelineDotCore,
          ),
        ),
      );

      final containers = find.descendant(
        of: find.byType(TfDot),
        matching: find.byType(Container),
      );
      expect(containers, findsNWidgets(2));
      final core = tester.widget<Container>(containers.last);
      expect((core.decoration! as BoxDecoration).color, colors.accent);
      expect(
        tester.getSize(containers.last),
        const Size.square(TfSizes.timelineDotCore),
      );
    });
  });
}
