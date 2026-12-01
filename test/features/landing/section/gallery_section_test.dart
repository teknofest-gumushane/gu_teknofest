import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/section/gallery_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/gallery_tile.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_gallery_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

const _fourItems = [
  GalleryItemModel(
    id: 'g01',
    imagePath: 'gallery/g01/20261001T100001Z_0000000000000001.jpg',
    title: 'Atölye Karesi 1',
    description: 'Birinci fotoğraf açıklaması.',
    displayOrder: 1,
  ),
  GalleryItemModel(
    id: 'g02',
    imagePath: 'gallery/g02/20261001T100002Z_0000000000000002.jpg',
    title: 'Atölye Karesi 2',
    description: 'İkinci fotoğraf açıklaması.',
    displayOrder: 2,
  ),
  GalleryItemModel(
    id: 'g03',
    imagePath: 'gallery/g03/20261001T100003Z_0000000000000003.jpg',
    title: 'Atölye Karesi 3',
    description: 'Üçüncü fotoğraf açıklaması.',
    displayOrder: 3,
  ),
  GalleryItemModel(
    id: 'g04',
    imagePath: 'gallery/g04/20261001T100004Z_0000000000000004.jpg',
    title: 'Atölye Karesi 4',
    description: 'Dördüncü fotoğraf açıklaması.',
    displayOrder: 4,
  ),
];

