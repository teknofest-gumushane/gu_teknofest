import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/landing_drawer.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;
  setUpAll(() async => l10n = await loadL10n());

  const colors = TfColors.light;

  /// Çekmeceyi açık bir Scaffold içinde çizer.
  Future<void> pumpDrawer(
    WidgetTester tester, {
    ValueChanged<LandingSectionId>? onSectionSelected,
    VoidCallback? onJoin,
    Size size = TfTestSizes.mobile,
  }) async {
    final key = GlobalKey<ScaffoldState>();
    await tester.pumpApp(
      Scaffold(
        key: key,
        endDrawer: LandingDrawer(
          onSectionSelected: onSectionSelected ?? (_) {},
          onJoin: onJoin ?? () {},
        ),
        body: const SizedBox.expand(),
      ),
      size: size,
    );
    key.currentState!.openEndDrawer();
    await tester.pumpAndSettle();
  }

  testWidgets('koyu zeminli, 320 px genişliğinde ve sol kenarı çizgili', (
    tester,
  ) async {
    await pumpDrawer(tester, size: TfTestSizes.tablet);

    final drawer = tester.widget<Drawer>(find.byType(Drawer));
    expect(drawer.backgroundColor, colors.brandDark);
    expect(drawer.width, TfSizes.drawerWidth);
    expect(
      (drawer.shape! as Border).left.color,
      colors.bandLine,
    );
    expect(tester.getSize(find.byType(Drawer)).width, TfSizes.drawerWidth);
  });

  testWidgets('bölümler 01–06 numaralı ve sırayla listelenir', (tester) async {
    await pumpDrawer(tester);

    const menu = LandingSectionId.menu;
    for (var i = 0; i < menu.length; i++) {
      final number = TfSectionFrame.formatNumber(i + 1);
      final label = find.text(menu[i].label(l10n));
      expect(find.text(number), findsOneWidget);
      expect(label, findsOneWidget);
      expect(
        tester.getTopLeft(find.text(number)).dx,
        lessThan(tester.getTopLeft(label).dx),
      );
      if (i > 0) {
        expect(
          tester.getTopLeft(label).dy,
          greaterThan(tester.getTopLeft(find.text(menu[i - 1].label(l10n))).dy),
        );
      }
    }
  });

  testWidgets(
    'numaralar ekran okuyucuya okunmaz, linkler buton olarak okunur',
    (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await pumpDrawer(tester);

        expect(find.bySemanticsLabel('01'), findsNothing);
        expect(
          tester.getSemantics(find.text(l10n.navAbout)),
          isSemantics(
            label: l10n.navAbout,
            isButton: true,
            hasTapAction: true,
          ),
        );
        expect(find.bySemanticsLabel(l10n.navCloseMenu), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('link seçilince geri çağırım bölümü bildirir', (tester) async {
    final selected = <LandingSectionId>[];
    await pumpDrawer(tester, onSectionSelected: selected.add);

    await tester.tap(find.text(l10n.navGallery));
    await tester.pump();

    expect(selected, [LandingSectionId.gallery]);
  });

  testWidgets('Takıma Katıl büyük, ışımalı, tam genişlikte', (tester) async {
    var joins = 0;
    await pumpDrawer(tester, onJoin: () => joins++);

    final button = tester.widget<TfButton>(find.byType(TfButton));
    expect(button.expand, isTrue);
    expect(button.size, TfButtonSize.large);
    expect(button.glow, isTrue);

    await tester.tap(find.text(l10n.navJoin));
    await tester.pump();
    expect(joins, 1);
  });

  testWidgets('kapat butonu çekmeceyi kapatır', (tester) async {
    await pumpDrawer(tester);

    await tester.tap(find.byTooltip(l10n.navCloseMenu));
    await tester.pumpAndSettle();

    expect(find.byType(LandingDrawer), findsNothing);
  });

  testWidgets('klavye ile linke gidilip Enter ile seçilir', (tester) async {
    final selected = <LandingSectionId>[];
    await pumpDrawer(tester, onSectionSelected: selected.add);

    // İlk durak kapat butonu, ikincisi ilk bölüm linki.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(selected, [LandingSectionId.menu.first]);
  });

  for (final size in TfTestSizes.all) {
    testWidgets('$size genişliğinde taşma yok', (tester) async {
      await pumpDrawer(tester, size: size);
      expect(tester.takeException(), isNull);
    });
  }
}
