import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/widget/project_card.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_image_url_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  Future<void> registerImageRepo() async {
    await ProjectDependency.reset();
    GetIt.I.registerSingleton<ImageUrlRepository>(
      FakeImageUrlRepository(const FirebaseSuccess(null)),
    );
    addTearDown(ProjectDependency.reset);
  }

  const project = ProjectModel(
    id: 'p1',
    name: 'Otonom Araç',
    description: 'Engel algılayan araç prototipi.',
    tags: ['Robotik', 'Otonom'],
  );

  /// Kartın kabı (zemin, gölge, yükselme).
  AnimatedContainer cardBox(WidgetTester tester) =>
      tester.widget<AnimatedContainer>(
        find
            .descendant(
              of: find.byType(ProjectCard),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );

  AnimatedScale imageScale(WidgetTester tester) => tester.widget<AnimatedScale>(
    find.byKey(const ValueKey('project-card-image-scale')),
  );

  Widget sized(Widget child) => Center(
    child: SizedBox(width: TfSizes.projectCardMinWidth, child: child),
  );

  group('ProjectCard', () {
    testWidgets(
      'aktif projede görsel, etiketler, ad ve açıklama çizer; tıklanamaz',
      (tester) async {
        await tester.pumpApp(sized(const ProjectCard(project: project)));

        final image = tester.widget<TfNetworkImage>(
          find.byType(TfNetworkImage),
        );
        expect(image.path, isNull);
        expect(image.placeholderLabel, 'Otonom Araç');
        final media = tester.widget<AspectRatio>(
          find
              .ancestor(
                of: find.byType(TfNetworkImage),
                matching: find.byType(AspectRatio),
              )
              .last,
        );
        expect(media.aspectRatio, TfSizes.cardImageAspectRatio);

        // Görselin altını karartan gradyan.
        final scrim = tester.widget<DecoratedBox>(
          find.byKey(const ValueKey('project-card-scrim')),
        );
        expect(
          (scrim.decoration as BoxDecoration).gradient,
          TfGradients.cardImageScrim,
        );

        expect(find.text(l10n.projectsStatusCompleted), findsNothing);
        expect(find.text('Robotik'), findsOneWidget);
        expect(find.text('Otonom'), findsOneWidget);

        final title = tester.widget<Text>(find.text('Otonom Araç'));
        expect(title.maxLines, 2);
        expect(title.overflow, TextOverflow.ellipsis);

        final description = tester.widget<Text>(
          find.text('Engel algılayan araç prototipi.'),
        );
        expect(description.maxLines, 4);
        expect(description.overflow, TextOverflow.ellipsis);

        // Tıklanamaz: odaklanabilir ya da basılabilir öğe yok.
        for (final type in [GestureDetector, Focus]) {
          expect(
            find.descendant(
              of: find.byType(ProjectCard),
              matching: find.byType(type),
            ),
            findsNothing,
          );
        }
      },
    );

    testWidgets('etiketler koyu bant tonunda mavi hap olarak çizilir', (
      tester,
    ) async {
      await tester.pumpApp(sized(const ProjectCard(project: project)));

      final tags = tester.widgetList<TfTag>(find.byType(TfTag)).toList();
      expect(tags, hasLength(2));
      for (final tag in tags) {
        expect(tag.tone, TfTagTone.band);
        expect(tag.onSelected, isNull);
      }
    });

    testWidgets(
      'numara verilince iki haneli görünür ve ekran okuyucudan gizlenir',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            sized(const ProjectCard(project: project, number: 3)),
          );

          final number = find.byKey(const ValueKey('project-card-number'));
          expect(number, findsOneWidget);
          expect(tester.widget<Text>(number).data, '03');
          expect(find.bySemanticsLabel('03'), findsNothing);
          expect(find.bySemanticsLabel('Otonom Araç'), findsOneWidget);
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('numara verilmezse sıra numarası çizilmez', (tester) async {
      await tester.pumpApp(sized(const ProjectCard(project: project)));

      expect(
        find.byKey(const ValueKey('project-card-number')),
        findsNothing,
      );
    });

    testWidgets(
      'üzerine gelince yükselir, mavi ışır ve görsel yakınlaşır; çıkınca döner',
      (tester) async {
        await tester.pumpApp(sized(const ProjectCard(project: project)));

        expect(cardBox(tester).transform, Matrix4.identity());
        expect(
          (cardBox(tester).decoration! as BoxDecoration).boxShadow,
          isEmpty,
        );
        expect(imageScale(tester).scale, 1);

        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        addTearDown(gesture.removePointer);
        await gesture.addPointer(location: Offset.zero);
        await gesture.moveTo(tester.getCenter(find.byType(ProjectCard)));
        await tester.pumpAndSettle();

        expect(
          cardBox(tester).transform,
          Matrix4.translationValues(0, -TfSizes.cardLift, 0),
        );
        expect(
          (cardBox(tester).decoration! as BoxDecoration).boxShadow,
          TfShadows.bandCardHover,
        );
        expect(imageScale(tester).scale, TfSizes.imageHoverScale);

        await gesture.moveTo(Offset.zero);
        await tester.pumpAndSettle();

        expect(cardBox(tester).transform, Matrix4.identity());
        expect(imageScale(tester).scale, 1);
      },
    );

    testWidgets('hareket azaltılmışsa geçişler anında olur', (tester) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: sized(const ProjectCard(project: project)),
          ),
        ),
      );

      expect(cardBox(tester).duration, Duration.zero);
      expect(imageScale(tester).duration, Duration.zero);
    });

    testWidgets(
      'tamamlanan projede Tamamlandı etiketi en başta görünür',
      (tester) async {
        const completed = ProjectModel(
          id: 'p2',
          name: 'Kulüp Web Sitesi',
          description: 'Kulüp tanıtım sitesi.',
          tags: ['Web'],
          status: ProjectStatus.completed,
        );

        await tester.pumpApp(sized(const ProjectCard(project: completed)));

        final tags = tester
            .widgetList<TfTag>(find.byType(TfTag))
            .map((tag) => tag.label)
            .toList();
        expect(tags, [l10n.projectsStatusCompleted, 'Web']);
      },
    );

    testWidgets('görsel yolu varken TfNetworkImage yolu geçirir', (
      tester,
    ) async {
      await registerImageRepo();
      const withImage = ProjectModel(
        id: 'p3',
        name: 'Görüntü İşleme',
        imagePath: 'projects/p3/cover.jpg',
      );

      await tester.pumpApp(sized(const ProjectCard(project: withImage)));

      final image = tester.widget<TfNetworkImage>(find.byType(TfNetworkImage));
      expect(image.path, 'projects/p3/cover.jpg');
      expect(image.placeholderLabel, 'Görüntü İşleme');
    });

    testWidgets(
      'etiketsiz ve boşluklu açıklamalı aktif projede boş satır bırakmaz',
      (tester) async {
        const bare = ProjectModel(
          id: 'p4',
          name: 'Yalnız Başlık',
          description: '   ',
        );

        await tester.pumpApp(sized(const ProjectCard(project: bare)));

        expect(find.byType(TfTag), findsNothing);
        expect(
          find.descendant(
            of: find.byType(ProjectCard),
            matching: find.byType(Text),
          ),
          findsOneWidget,
        );
        expect(find.text('Yalnız Başlık'), findsOneWidget);
      },
    );

    testWidgets(
      'etiketsiz tamamlanan projede yalnızca Tamamlandı etiketi görünür ve 320 px taşmaz',
      (tester) async {
        final long = ProjectModel(
          id: 'p5',
          name: 'Çok Uzun Bir Tamamlanan Proje Adı Teknofest Gümüşhane ' * 2,
          description:
              'Dar 320 px ekranda en fazla dört satırla sınırlanması gereken '
                  'uzun açıklama metni. ' *
              4,
          status: ProjectStatus.completed,
        );

        await tester.pumpApp(
          SingleChildScrollView(child: ProjectCard(project: long, number: 1)),
          size: TfTestSizes.mobile,
        );

        final tags = tester
            .widgetList<TfTag>(find.byType(TfTag))
            .map((tag) => tag.label)
            .toList();
        expect(tags, [l10n.projectsStatusCompleted]);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