void main() {
  late AppLocalizations l10n;
  late FakeGalleryRepository fake;

  setUpAll(() async => l10n = await loadL10n());

  Future<void> registerDependencies(
    FirestoreResult<List<GalleryItemModel>> result,
  ) async {
    await ProjectDependency.reset();
    fake = FakeGalleryRepository(result);
    GetIt.I
      ..registerSingleton<GalleryRepository>(fake)
      ..registerSingleton<ImageUrlRepository>(const MockImageUrlRepository());
    addTearDown(ProjectDependency.reset);
  }

  Widget wrapSection() => const SingleChildScrollView(child: GallerySection());

  group('GallerySection · dolu durum ve sıra', () {
    testWidgets('dört karo sırasıyla çizilir ve her biri başlığıyla buton '
        'olarak bildirilir', (tester) async {
      await registerDependencies(const FirebaseSuccess(_fourItems));

      final handle = tester.ensureSemantics();
      try {
        await tester.pumpApp(wrapSection());

        expect(find.byType(TfComingSoon), findsNothing);
        expect(find.byType(GalleryTile), findsNWidgets(4));

        // Her karo buton rolüyle ve başlığıyla bildirilir.
        for (final item in _fourItems) {
          final node = tester.getSemantics(find.bySemanticsLabel(item.title));
          expect(node.flagsCollection.isButton, isTrue);
        }

        // 1440 px'te 3 sütun: ilk 3 karo soldan sağa, 4. karo bir alt satırda.
        final tiles = find.byType(GalleryTile);
        final p0 = tester.getTopLeft(tiles.at(0));
        final p1 = tester.getTopLeft(tiles.at(1));
        final p2 = tester.getTopLeft(tiles.at(2));
        final p3 = tester.getTopLeft(tiles.at(3));
        expect(p0.dx, lessThan(p1.dx));
        expect(p1.dx, lessThan(p2.dx));
        expect(p0.dy, p1.dy);
        expect(p3.dy, greaterThan(p0.dy));
      } finally {
        handle.dispose();
      }
    });
  });

  group('GallerySection · başlık şeridi görünürlüğü', () {
    for (final size in [TfTestSizes.mobile, TfTestSizes.tablet]) {
      testWidgets(
        '${size.width.toInt()} px dar ekranda başlık şeridi baştan görünür',
        (tester) async {
          await registerDependencies(const FirebaseSuccess(_fourItems));

          await tester.pumpApp(wrapSection(), size: size);

          expect(
            find.byKey(const ValueKey('gallery_caption')),
            findsNWidgets(4),
          );
        },
      );
    }

    testWidgets(
      '1440 px masaüstünde başlık şeridi başta görünmez; fare üzerine gelince '
      've Tab ile odaklanınca görünür',
      (tester) async {
        await registerDependencies(const FirebaseSuccess(_fourItems));

        await tester.pumpApp(wrapSection(), size: TfTestSizes.wide);

        final captionFinder = find.byKey(const ValueKey('gallery_caption'));
        expect(captionFinder, findsNothing);

        // Fare ile ikinci karonun üzerine gelince şerit belirir.
        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        addTearDown(gesture.removePointer);
        await gesture.addPointer(location: Offset.zero);
        await tester.pump();

        final secondTile = find.byType(GalleryTile).at(1);
        await gesture.moveTo(tester.getCenter(secondTile));
        await tester.pumpAndSettle();

        expect(captionFinder, findsOneWidget);
        expect(
          find.descendant(
            of: captionFinder,
            matching: find.text(_fourItems[1].title),
          ),
          findsOneWidget,
        );

        // Fare karodan ayrılınca şerit tekrar gizlenir.
        await gesture.moveTo(Offset.zero);
        await tester.pumpAndSettle();
        expect(captionFinder, findsNothing);

        // Tab ile ilk karoya odaklanınca şerit görünür.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(captionFinder, findsOneWidget);
        expect(
          find.descendant(
            of: captionFinder,
            matching: find.text(_fourItems[0].title),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('GallerySection · görsel penceresi ve klavye', () {
    testWidgets(
      'üçüncü karoya basınca pencere Galeri başlığı ve 3 / 4 sayacıyla açılır; '
      'önceki ikinci öğeye geçer',
      (tester) async {
        await registerDependencies(const FirebaseSuccess(_fourItems));

        await tester.pumpApp(wrapSection());

        await tester.tap(find.byType(GalleryTile).at(2));
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TfDialog),
            matching: find.text(l10n.galleryViewerTitle),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(TfDialog),
            matching: find.text(_fourItems[2].title),
          ),
          findsAtLeastNWidgets(1),
        );
        expect(find.text(_fourItems[2].description!), findsOneWidget);
        expect(find.text(l10n.viewerCounter(3, 4)), findsOneWidget);

        await tester.tap(find.byTooltip(l10n.viewerPrevious));
        await tester.pumpAndSettle();

        expect(find.text(l10n.viewerCounter(2, 4)), findsOneWidget);
        expect(find.text(_fourItems[1].description!), findsOneWidget);
      },
    );

    testWidgets(
      'Tab ile üçüncü karoya odaklanıp Enter ile açılır; Esc kapatır ve odak '
      'üçüncü karoya döner',
      (tester) async {
        await registerDependencies(const FirebaseSuccess(_fourItems));

        await tester.pumpApp(wrapSection());

        // Üç kez Tab → 3. karo odakta.
        for (var i = 0; i < 3; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        final thirdTileFocus = FocusManager.instance.primaryFocus;
        expect(thirdTileFocus, isNotNull);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsOneWidget);
        expect(find.text(l10n.viewerCounter(3, 4)), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsNothing);
        expect(FocusManager.instance.primaryFocus, thirdTileFocus);
      },
    );
  });

  group('GallerySection · hata, yükleniyor ve boş durumlar', () {
    testWidgets('hata durumunda TfErrorState görünür ve Tekrar dene çalışır', (
      tester,
    ) async {
      await registerDependencies(
        const FirebaseFailure(FirestoreError.unavailable),
      );

      await tester.pumpApp(wrapSection());

      expect(find.byType(TfErrorState), findsOneWidget);
      expect(find.text(l10n.galleryErrorMessage), findsOneWidget);

      fake.result = const FirebaseSuccess(_fourItems);
      await tester.tap(find.text(l10n.commonRetry));
      await tester.pumpAndSettle();

      expect(find.byType(TfErrorState), findsNothing);
      expect(find.byType(GalleryTile), findsNWidgets(4));
    });

    testWidgets('yüklenirken TfLoadingState görünür', (tester) async {
      await registerDependencies(const FirebaseSuccess(_fourItems));
      final completer = Completer<FirestoreResult<List<GalleryItemModel>>>();
      fake.pending = completer;

      await tester.pumpApp(wrapSection(), settle: false);
      await tester.pump();

      expect(find.byType(TfLoadingState), findsOneWidget);

      completer.complete(const FirebaseSuccess(_fourItems));
      await tester.pumpAndSettle();

      expect(find.byType(TfLoadingState), findsNothing);
      expect(find.byType(GalleryTile), findsNWidgets(4));
    });

    testWidgets('boş listede TfEmptyState ve galleryEmptyTitle görünür', (
      tester,
    ) async {
      await registerDependencies(const FirebaseSuccess([]));

      await tester.pumpApp(wrapSection());

      expect(find.byType(TfEmptyState), findsOneWidget);
      expect(find.text(l10n.galleryEmptyTitle), findsOneWidget);
    });
  });

  group('GallerySection · responsive sütunlar ve taşma', () {
    final longTitleItems = [
      const GalleryItemModel(
        id: 'g-long',
        imagePath: 'gallery/g01/20261001T100001Z_0000000000000001.jpg',
        title:
            'Çok uzun bir galeri başlığı dar ekranda tek satırda üç noktayla '
            'kesilerek taşmadan görünmeli',
        displayOrder: 1,
      ),
      ..._fourItems.skip(1),
    ];

    final expectedColumns = {
      TfTestSizes.mobile: 1,
      TfTestSizes.tablet: 2,
      TfTestSizes.desktop: 3,
      TfTestSizes.wide: 3,
    };

    for (final size in TfTestSizes.all) {
      testWidgets(
        'uzun başlıkla taşma yok ve sütun sayısı doğru: ${size.width.toInt()} px',
        (tester) async {
          await registerDependencies(FirebaseSuccess(longTitleItems));

          await tester.pumpApp(wrapSection(), size: size);

          expect(tester.takeException(), isNull);
          final tiles = find.byType(GalleryTile);
          expect(tiles, findsNWidgets(4));

          final firstRowY = tester.getTopLeft(tiles.at(0)).dy;
          var firstRowCount = 0;
          for (var i = 0; i < 4; i++) {
            if ((tester.getTopLeft(tiles.at(i)).dy - firstRowY).abs() < 1) {
              firstRowCount++;
            }
          }
          expect(firstRowCount, expectedColumns[size]);
        },
      );
    }
  });
}
