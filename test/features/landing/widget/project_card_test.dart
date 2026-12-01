import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/widget/project_card.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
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

  group('ProjectCard', () {
    testWidgets(
      'aktif projede görsel, etiketler, ad ve açıklama çizer; tıklanamaz',
      (tester) async {
        const project = ProjectModel(
          id: 'p1',
          name: 'Otonom Araç',
          description: 'Engel algılayan araç prototipi.',
          tags: ['Robotik', 'Otonom'],
        );

        await tester.pumpApp(const ProjectCard(project: project));

        final card = tester.widget<TfCard>(find.byType(TfCard));
        expect(card.onTap, isNull);
        expect(card.padding, EdgeInsets.zero);

        final image = tester.widget<TfNetworkImage>(
          find.byType(TfNetworkImage),
        );
        expect(image.path, isNull);
        expect(image.placeholderLabel, 'Otonom Araç');
        expect(image.aspectRatio, TfSizes.cardImageAspectRatio);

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
      },
    );

    testWidgets(
      'tamamlanan projede Tamamlandı etiketi en başta görünür',
      (tester) async {
        const project = ProjectModel(
          id: 'p2',
          name: 'Kulüp Web Sitesi',
          description: 'Kulüp tanıtım sitesi.',
          tags: ['Web'],
          status: ProjectStatus.completed,
        );

        await tester.pumpApp(const ProjectCard(project: project));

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
      const project = ProjectModel(
        id: 'p3',
        name: 'Görüntü İşleme',
        imagePath: 'projects/p3/cover.jpg',
      );

      await tester.pumpApp(const ProjectCard(project: project));

      final image = tester.widget<TfNetworkImage>(find.byType(TfNetworkImage));
      expect(image.path, 'projects/p3/cover.jpg');
      expect(image.placeholderLabel, 'Görüntü İşleme');
    });

    testWidgets(
      'etiketsiz ve boşluklu açıklamalı aktif projede boş satır bırakmaz',
      (tester) async {
        const project = ProjectModel(
          id: 'p4',
          name: 'Yalnız Başlık',
          description: '   ',
        );

        await tester.pumpApp(const ProjectCard(project: project));

        expect(find.byType(TfTag), findsNothing);
        expect(
          find.descendant(
            of: find.byType(ProjectCard),
            matching: find.byType(Text),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'etiketsiz tamamlanan projede yalnızca Tamamlandı etiketi görünür ve 320 px taşmaz',
      (tester) async {
        final project = ProjectModel(
          id: 'p5',
          name: 'Çok Uzun Bir Tamamlanan Proje Adı Teknofest Gümüşhane ' * 2,
          description:
              'Dar 320 px ekranda en fazla dört satırla sınırlanması gereken '
                  'uzun açıklama metni. ' *
              4,
          status: ProjectStatus.completed,
        );

        await tester.pumpApp(
          ProjectCard(project: project),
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
