import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/section/gallery_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/gallery_tile.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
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

/// [count] görsellik sıralı galeri listesi.
List<GalleryItemModel> _items(int count) => [
  for (var i = 1; i <= count; i++)
    GalleryItemModel(
      id: 'g$i',
      imagePath: 'gallery/g01/20261001T100001Z_0000000000000001.jpg',
      title: 'Atölye Karesi $i',
      description: 'Fotoğraf açıklaması $i.',
      displayOrder: i,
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

        // Mozaik (3 sütun): ilk karo 2 × 2 solda; 2. ve 3. karo sağ sütunda
        // alt alta; 4. karo alt satırda.
        final tiles = find.byType(GalleryTile);
        final r0 = tester.getRect(tiles.at(0));
        final r1 = tester.getRect(tiles.at(1));
        final r2 = tester.getRect(tiles.at(2));
        final r3 = tester.getRect(tiles.at(3));
        expect(r0.left, lessThan(r1.left));
        expect(r1.left, r2.left);
        expect(r1.top, r0.top);
        expect(r2.top, greaterThan(r1.top));
        expect(r2.bottom, moreOrLessEquals(r0.bottom));
        expect(r3.top, greaterThan(r0.bottom));

        // İlk karo büyük karodur; diğerleri değil.
        final tileWidgets = tester.widgetList<GalleryTile>(tiles).toList();
        expect(tileWidgets.first.featured, isTrue);
        expect(tileWidgets.skip(1).every((tile) => !tile.featured), isTrue);
      } finally {
        handle.dispose();
      }
    });
  });

  group('GallerySection · koyu bant görünümü', () {
    testWidgets('koyu tonlu, 04 numaralı, seyrek yıldızlı ve halkalı bantta '
        'çizilir', (tester) async {
      await registerDependencies(const FirebaseSuccess(_fourItems));

      await tester.pumpApp(wrapSection(), size: TfTestSizes.wide);

      final frame = tester.widget<TfSectionFrame>(find.byType(TfSectionFrame));
      expect(frame.tone, TfSectionTone.dark);
      expect(frame.number, 4);
      expect(frame.pattern, TfSectionPattern.starsSparse);
      expect(find.text('04'), findsOneWidget);
      expect(find.text(l10n.galleryTitle), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TfSectionFrame),
          matching: find.byType(TfStarField),
        ),
        findsOneWidget,
      );
      expect(find.byType(TfOrbitRings), findsOneWidget);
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
      expect(
        tester.widget<TfErrorState>(find.byType(TfErrorState)).onBrand,
        isTrue,
      );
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
      expect(
        tester.widget<TfLoadingState>(find.byType(TfLoadingState)).onBrand,
        isTrue,
      );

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
      expect(
        tester.widget<TfEmptyState>(find.byType(TfEmptyState)).onBrand,
        isTrue,
      );
      expect(find.text(l10n.galleryEmptyTitle), findsOneWidget);
    });
  });

  group('GallerySection · responsive mozaik ve taşma', () {
    final longTitleItems = [
      const GalleryItemModel(
        id: 'g-long',
        imagePath: 'gallery/g01/20261001T100001Z_0000000000000001.jpg',
        title:
            'Çok uzun bir galeri başlığı dar ekranda üç noktayla kesilerek '
            'taşmadan görünmeli; büyük karoda birkaç satıra sarılabilir',
        displayOrder: 1,
      ),
      ..._items(6).skip(1),
      const GalleryItemModel(
        id: 'g-long-2',
        imagePath: 'gallery/g02/20261001T100002Z_0000000000000002.jpg',
        title:
            'İkinci grubun ilk görseli de çok uzun bir başlık taşıyor ve '
            'taşma olmamalı',
        displayOrder: 7,
      ),
    ];

    for (final size in TfTestSizes.all) {
      testWidgets(
        'uzun başlıkla taşma yok, mozaik düzeni doğru ve altılı grup '
        'tekrarlanır: ${size.width.toInt()} px',
        (tester) async {
          await registerDependencies(FirebaseSuccess(longTitleItems));

          await tester.pumpApp(wrapSection(), size: size);

          expect(tester.takeException(), isNull);
          final tiles = find.byType(GalleryTile);
          expect(tiles, findsNWidgets(7));
          final rects = [
            for (var i = 0; i < 7; i++) tester.getRect(tiles.at(i)),
          ];
          final isMobile = size == TfTestSizes.mobile;
          final gap = isMobile ? TfSpacing.s12 : TfSpacing.s16;

          // Büyük karo iki küçük karo + boşluk genişliğinde ve iki satır
          // + boşluk yüksekliğindedir.
          expect(
            rects[0].height,
            moreOrLessEquals(rects[1].height * 2 + gap),
          );

          if (isMobile) {
            // [1 1] [1 1] [2 3] [4 5] [6 6]
            expect(
              rects[0].width,
              moreOrLessEquals(rects[1].width * 2 + gap),
            );
            expect(rects[1].top, rects[2].top);
            expect(rects[3].top, rects[4].top);
            expect(rects[3].top, greaterThan(rects[1].top));
            expect(rects[5].width, moreOrLessEquals(rects[0].width));
            expect(rects[5].top, greaterThan(rects[3].top));
          } else {
            // [1 1 2] [1 1 3] [4 5 6]
            expect(
              rects[0].width,
              moreOrLessEquals(rects[1].width * 2 + gap),
            );
            expect(rects[1].left, rects[2].left);
            expect(rects[1].top, rects[0].top);
            expect(rects[3].top, rects[4].top);
            expect(rects[4].top, rects[5].top);
            expect(rects[3].top, greaterThan(rects[0].bottom));
            expect(rects[5].right, moreOrLessEquals(rects[2].right));
          }

          // Yedinci görsel yeni grubun büyük karosudur: tek başına tüm
          // genişliği kaplar ve öncekilerin altına iner.
          expect(rects[6].top, greaterThan(rects[5].bottom));
          expect(rects[6].left, moreOrLessEquals(rects[0].left));
          expect(rects[6].height, moreOrLessEquals(rects[0].height));
          expect(
            tester.widget<GalleryTile>(tiles.at(6)).featured,
            isTrue,
          );
        },
      );
    }
  });

  group('GalleryMosaicLayout', () {
    const wide = GalleryMosaicLayout(columns: 3, gap: 16, rowHeight: 100);
    const narrow = GalleryMosaicLayout(columns: 2, gap: 12, rowHeight: 100);

    test('3 sütunda altı görsel [1 1 2] [1 1 3] [4 5 6] dizilir', () {
      final rects = wide.place(6, 332);
      // Sütun genişliği (332 - 2 × 16) / 3 = 100.
      expect(rects[0], const Rect.fromLTWH(0, 0, 216, 216));
      expect(rects[1], const Rect.fromLTWH(232, 0, 100, 100));
      expect(rects[2], const Rect.fromLTWH(232, 116, 100, 100));
      expect(rects[3], const Rect.fromLTWH(0, 232, 100, 100));
      expect(rects[4], const Rect.fromLTWH(116, 232, 100, 100));
      expect(rects[5], const Rect.fromLTWH(232, 232, 100, 100));
      expect(wide.heightOf(rects), 332);
    });

    test('3 sütunda eksik grup boşluk bırakmaz', () {
      expect(wide.place(1, 332), [const Rect.fromLTWH(0, 0, 332, 216)]);
      expect(wide.place(2, 332)[1], const Rect.fromLTWH(232, 0, 100, 216));
      final four = wide.place(4, 332);
      expect(four[3], const Rect.fromLTWH(0, 232, 332, 100));
      final five = wide.place(5, 332);
      expect(five[3], const Rect.fromLTWH(0, 232, 158, 100));
      expect(five[4], const Rect.fromLTWH(174, 232, 158, 100));
    });

    test('2 sütunda altı görsel [1 1] [1 1] [2 3] [4 5] [6 6] dizilir', () {
      final rects = narrow.place(6, 212);
      // Yarım genişlik (212 - 12) / 2 = 100.
      expect(rects[0], const Rect.fromLTWH(0, 0, 212, 212));
      expect(rects[1], const Rect.fromLTWH(0, 224, 100, 100));
      expect(rects[2], const Rect.fromLTWH(112, 224, 100, 100));
      expect(rects[3], const Rect.fromLTWH(0, 336, 100, 100));
      expect(rects[4], const Rect.fromLTWH(112, 336, 100, 100));
      expect(rects[5], const Rect.fromLTWH(0, 448, 212, 100));
      expect(narrow.heightOf(rects), 548);
    });

    test(
      'grup altı görselde bir tekrarlanır; yalnız grup başları büyüktür',
      () {
        final rects = wide.place(8, 332);
        expect(rects, hasLength(8));
        expect(rects[6], const Rect.fromLTWH(0, 348, 216, 216));
        expect(rects[7], const Rect.fromLTWH(232, 348, 100, 216));
        expect(
          [for (var i = 0; i < 8; i++) wide.isFeatured(i)],
          [true, false, false, false, false, false, true, false],
        );
        expect(wide.place(0, 332), isEmpty);
        expect(wide.heightOf(const []), 0);
      },
    );
  });
}
