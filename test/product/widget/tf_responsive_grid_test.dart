import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_responsive_grid.dart';
import 'package:gu_teknofest/product/widget/tf_reveal.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

/// Izgara öğesi; testte bulunabilsin diye anahtarlı. Metin hücreyi
/// doldurmaz (sol üstte kendi boyunda durur), hücrenin boyu ölçülebilsin.
Widget _cell(int i, String text) => KeyedSubtree(
  key: ValueKey('hucre-$i'),
  child: Align(alignment: Alignment.topLeft, child: Text(text)),
);

Finder _cellFinder(int i) => find.byKey(ValueKey('hucre-$i'));

/// İlk satırdaki farklı sol kenar sayısı = sütun sayısı.
int _columnCount(WidgetTester tester, int itemCount) {
  final firstTop = tester.getTopLeft(_cellFinder(0)).dy;
  return [
    for (var i = 0; i < itemCount; i++) tester.getTopLeft(_cellFinder(i)),
  ].where((p) => p.dy == firstTop).length;
}

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  Widget grid(int count, {int? desktopColumns}) => SingleChildScrollView(
    child: TfResponsiveGrid(
      desktopColumns: desktopColumns ?? 3,
      children: [for (var i = 0; i < count; i++) _cell(i, l10n.navProjects)],
    ),
  );

  group('TfResponsiveGrid, sütun sayısı', () {
    final cases = {639.0: 1, 640.0: 2, 1023.0: 2, 1024.0: 3, 1440.0: 3};
    for (final MapEntry(key: width, value: columns) in cases.entries) {
      testWidgets('${width.toInt()} px → $columns sütun', (tester) async {
        await tester.pumpApp(grid(6), size: Size(width, 900));

        expect(_columnCount(tester, 6), columns);
      });
    }

    testWidgets("desktopColumns: 4 → 1024 px'te 4 sütun", (tester) async {
      await tester.pumpApp(grid(8, desktopColumns: 4));

      expect(_columnCount(tester, 8), 4);
    });
  });

  testWidgets('aynı satırdaki öğeler eşit yükseklikte', (tester) async {
    // Hücre içeriği doğrudan metin: ızgara uzatmasa kısa hücre kısa kalırdı.
    final long = [for (var i = 0; i < 8; i++) l10n.notFoundBody].join(' ');
    await tester.pumpApp(
      SingleChildScrollView(
        child: TfResponsiveGrid(
          children: [
            Text(l10n.navProjects),
            Text(long),
            Text(l10n.navTeam),
          ],
        ),
      ),
    );

    final heights = [
      for (final text in [l10n.navProjects, long, l10n.navTeam])
        tester.getSize(find.text(text)).height,
    ];
    expect(heights[0], heights[1]);
    expect(heights[2], heights[1]);
  });

  testWidgets('TfCard hücreleri de eşit yükseklikte, taşma yok', (
    tester,
  ) async {
    final long = [for (var i = 0; i < 8; i++) l10n.notFoundBody].join(' ');
    await tester.pumpApp(
      SingleChildScrollView(
        child: TfResponsiveGrid(
          children: [
            TfCard(
              onTap: () {},
              semanticLabel: l10n.navProjects,
              child: Text(l10n.navProjects),
            ),
            TfCard(child: Text(long)),
            TfCard(glass: true, child: Text(l10n.navTeam)),
          ],
        ),
      ),
    );

    final heights = [
      for (final card in tester.widgetList(find.byType(TfCard)))
        tester.getSize(find.byWidget(card)).height,
    ];
    expect(heights, hasLength(3));
    expect(heights.toSet(), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('eksik son satır sola yaslı ve aynı genişlikte', (tester) async {
    await tester.pumpApp(grid(5));

    final first = tester.getRect(_cellFinder(0));
    final second = tester.getRect(_cellFinder(1));
    final fourth = tester.getRect(_cellFinder(3));
    final fifth = tester.getRect(_cellFinder(4));

    expect(fourth.left, first.left);
    expect(fifth.left, second.left);
    expect(fourth.width, first.width);
    expect(fifth.width, second.width);
    expect(fourth.top - first.bottom, TfSpacing.s24);
    expect(second.left - first.right, TfSpacing.s24);
  });

  testWidgets('boş liste hiçbir şey çizmez', (tester) async {
    await tester.pumpApp(const Center(child: TfResponsiveGrid(children: [])));

    expect(find.byType(Row), findsNothing);
    expect(tester.getSize(find.byType(TfResponsiveGrid)), Size.zero);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'varsayılanla her çocuk TfReveal içindedir; reveal: false iken değildir',
    (
      tester,
    ) async {
      await tester.pumpApp(grid(5));

      expect(find.byType(TfReveal), findsNWidgets(5));

      await tester.pumpApp(
        SingleChildScrollView(
          child: TfResponsiveGrid(
            reveal: false,
            children: [for (var i = 0; i < 5; i++) _cell(i, l10n.navProjects)],
          ),
        ),
      );

      expect(find.byType(TfReveal), findsNothing);
      for (var i = 0; i < 5; i++) {
        expect(_cellFinder(i), findsOneWidget);
      }
    },
  );

  group('TfResponsiveGrid, genişlikler', () {
    for (final size in TfTestSizes.all) {
      testWidgets('uzun içerikle taşma yok: ${size.width.toInt()} px', (
        tester,
      ) async {
        final long = [for (var i = 0; i < 6; i++) l10n.notFoundBody].join(' ');
        await tester.pumpApp(
          SingleChildScrollView(
            child: TfResponsiveGrid(
              children: [for (var i = 0; i < 7; i++) _cell(i, long)],
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
