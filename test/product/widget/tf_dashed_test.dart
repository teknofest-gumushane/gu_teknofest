import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/widget/tf_dashed.dart';
import 'package:gu_teknofest/product/widget/tf_decor_layer.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  const colors = TfColors.light;

  group('dashPath', () {
    test('düz çizgiyi çizgi + boşluk adımlarıyla böler', () {
      const length = 100.0;
      final line = Path()
        ..moveTo(0, 0)
        ..lineTo(length, 0);
      final metrics = dashPath(line).computeMetrics().toList();
      const step = TfDecor.dashLength + TfDecor.dashGap;
      expect(metrics.length, (length / step).ceil());
      expect(metrics.first.length, closeTo(TfDecor.dashLength, 0.01));
      // Son parça yolun sonunu aşmaz.
      final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
      expect(total, lessThanOrEqualTo(length));
    });
  });

  group('TfDashedLine', () {
    test('ressam renk, konum ve girinti değişince yeniden çizer', () {
      const painter = TfDashedLinePainter(
        color: TfDecor.ringOnLightDashed,
        top: 10,
        insetFactor: 0.06,
      );
      expect(
        painter.shouldRepaint(
          const TfDashedLinePainter(
            color: TfDecor.ringOnLightDashed,
            top: 10,
            insetFactor: 0.06,
          ),
        ),
        isFalse,
      );
      expect(
        painter.shouldRepaint(
          const TfDashedLinePainter(
            color: TfDecor.ringOnLightDashed,
            top: 12,
            insetFactor: 0.06,
          ),
        ),
        isTrue,
      );
    });

    testWidgets(
      'açık zeminde ringOnLightDashed, koyu zeminde ringOnDarkDashed',
      (
        tester,
      ) async {
        TfDashedLinePainter painterOf() =>
            tester.widget<TfDecorLayer>(find.byType(TfDecorLayer)).painter
                as TfDashedLinePainter;

        await tester.pumpApp(
          const SizedBox(width: 400, height: 80, child: TfDashedLine(top: 20)),
        );
        expect(painterOf().color, TfDecor.ringOnLightDashed);
        expect(painterOf().top, 20);

        await tester.pumpApp(
          const SizedBox(
            width: 400,
            height: 80,
            child: TfDashedLine(top: 20, onLight: false),
          ),
        );
        expect(painterOf().color, TfDecor.ringOnDarkDashed);
      },
    );
  });

  group('TfDashedBorder', () {
    testWidgets('içeriği sarar; çerçeve süsleme katmanında, içerik okunur', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        for (final size in TfTestSizes.all) {
          await tester.pumpApp(
            Center(
              child: TfDashedBorder(
                color: colors.bandLineStrong,
                radius: TfRadius.card,
                child: const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Sonuç yok'),
                ),
              ),
            ),
            size: size,
          );
          expect(tester.takeException(), isNull, reason: '$size');
        }

        final layer = find.byType(TfDecorLayer);
        expect(layer, findsOneWidget);
        expect(
          tester.getSize(layer),
          tester.getSize(find.byType(TfDashedBorder)),
        );
        final painter =
            tester.widget<TfDecorLayer>(layer).painter as TfDashedBorderPainter;
        expect(painter.color, colors.bandLineStrong);
        expect(painter.radius, TfRadius.card);
        expect(find.bySemanticsLabel('Sonuç yok'), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    });
  });
}
