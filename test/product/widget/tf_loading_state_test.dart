import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('TfLoadingState', () {
    testWidgets('varsayılan durumda gösterge çizer ve etiketi commonLoading', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(const TfLoadingState(), settle: false);

        final indicator = tester.widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        );
        expect(indicator.color, colors.primary);
        expect(indicator.strokeWidth, TfSizes.spinnerStroke);
        expect(
          tester.getSize(find.byType(CircularProgressIndicator)),
          const Size.square(TfSizes.spinner),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(l10n.commonLoading)),
          isSemantics(label: l10n.commonLoading, isLiveRegion: true),
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('verilen label ekran okuyucu etiketi olur', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(
          TfLoadingState(label: l10n.projectsTitle),
          settle: false,
        );

        expect(
          tester.getSemantics(find.bySemanticsLabel(l10n.projectsTitle)),
          isSemantics(label: l10n.projectsTitle, isLiveRegion: true),
        );
        expect(find.bySemanticsLabel(l10n.commonLoading), findsNothing);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('onBrand: true iken gösterge rengi colors.onBrand olur', (
      tester,
    ) async {
      await tester.pumpApp(const TfLoadingState(onBrand: true), settle: false);

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.color, colors.onBrand);
    });

    testWidgets('hareket azaltılmışken dönen gösterge yerine sabit ikon var', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: const TfLoadingState(),
            ),
          ),
          settle: false,
        );

        expect(find.byType(CircularProgressIndicator), findsNothing);
        final icon = tester.widget<TfIcon>(find.byType(TfIcon));
        expect(icon.icon, TfIcons.comingSoon);
        expect(icon.color, colors.primary);
        expect(
          tester.getSemantics(find.bySemanticsLabel(l10n.commonLoading)),
          isSemantics(label: l10n.commonLoading, isLiveRegion: true),
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('hareket azaltılmış ve onBrand: true iken ikon rengi onBrand', (
      tester,
    ) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const TfLoadingState(onBrand: true),
          ),
        ),
        settle: false,
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.color, colors.onBrand);
    });

    testWidgets('240 px dar sütunda ve 320 px ekranda taşma olmaz', (
      tester,
    ) async {
      await tester.pumpApp(
        const Center(child: SizedBox(width: 240, child: TfLoadingState())),
        size: TfTestSizes.mobile,
        settle: false,
      );

      expect(tester.takeException(), isNull);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('taşma yok: ${size.width.toInt()} px', (tester) async {
        await tester.pumpApp(
          const TfLoadingState(),
          size: size,
          settle: false,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
