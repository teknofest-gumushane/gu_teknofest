import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../fakes/fake_image_url_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  const pathA = 'gallery/g01/20261001T100001Z_0000000000000001.jpg';
  const pathB = 'gallery/g02/20261001T100002Z_0000000000000002.jpg';

  group('TfNetworkImage', () {
    late FakeImageUrlRepository repository;

    setUp(() async {
      await ProjectDependency.reset();
      repository = FakeImageUrlRepository(const FirebaseSuccess(null));
      GetIt.I.registerSingleton<ImageUrlRepository>(repository);
    });

    tearDown(ProjectDependency.reset);

    testWidgets('path null ise yer tutucu ikonu çizer ve repository çağırmaz', (
      tester,
    ) async {
      await tester.pumpApp(
        const TfNetworkImage(
          path: null,
          placeholderLabel: 'Örnek Görsel',
          aspectRatio: 1,
        ),
      );

      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.icon, TfIcons.imagePlaceholder);
      expect(repository.callCount, 0);
    });

    testWidgets('path boşsa yer tutucu ikonu çizer ve repository çağırmaz', (
      tester,
    ) async {
      await tester.pumpApp(
        const TfNetworkImage(
          path: '   ',
          placeholderLabel: 'Örnek Görsel',
          aspectRatio: 1,
        ),
      );

      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.icon, TfIcons.imagePlaceholder);
      expect(repository.callCount, 0);
    });

    testWidgets('yol çözülürken yüzey renginde düz kutu gösterir', (
      tester,
    ) async {
      final completer = Completer<StorageResult<String?>>();
      repository.pending = completer;

      await tester.pumpApp(
        const TfNetworkImage(
          path: pathA,
          placeholderLabel: 'Yüklenen Görsel',
          aspectRatio: 1,
        ),
        settle: false,
      );
      await tester.pump();

      expect(find.text('Yüklenen Görsel'), findsNothing);
      expect(find.byType(TfIcon), findsNothing);
      expect(
        tester
            .widgetList<ColoredBox>(find.byType(ColoredBox))
            .any((box) => box.color == TfColors.light.surface),
        isTrue,
      );

      completer.complete(const FirebaseSuccess(null));
      await tester.pumpAndSettle();
      expect(find.text('Yüklenen Görsel'), findsOneWidget);
    });

    testWidgets(
      'adres null ise etiketli kutu çizer; aynı yolda renk kararlı ve tek '
      'çözümleme yapılır',
      (tester) async {
        await tester.pumpApp(
          const Column(
            children: [
              Expanded(
                child: TfNetworkImage(
                  path: pathA,
                  placeholderLabel: 'Örnek Görsel 1',
                ),
              ),
              Expanded(
                child: TfNetworkImage(
                  path: pathA,
                  placeholderLabel: 'Örnek Görsel 1',
                ),
              ),
              Expanded(
                child: TfNetworkImage(
                  path: pathB,
                  placeholderLabel: 'Örnek Görsel 2',
                ),
              ),
            ],
          ),
        );

        expect(find.text('Örnek Görsel 1'), findsNWidgets(2));
        expect(find.text('Örnek Görsel 2'), findsOneWidget);
        expect(repository.callCount, 2);

        final palette = [
          TfColors.light.brandPurple,
          TfColors.light.primary,
          TfColors.light.deep,
          TfColors.light.accent,
        ];
        final boxes = tester
            .widgetList<ColoredBox>(
              find.descendant(
                of: find.byType(TfNetworkImage),
                matching: find.byType(ColoredBox),
              ),
            )
            .toList();
        expect(boxes, hasLength(3));
        expect(boxes[0].color, boxes[1].color);
        expect(palette, contains(boxes[0].color));
        expect(palette, contains(boxes[2].color));
      },
    );

    testWidgets('adres doluysa o adresle NetworkImage çizer', (tester) async {
      const resolvedUrl = 'https://example.com/photo.jpg';
      repository.result = const FirebaseSuccess(resolvedUrl);

      await tester.pumpApp(
        const TfNetworkImage(
          path: pathA,
          placeholderLabel: 'Ağ Görseli',
          aspectRatio: 1,
        ),
        settle: false,
      );
      await tester.pump();
      await tester.pump();

      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);
      final image = tester.widget<Image>(imageFinder);
      expect(image.image, isA<NetworkImage>());
      expect((image.image as NetworkImage).url, resolvedUrl);
    });

    testWidgets('çözme hatasında hata ikonu gösterir', (tester) async {
      repository.result = const FirebaseFailure(StorageError.unknown);

      await tester.pumpApp(
        const TfNetworkImage(
          path: pathA,
          placeholderLabel: 'Hatalı Görsel',
          aspectRatio: 1,
        ),
      );

      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.icon, TfIcons.error);
    });

    testWidgets('semanticLabel verilince etiket bildirilir, yoksa gizlenir', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpApp(
          const TfNetworkImage(
            path: pathA,
            placeholderLabel: 'Etiket',
            semanticLabel: 'Kulüp atölye fotoğrafı',
            aspectRatio: 1,
          ),
        );

        final labeledFinder = find.bySemanticsLabel('Kulüp atölye fotoğrafı');
        expect(labeledFinder, findsOneWidget);
        final node = tester.getSemantics(labeledFinder);
        expect(node.flagsCollection.isImage, isTrue);

        await tester.pumpApp(
          const TfNetworkImage(
            path: pathB,
            placeholderLabel: 'Süs Görsel',
            aspectRatio: 1,
          ),
        );

        expect(find.bySemanticsLabel('Süs Görsel'), findsNothing);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('borderRadius verilince köşeler ClipRRect ile kırpılır', (
      tester,
    ) async {
      await tester.pumpApp(
        const TfNetworkImage(
          path: pathA,
          placeholderLabel: 'Köşeli',
          aspectRatio: 1,
          borderRadius: TfRadius.lgAll,
        ),
      );

      final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(clip.borderRadius, TfRadius.lgAll);
    });

    testWidgets('path güncellenince yeni yol çözülür', (tester) async {
      await tester.pumpApp(
        const TfNetworkImage(
          path: pathA,
          placeholderLabel: 'İlk Görsel',
          aspectRatio: 1,
        ),
      );
      expect(repository.requestedPaths, [pathA]);

      await tester.pumpApp(
        const TfNetworkImage(
          path: pathB,
          placeholderLabel: 'İkinci Görsel',
          aspectRatio: 1,
        ),
      );
      expect(repository.requestedPaths, [pathA, pathB]);
      expect(find.text('İkinci Görsel'), findsOneWidget);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('aspectRatio: 1 ile taşma yok — $size', (tester) async {
        await tester.pumpApp(
          const SingleChildScrollView(
            child: TfNetworkImage(
              path: pathA,
              placeholderLabel:
                  'Çok uzun bir görsel başlığı taşmadan iki satırda kesilir',
              aspectRatio: 1,
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
