import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/widget/join_panel.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dot.dart';
import 'package:gu_teknofest/product/widget/tf_external_link.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/space_motion.dart';
import '../../../helpers/tf_test_sizes.dart';

const _email = 'iletisim@example.com';

Widget _host(JoinPanel panel) => Scaffold(
  body: SingleChildScrollView(
    child: Padding(padding: TfInsets.all16, child: panel),
  ),
);

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  group('JoinPanel', () {
    testWidgets(
      'başlık, açık durum, e-posta ve Ekibe Katıl (light, büyük, ok ikonlu)',
      (tester) async {
        var taps = 0;
        await tester.pumpApp(
          _host(
            JoinPanel(
              onJoin: () => taps++,
              email: _email,
              isApplicationOpen: true,
            ),
          ),
        );

        expect(find.text(l10n.teamJoinPanelTitle), findsOneWidget);
        expect(find.text(l10n.teamApplicationsOpen), findsOneWidget);
        expect(find.text(l10n.teamApplicationsClosed), findsNothing);

        final link = tester.widget<TfExternalLink>(find.byType(TfExternalLink));
        expect(link.label, _email);
        expect(link.onBrand, isTrue);
        expect(link.uri.scheme, 'mailto');

        final button = tester.widget<TfButton>(find.byType(TfButton));
        expect(button.label, l10n.teamJoin);
        expect(button.variant, TfButtonVariant.light);
        expect(button.size, TfButtonSize.large);
        expect(button.trailingIcon, TfIcons.arrowForward);

        await tester.tap(find.byType(TfButton));
        await tester.pumpAndSettle();
        expect(taps, 1);

        // Gradyan zemin, gölge, yıldızlar ve iki yörünge halkası.
        final surface = tester.widget<DecoratedBox>(
          find.byKey(const ValueKey('join-panel-surface')),
        );
        final decoration = surface.decoration as BoxDecoration;
        expect(decoration.gradient, TfGradients.joinPanel);
        expect(decoration.boxShadow, TfShadows.joinPanel);
        expect(find.byType(TfStarField), findsOneWidget);
        expect(find.byType(TfOrbitRings), findsNWidgets(2));
      },
    );

    testWidgets('başvurular kapalıyken "Kapalı" ve kırmızı nokta', (
      tester,
    ) async {
      await tester.pumpApp(
        _host(JoinPanel(onJoin: () {}, isApplicationOpen: false)),
      );

      expect(find.text(l10n.teamApplicationsClosed), findsOneWidget);
      final dot = tester.widget<TfDot>(
        find.byKey(const ValueKey('join-panel-status-dot')),
      );
      final colors = tester.element(find.byType(JoinPanel)).tf.colors;
      expect(dot.color, colors.accent);
      expect(dot.halo, colors.accentHalo);
    });

    testWidgets('durum bilinmiyorsa durum satırı, e-posta boşsa bağlantı yok', (
      tester,
    ) async {
      await tester.pumpApp(_host(JoinPanel(onJoin: () {}, email: '   ')));

      expect(find.byKey(const ValueKey('join-panel-status')), findsNothing);
      expect(find.byType(TfExternalLink), findsNothing);
      expect(find.byType(TfButton), findsOneWidget);
    });

    testWidgets(
      'ekran okuyucu: başlık header, buton etiketli; süslemeler gizli',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            _host(JoinPanel(onJoin: () {}, isApplicationOpen: true)),
          );

          expect(
            tester.getSemantics(find.text(l10n.teamJoinPanelTitle)),
            matchesSemantics(label: l10n.teamJoinPanelTitle, isHeader: true),
          );
          expect(
            tester.getSemantics(find.bySemanticsLabel(l10n.teamJoin)),
            isSemantics(
              label: l10n.teamJoin,
              isButton: true,
              hasTapAction: true,
            ),
          );
          // Yıldızlar, yörünge halkaları ve durum noktası süslemedir.
          for (final decoration in [
            find.byType(TfStarField),
            find.byType(TfOrbitRings),
            find.byType(TfDot),
          ]) {
            expect(
              find.descendant(
                of: decoration,
                matching: find.byType(ExcludeSemantics),
              ),
              findsWidgets,
            );
          }
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('Ekibe Katıl klavyeyle (Tab + Enter) çalışır', (tester) async {
      var taps = 0;
      await tester.pumpApp(_host(JoinPanel(onJoin: () => taps++)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('uzun e-posta ile taşma yok — $size', (tester) async {
        await tester.pumpApp(
          _host(
            JoinPanel(
              onJoin: () {},
              email: 'gumushane.universitesi.teknofest.kulubu@example.com',
              isApplicationOpen: true,
            ),
          ),
          size: size,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('JoinPanel · göz kırpan yıldızlar (D-52)', () {
    JoinPanel panel() =>
        JoinPanel(onJoin: () {}, email: _email, isApplicationOpen: true);

    testWidgets('yıldızlar yalnız göz kırpar; halkalar durağan', (
      tester,
    ) async {
      allowSpaceMotion();
      await tester.pumpApp(_host(panel()), settle: false);
      await tester.pump();

      expect(
        tester.widget<TfStarField>(find.byType(TfStarField)).density,
        TfStarDensity.sparse,
      );
      await expectTwinkleOnly(tester, find.byType(JoinPanel));
    });

    testWidgets('hareket azaltma açıkken durağan', (tester) async {
      allowSpaceMotion();
      await tester.pumpApp(reduceMotion(_host(panel())));

      expectStillStars(tester, find.byType(JoinPanel));
    });

    testWidgets('ekrandan çıkınca saat durur', (tester) async {
      allowSpaceMotion();
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            controller: controller,
            child: Column(children: [panel(), const SizedBox(height: 3000)]),
          ),
        ),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);

      controller.jumpTo(2000);
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('$size: göz kırparken taşma yok', (tester) async {
        allowSpaceMotion();
        await tester.pumpApp(_host(panel()), size: size, settle: false);
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 250));
        }

        expect(tester.takeException(), isNull);
      });
    }
  });
}
