import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/widget/gallery_tile.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_image_url_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

const _item = GalleryItemModel(
  id: 'g01',
  imagePath: 'gallery/g01/20261001T100001Z_0000000000000001.jpg',
  title: 'Robot kontrol kartı',
  description: 'Çizgi izleyen robot için kart.',
  displayOrder: 1,
);

const ValueKey<String> _captionKey = ValueKey('gallery_caption');
const ValueKey<String> _actionKey = ValueKey('gallery_caption_action');

void main() {
  Future<void> registerImageRepo() async {
    await ProjectDependency.reset();
    GetIt.I.registerSingleton<ImageUrlRepository>(
      FakeImageUrlRepository(const FirebaseSuccess(null)),
    );
    addTearDown(ProjectDependency.reset);
  }

  /// Karoyu sabit boyutlu bir kutuda (mozaikteki gibi) çizer.
  Widget host(
    VoidCallback onOpen, {
    GalleryItemModel item = _item,
    bool featured = false,
    Size box = const Size(300, 220),
  }) => Center(
    child: SizedBox(
      width: box.width,
      height: box.height,
      child: GalleryTile(item: item, featured: featured, onOpen: onOpen),
    ),
  );

  BoxDecoration decorationOf(WidgetTester tester) {
    final container = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(GalleryTile),
        matching: find.byType(AnimatedContainer),
      ),
    );
    return container.decoration! as BoxDecoration;
  }

  double imageScaleOf(WidgetTester tester) => tester
      .widget<AnimatedScale>(
        find.ancestor(
          of: find.byType(TfNetworkImage),
          matching: find.byType(AnimatedScale),
        ),
      )
      .scale;

  group('GalleryTile', () {
    testWidgets('görseli kutuyu doldurur; ekran okuyucuya başlığıyla tek '
        'buton olarak bildirilir', (tester) async {
      await registerImageRepo();
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpApp(host(() {}));

        expect(
          tester.getSize(find.byType(TfNetworkImage)),
          const Size(300, 220),
        );
        final node = tester.getSemantics(find.bySemanticsLabel(_item.title));
        expect(node.flagsCollection.isButton, isTrue);
        expect(
          tester.widget<TfNetworkImage>(find.byType(TfNetworkImage)).path,
          _item.imagePath,
        );
      } finally {
        handle.dispose();
      }
    });

    testWidgets('masaüstünde fareyle üzerine gelince şerit, büyütme rozeti, '
        'ışıma ve görsel yakınlaşması belirir; ayrılınca kaybolur', (
      tester,
    ) async {
      await registerImageRepo();
      await tester.pumpApp(host(() {}), size: TfTestSizes.wide);

      expect(find.byKey(_captionKey), findsNothing);
      expect(decorationOf(tester).boxShadow, isNull);
      expect(imageScaleOf(tester), 1);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await tester.pump();
      await gesture.moveTo(tester.getCenter(find.byType(GalleryTile)));
      await tester.pumpAndSettle();

      expect(find.byKey(_captionKey), findsOneWidget);
      expect(find.byKey(_actionKey), findsOneWidget);
      expect(
        tester
            .widget<TfIcon>(
              find.descendant(
                of: find.byKey(_actionKey),
                matching: find.byType(TfIcon),
              ),
            )
            .icon,
        TfIcons.expand,
      );
      expect(
        find.descendant(
          of: find.byKey(_captionKey),
          matching: find.text(_item.title),
        ),
        findsOneWidget,
      );
      expect(decorationOf(tester).boxShadow, TfShadows.tileHover);
      expect(imageScaleOf(tester), TfSizes.imageHoverScale);

      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(find.byKey(_captionKey), findsNothing);
      expect(decorationOf(tester).boxShadow, isNull);
      expect(imageScaleOf(tester), 1);
    });

    for (final size in [TfTestSizes.mobile, TfTestSizes.tablet]) {
      testWidgets(
        '${size.width.toInt()} px dar ekranda şerit hep görünür, rozet yok',
        (tester) async {
          await registerImageRepo();
          await tester.pumpApp(
            host(() {}, box: const Size(280, 150)),
            size: size,
          );

          expect(find.byKey(_captionKey), findsOneWidget);
          expect(find.byKey(_actionKey), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('Tab ile odaklanınca beyaz odak çerçevesi ve şerit belirir; '
        'Enter ve Space açar', (tester) async {
      await registerImageRepo();
      var opened = 0;
      await tester.pumpApp(host(() => opened++), size: TfTestSizes.wide);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(find.byKey(_captionKey), findsOneWidget);
      final container = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(GalleryTile),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final border =
          (container.foregroundDecoration! as BoxDecoration).border! as Border;
      expect(border.top.width, TfSizes.focusRing);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(opened, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(opened, 2);
    });

    testWidgets('dokunulunca onOpen çağrılır', (tester) async {
      await registerImageRepo();
      var opened = 0;
      await tester.pumpApp(host(() => opened++));

      await tester.tap(find.byType(GalleryTile));
      await tester.pump();

      expect(opened, 1);
    });

    testWidgets('büyük karoda başlık daha büyük ve birkaç satıra sarılır; '
        'küçük karoda tek satır', (tester) async {
      await registerImageRepo();
      const longItem = GalleryItemModel(
        id: 'g-long',
        imagePath: 'gallery/g01/20261001T100001Z_0000000000000001.jpg',
        title:
            'Çok uzun bir galeri başlığı karoda taşmadan, üç noktayla '
            'kesilerek görünmeli ve düzeni bozmamalı',
        displayOrder: 1,
      );

      await tester.pumpApp(
        host(() {}, item: longItem, featured: true),
        size: TfTestSizes.mobile,
      );
      Finder captionText() => find.descendant(
        of: find.byKey(_captionKey),
        matching: find.text(longItem.title),
      );
      final featuredText = tester.widget<Text>(captionText());
      expect(featuredText.maxLines, 3);
      expect(tester.takeException(), isNull);

      await tester.pumpApp(
        host(() {}, item: longItem, box: const Size(140, 120)),
        size: TfTestSizes.mobile,
      );
      final smallText = tester.widget<Text>(captionText());
      expect(smallText.maxLines, 1);
      expect(smallText.overflow, TextOverflow.ellipsis);
      expect(
        smallText.style!.fontSize,
        lessThan(featuredText.style!.fontSize!),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('başlık boşsa şerit hiç çizilmez', (tester) async {
      await registerImageRepo();
      const untitled = GalleryItemModel(
        id: 'g-empty',
        imagePath: 'gallery/g01/20261001T100001Z_0000000000000001.jpg',
        title: '  ',
        displayOrder: 1,
      );

      await tester.pumpApp(
        host(() {}, item: untitled),
        size: TfTestSizes.mobile,
      );

      expect(find.byKey(_captionKey), findsNothing);
    });
  });
}
