import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_state.dart';
import 'package:gu_teknofest/features/landing/view/widget/hero_stats_card.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/widget/tf_dot.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

const _open = ClubInfoModel(
  memberCount: 1250,
  activeMemberCount: 21,
  projectCount: 3,
  isApplicationOpen: true,
);

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  Widget host(ClubInfoState state, {VoidCallback? onRetry}) => ColoredBox(
    color: colors.brandDark,
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: HeroStatsCard(state: state, onRetry: onRetry ?? () {}),
      ),
    ),
  );

  group('HeroStatsCard', () {
    testWidgets('hata: açık renkli hata durumu; Tekrar dene onRetry çağırır', (
      tester,
    ) async {
      var retries = 0;
      await tester.pumpApp(
        host(const ClubInfoState(isError: true), onRetry: () => retries++),
      );

      final error = tester.widget<TfErrorState>(find.byType(TfErrorState));
      expect(error.onBrand, isTrue);
      expect(find.text(l10n.heroStatsError), findsOneWidget);
      expect(find.byType(TfLoadingState), findsNothing);

      await tester.tap(find.text(l10n.commonRetry));
      await tester.pump();
      expect(retries, 1);
    });

    testWidgets('yükleniyor: açık renkli yükleme göstergesi', (tester) async {
      await tester.pumpApp(
        host(const ClubInfoState(isFetching: true)),
        settle: false,
      );

      final loading = tester.widget<TfLoadingState>(
        find.byType(TfLoadingState),
      );
      expect(loading.onBrand, isTrue);
      expect(find.text(l10n.heroStatMembers.trUpper()), findsNothing);
    });

    testWidgets('dolu: rozet, dört istatistik, binlik ayraç ve canlı nokta', (
      tester,
    ) async {
      await tester.pumpApp(host(const ClubInfoState(info: _open)));

      expect(find.text(l10n.heroStatsBadge.trUpper()), findsOneWidget);
      expect(find.text('1.250'), findsOneWidget);
      expect(find.text('21'), findsOneWidget);
      expect(find.text(l10n.heroApplicationsOpen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('hero-stat-live-dot')),
        findsOneWidget,
      );
      final dot = tester.widget<TfDot>(
        find.byKey(const ValueKey('hero-stat-live-dot')),
      );
      expect(dot.color, colors.success);
      expect(dot.halo, colors.successHalo);
    });

    testWidgets('her istatistik ekran okuyucuya tek düğüm olarak okunur', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(host(const ClubInfoState(info: _open)));
        expect(
          find.bySemanticsLabel(
            l10n.heroStatSemantics(l10n.heroStatMembers, '1.250'),
          ),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('mobilde 2 × 2, daha genişte tek satır', (tester) async {
      await tester.pumpApp(
        host(const ClubInfoState(info: _open)),
        size: TfTestSizes.mobile,
      );
      final membersMobile = tester.getTopLeft(
        find.text(l10n.heroStatMembers.trUpper()),
      );
      final projectsMobile = tester.getTopLeft(
        find.text(l10n.heroStatProjects.trUpper()),
      );
      expect(projectsMobile.dy, greaterThan(membersMobile.dy));

      await tester.pumpApp(
        host(const ClubInfoState(info: _open)),
        size: TfTestSizes.tablet,
      );
      expect(
        tester.getTopLeft(find.text(l10n.heroStatProjects.trUpper())).dy,
        tester.getTopLeft(find.text(l10n.heroStatMembers.trUpper())).dy,
      );
    });

    for (final size in TfTestSizes.all) {
      testWidgets('uzun "Kapalı" değeri ve büyük sayılarla taşma yok — $size', (
        tester,
      ) async {
        await tester.pumpApp(
          host(
            const ClubInfoState(
              info: ClubInfoModel(
                memberCount: 100000,
                activeMemberCount: 100000,
                projectCount: 100000,
              ),
            ),
          ),
          size: size,
        );
        expect(find.text(l10n.heroApplicationsClosed), findsOneWidget);
        expect(
          find.byKey(const ValueKey('hero-stat-live-dot')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
