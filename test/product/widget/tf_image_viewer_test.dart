import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_image_viewer.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

const _threeImages = [
  TfViewerImage(
    path: 'gallery/g01/20261001T100001Z_0000000000000001.jpg',
    title: 'İlk Görsel',
    description: 'Birinci açıklama',
  ),
  TfViewerImage(
    path: 'gallery/g02/20261001T100002Z_0000000000000002.jpg',
    title: 'İkinci Görsel',
    description: 'İkinci açıklama',
  ),
  TfViewerImage(
    path: 'gallery/g03/20261001T100003Z_0000000000000003.jpg',
    title: 'Üçüncü Görsel',
    description: 'Üçüncü açıklama',
  ),
];

Widget _launcherPage({
  required String openLabel,
  required String title,
  required List<TfViewerImage> images,
  int initialIndex = 0,
  Widget? header,
  bool showCounter = true,
}) => Scaffold(
  body: Center(
    child: Builder(
      builder: (context) => TfButton(
        label: openLabel,
        onPressed: () => showTfImageViewer(
          context: context,
          title: title,
          images: images,
          initialIndex: initialIndex,
          header: header,
          showCounter: showCounter,
        ),
      ),
    ),
  ),
);

TfIconButton _iconButtonByLabel(WidgetTester tester, String label) =>
    tester.widget<TfIconButton>(
      find.byWidgetPredicate(
        (widget) => widget is TfIconButton && widget.label == label,
      ),
    );

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());
  setUp(setUpTestDependencies);

  group('showTfImageViewer', () {
    testWidgets(
      'açılınca pencere başlığı, initialIndex görselinin başlık/açıklaması '
      've sayaç görünür',
      (tester) async {
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navGallery,
            title: l10n.galleryEyebrow,
            images: _threeImages,
            initialIndex: 1,
          ),
        );

        await tester.tap(find.byType(TfButton));
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TfDialog),
            matching: find.text(l10n.galleryEyebrow),
          ),
          findsOneWidget,
        );
        expect(find.text('İkinci Görsel'), findsAtLeastNWidgets(1));
        expect(find.text('İkinci açıklama'), findsOneWidget);
        expect(find.text(l10n.viewerCounter(2, 3)), findsOneWidget);

        final image = tester.widget<TfNetworkImage>(
          find.byType(TfNetworkImage),
        );
        expect(image.fit, BoxFit.contain);
        expect(image.aspectRatio, TfSizes.viewerAspectRatio);
        expect(image.placeholderLabel, 'İkinci Görsel');
      },
    );

    testWidgets(
      'önceki ve sonraki butonları görseli değiştirir, uçlarda devre dışı kalır',
      (tester) async {
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navGallery,
            title: l10n.galleryEyebrow,
            images: _threeImages,
            initialIndex: 1,
          ),
        );

        await tester.tap(find.byType(TfButton));
        await tester.pumpAndSettle();

        // Ortadayken iki buton da etkin.
        expect(
          _iconButtonByLabel(tester, l10n.viewerPrevious).onPressed,
          isNotNull,
        );
        expect(
          _iconButtonByLabel(tester, l10n.viewerNext).onPressed,
          isNotNull,
        );

        // Sonraki → 3 / 3 ve sonraki devre dışı.
        await tester.tap(find.byTooltip(l10n.viewerNext));
        await tester.pumpAndSettle();

        expect(find.text('Üçüncü Görsel'), findsAtLeastNWidgets(1));
        expect(find.text('Üçüncü açıklama'), findsOneWidget);
        expect(find.text(l10n.viewerCounter(3, 3)), findsOneWidget);
        expect(_iconButtonByLabel(tester, l10n.viewerNext).onPressed, isNull);
        expect(
          _iconButtonByLabel(tester, l10n.viewerPrevious).onPressed,
          isNotNull,
        );

        // İki kez önceki → 1 / 3 ve önceki devre dışı.
        await tester.tap(find.byTooltip(l10n.viewerPrevious));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(l10n.viewerPrevious));
        await tester.pumpAndSettle();

        expect(find.text('İlk Görsel'), findsAtLeastNWidgets(1));
        expect(find.text(l10n.viewerCounter(1, 3)), findsOneWidget);
        expect(
          _iconButtonByLabel(tester, l10n.viewerPrevious).onPressed,
          isNull,
        );
        expect(
          _iconButtonByLabel(tester, l10n.viewerNext).onPressed,
          isNotNull,
        );
      },
    );

    testWidgets(
      'sağ ve sol ok tuşları görseller arasında gezinir, başa sarmaz',
      (
        tester,
      ) async {
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navGallery,
            title: l10n.galleryEyebrow,
            images: _threeImages,
          ),
        );

        await tester.tap(find.byType(TfButton));
        await tester.pumpAndSettle();

        // İlk görselde sol ok değişim yapmaz.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(find.text(l10n.viewerCounter(1, 3)), findsOneWidget);

        // Sağ ok → 2 / 3 → 3 / 3 → uçta kalır.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.text('İkinci Görsel'), findsAtLeastNWidgets(1));
        expect(find.text(l10n.viewerCounter(2, 3)), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.text('Üçüncü Görsel'), findsAtLeastNWidgets(1));
        expect(find.text(l10n.viewerCounter(3, 3)), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.text(l10n.viewerCounter(3, 3)), findsOneWidget);

        // Sol ok → 2 / 3.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(find.text('İkinci Görsel'), findsAtLeastNWidgets(1));
        expect(find.text(l10n.viewerCounter(2, 3)), findsOneWidget);
      },
    );

    testWidgets('showCounter: false iken sayaç gösterilmez, butonlar kalır', (
      tester,
    ) async {
      await tester.pumpApp(
        _launcherPage(
          openLabel: l10n.navGallery,
          title: l10n.galleryEyebrow,
          images: _threeImages,
          showCounter: false,
        ),
      );

      await tester.tap(find.byType(TfButton));
      await tester.pumpAndSettle();

      expect(find.text(l10n.viewerCounter(1, 3)), findsNothing);
      expect(find.byTooltip(l10n.viewerPrevious), findsOneWidget);
      expect(find.byTooltip(l10n.viewerNext), findsOneWidget);
    });

    testWidgets(
      'tek görsellik listede ileri/geri butonları ve sayaç çizilmez',
      (
        tester,
      ) async {
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navGallery,
            title: l10n.galleryEyebrow,
            images: [_threeImages.first],
          ),
        );

        await tester.tap(find.byType(TfButton));
        await tester.pumpAndSettle();

        expect(find.byTooltip(l10n.viewerPrevious), findsNothing);
        expect(find.byTooltip(l10n.viewerNext), findsNothing);
        expect(find.text(l10n.viewerCounter(1, 1)), findsNothing);
      },
    );

    testWidgets('başlığı ve açıklaması null görselde bu metinler çizilmez', (
      tester,
    ) async {
      await tester.pumpApp(
        _launcherPage(
          openLabel: l10n.navGallery,
          title: l10n.galleryEyebrow,
          images: const [
            TfViewerImage(
              path: 'gallery/g01/20261001T100001Z_0000000000000001.jpg',
            ),
          ],
        ),
      );

      await tester.tap(find.byType(TfButton));
      await tester.pumpAndSettle();

      final image = tester.widget<TfNetworkImage>(find.byType(TfNetworkImage));
      expect(image.placeholderLabel, l10n.galleryEyebrow);
      // Yalnızca başlık satırındaki pencere başlığı ve TfNetworkImage içindeki
      // yer tutucu başlığı vardır; ek alt başlık/açıklama Text'i yoktur.
      final textsInDialog = find.descendant(
        of: find.byType(TfDialog),
        matching: find.byType(Text),
      );
      expect(textsInDialog, findsNWidgets(2));
    });

    testWidgets('header verilince görselin üstünde görünür', (tester) async {
      await tester.pumpApp(
        _launcherPage(
          openLabel: l10n.navGallery,
          title: l10n.eventsEyebrow,
          images: _threeImages,
          header: const Text('22 Ekim 2026 · Gümüşhane Üniversitesi'),
        ),
      );

      await tester.tap(find.byType(TfButton));
      await tester.pumpAndSettle();

      final headerFinder = find.text('22 Ekim 2026 · Gümüşhane Üniversitesi');
      expect(headerFinder, findsOneWidget);
      expect(
        tester.getTopLeft(headerFinder).dy,
        lessThan(tester.getTopLeft(find.byType(TfNetworkImage)).dy),
      );
    });

    testWidgets('Esc ve kapat butonu pencereyi kapatır', (tester) async {
      await tester.pumpApp(
        _launcherPage(
          openLabel: l10n.navGallery,
          title: l10n.galleryEyebrow,
          images: _threeImages,
        ),
      );

      await tester.tap(find.byType(TfButton));
      await tester.pumpAndSettle();
      expect(find.byType(TfDialog), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(TfDialog), findsNothing);

      await tester.tap(find.byType(TfButton));
      await tester.pumpAndSettle();
      expect(find.byType(TfDialog), findsOneWidget);

      await tester.tap(find.byTooltip(l10n.commonClose));
      await tester.pumpAndSettle();
      expect(find.byType(TfDialog), findsNothing);
    });

    testWidgets('boş listeyle çağrıda pencere açılmaz', (tester) async {
      await tester.pumpApp(
        _launcherPage(
          openLabel: l10n.navGallery,
          title: l10n.galleryEyebrow,
          images: const [],
        ),
      );

      await tester.tap(find.byType(TfButton));
      await tester.pumpAndSettle();

      expect(find.byType(TfDialog), findsNothing);
    });

    testWidgets('başlık ve sayaç ekran okuyucu için liveRegion işaretlidir', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navGallery,
            title: l10n.galleryEyebrow,
            images: _threeImages,
          ),
        );

        await tester.tap(find.byType(TfButton));
        await tester.pumpAndSettle();

        final counterNode = tester.getSemantics(
          find.text(l10n.viewerCounter(1, 3)),
        );
        expect(counterNode.flagsCollection.isLiveRegion, isTrue);

        final captionNode = tester.getSemantics(find.text('Birinci açıklama'));
        expect(captionNode.flagsCollection.isLiveRegion, isTrue);
      } finally {
        handle.dispose();
      }
    });

    for (final size in TfTestSizes.all) {
      testWidgets('taşma yok — $size', (tester) async {
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navGallery,
            title: l10n.galleryEyebrow,
            images: _threeImages,
            header: const Text('22 Ekim 2026 · Gümüşhane Üniversitesi'),
          ),
          size: size,
        );

        await tester.tap(find.byType(TfButton));
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
      'geniş ekranda pencere geniş açılır, dialogMaxWidth ile sınırlıdır',
      (tester) async {
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navGallery,
            title: l10n.galleryEyebrow,
            images: _threeImages,
          ),
          size: TfTestSizes.wide,
        );

        await tester.tap(find.byType(TfButton));
        await tester.pumpAndSettle();

        final surfaceWidth = tester
            .getSize(
              find
                  .descendant(
                    of: find.byType(TfDialog),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .width;
        expect(surfaceWidth, greaterThan(TfSizes.proseMaxWidth));
        expect(surfaceWidth, lessThanOrEqualTo(TfSizes.dialogMaxWidth));
      },
    );

    for (final size in TfTestSizes.all) {
      testWidgets('görsel alanı ekran yüksekliğine sığar — $size', (
        tester,
      ) async {
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navGallery,
            title: l10n.galleryEyebrow,
            images: _threeImages,
          ),
          size: size,
        );

        await tester.tap(find.byType(TfButton));
        await tester.pumpAndSettle();

        final stage = tester.getSize(
          find.byKey(const ValueKey('tf-image-viewer-stage')),
        );
        expect(
          stage.height,
          lessThanOrEqualTo(
            size.height * TfSizes.viewerImageMaxHeightFactor + 0.01,
          ),
        );
        expect(
          stage.height,
          lessThanOrEqualTo(stage.width / TfSizes.viewerAspectRatio + 0.01),
        );
        final image = tester.getSize(find.byType(TfNetworkImage));
        expect(
          image.width / image.height,
          moreOrLessEquals(TfSizes.viewerAspectRatio, epsilon: 0.01),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
