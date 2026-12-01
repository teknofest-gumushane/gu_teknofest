import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/section/projects_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/project_card.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_image_url_repository.dart';
import '../../../fakes/fake_project_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;
  late FakeProjectRepository fake;

  const projectAutonomous = ProjectModel(
    id: 'p1',
    name: 'Örnek Proje: Otonom Araç',
    description: 'İstanbul parkuru için engel algılayan küçük kara aracı.',
    tags: ['Robotik', 'Otonom'],
    displayOrder: 1,
  );
  const projectVision = ProjectModel(
    id: 'p2',
    name: 'Örnek Proje: Görüntü Sınıflandırma',
    description: 'ISPARTA açık veri kümesiyle sağlık modeli denemesi.',
    tags: ['Yapay Zekâ', 'Sağlık'],
    displayOrder: 2,
  );
  const projectWeb = ProjectModel(
    id: 'p3',
    name: 'Örnek Proje: Kulüp Web Sitesi',
    description: 'Etkinlikleri ve projeleri tanıtan web uygulaması.',
    tags: ['Web'],
    status: ProjectStatus.completed,
    displayOrder: 3,
  );

  final sampleProjects = [projectAutonomous, projectVision, projectWeb];

  setUpAll(() async => l10n = await loadL10n());

  Future<void> registerDependencies(
    FirestoreResult<List<ProjectModel>> result,
  ) async {
    await ProjectDependency.reset();
    fake = FakeProjectRepository(result);
    GetIt.I
      ..registerSingleton<ProjectRepository>(fake)
      ..registerSingleton<ImageUrlRepository>(
        FakeImageUrlRepository(const FirebaseSuccess(null)),
      );
    addTearDown(ProjectDependency.reset);
  }

  Widget wrapSection() =>
      const Scaffold(body: SingleChildScrollView(child: ProjectsSection()));

  Finder filterChip(String label) => find.byWidgetPredicate(
    (widget) =>
        widget is TfTag && widget.onSelected != null && widget.label == label,
  );

  group('ProjectsSection · içerik, filtre ve durumlar', () {
    testWidgets(
      'dolu durumda üç kart, Türkçe sıralı çipler ve arama kutusu görünür',
      (tester) async {
        await registerDependencies(FirebaseSuccess(sampleProjects));

        await tester.pumpApp(wrapSection());

        expect(find.byType(TfComingSoon), findsNothing);
        expect(find.text(l10n.projectsEyebrow.trUpper()), findsOneWidget);
        expect(find.text(l10n.projectsTitle), findsOneWidget);
        expect(find.byType(ProjectCard), findsNWidgets(3));
        final searchField = tester.widget<TfTextField>(
          find.byType(TfTextField),
        );
        expect(searchField.label, l10n.projectsSearchLabel);
        expect(searchField.hideLabel, isTrue);
        expect(searchField.hint, l10n.projectsSearchHint);

        // Kartlar repository sırasıyla.
        final cardNames = tester
            .widgetList<ProjectCard>(find.byType(ProjectCard))
            .map((card) => card.project.name)
            .toList();
        expect(cardNames, [
          projectAutonomous.name,
          projectVision.name,
          projectWeb.name,
        ]);

        // Seçilebilir çipler: en başta Tümü, sonra Türkçe alfabetik.
        final chipLabels = tester
            .widgetList<TfTag>(find.byType(TfTag))
            .where((tag) => tag.onSelected != null)
            .map((tag) => tag.label)
            .toList();
        expect(chipLabels, [
          l10n.projectsFilterAll,
          'Otonom',
          'Robotik',
          'Sağlık',
          'Web',
          'Yapay Zekâ',
        ]);

        // Varsayılan seçili çip Tümü.
        expect(
          tester.widget<TfTag>(filterChip(l10n.projectsFilterAll)).selected,
          isTrue,
        );
        expect(tester.widget<TfTag>(filterChip('Robotik')).selected, isFalse);
      },
    );

    testWidgets(
      'etiket çipi tek seçimlidir; Tümü tüm projeleri geri getirir',
      (tester) async {
        await registerDependencies(FirebaseSuccess(sampleProjects));

        await tester.pumpApp(wrapSection());

        await tester.tap(filterChip('Robotik'));
        await tester.pumpAndSettle();

        expect(find.byType(ProjectCard), findsOneWidget);
        expect(find.text(projectAutonomous.name), findsOneWidget);
        expect(find.text(projectWeb.name), findsNothing);
        expect(tester.widget<TfTag>(filterChip('Robotik')).selected, isTrue);
        expect(
          tester.widget<TfTag>(filterChip(l10n.projectsFilterAll)).selected,
          isFalse,
        );

        await tester.tap(filterChip('Web'));
        await tester.pumpAndSettle();

        expect(find.byType(ProjectCard), findsOneWidget);
        expect(find.text(projectWeb.name), findsOneWidget);
        expect(tester.widget<TfTag>(filterChip('Web')).selected, isTrue);
        expect(tester.widget<TfTag>(filterChip('Robotik')).selected, isFalse);

        await tester.tap(filterChip(l10n.projectsFilterAll));
        await tester.pumpAndSettle();

        expect(find.byType(ProjectCard), findsNWidgets(3));
        expect(
          tester.widget<TfTag>(filterChip(l10n.projectsFilterAll)).selected,
          isTrue,
        );
      },
    );

    testWidgets(
      'arama ad ve açıklamada Türkçe duyarlı süzer; temizle butonu sıfırlar',
      (tester) async {
        await registerDependencies(FirebaseSuccess(sampleProjects));

        await tester.pumpApp(wrapSection());

        // Ad alanında eşleşme.
        await tester.enterText(find.byType(TextField), 'kulüp');
        await tester.pumpAndSettle();

        expect(find.byType(ProjectCard), findsOneWidget);
        expect(find.text(projectWeb.name), findsOneWidget);

        // Açıklamada Türkçe İ/i eşleşmesi (baş/son boşluk yok sayılır).
        await tester.enterText(find.byType(TextField), '  İSTANBUL  ');
        await tester.pumpAndSettle();

        expect(find.byType(ProjectCard), findsOneWidget);
        expect(find.text(projectAutonomous.name), findsOneWidget);

        // Açıklamada Türkçe I/ı eşleşmesi.
        await tester.enterText(find.byType(TextField), 'ısparta');
        await tester.pumpAndSettle();

        expect(find.byType(ProjectCard), findsOneWidget);
        expect(find.text(projectVision.name), findsOneWidget);

        // Temizle butonu aramayı boşaltır ve tüm kartlar döner.
        await tester.tap(find.byTooltip(l10n.commonClear));
        await tester.pumpAndSettle();

        expect(find.byType(ProjectCard), findsNWidgets(3));
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty,
        );
      },
    );

    testWidgets('etiket filtresi ve arama birlikte çalışır', (tester) async {
      const secondRobotics = ProjectModel(
        id: 'p4',
        name: 'İnsansız Hava Aracı',
        description: 'Gök görevi için robotik kanatlı araç.',
        tags: ['Robotik'],
        displayOrder: 4,
      );
      await registerDependencies(
        FirebaseSuccess([...sampleProjects, secondRobotics]),
      );

      await tester.pumpApp(wrapSection());

      await tester.tap(filterChip('Robotik'));
      await tester.pumpAndSettle();
      expect(find.byType(ProjectCard), findsNWidgets(2));

      await tester.enterText(find.byType(TextField), 'hava');
      await tester.pumpAndSettle();

      expect(find.byType(ProjectCard), findsOneWidget);
      expect(find.text(secondRobotics.name), findsOneWidget);
    });

    testWidgets(
      'eşleşme yokken filtreler kalır ve Filtreleri temizle her ikisini sıfırlar',
      (tester) async {
        await registerDependencies(FirebaseSuccess(sampleProjects));

        await tester.pumpApp(wrapSection());

        await tester.tap(filterChip('Web'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'eşleşmeyen');
        await tester.pumpAndSettle();

        expect(find.byType(ProjectCard), findsNothing);
        expect(find.byType(TfEmptyState), findsOneWidget);
        expect(find.text(l10n.projectsNoMatchTitle), findsOneWidget);
        expect(find.text(l10n.projectsClearFilters), findsOneWidget);
        expect(find.byType(TfTextField), findsOneWidget);
        expect(filterChip('Web'), findsOneWidget);

        await tester.tap(find.text(l10n.projectsClearFilters));
        await tester.pumpAndSettle();

        expect(find.byType(TfEmptyState), findsNothing);
        expect(find.byType(ProjectCard), findsNWidgets(3));
        expect(
          tester.widget<TfTag>(filterChip(l10n.projectsFilterAll)).selected,
          isTrue,
        );
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty,
        );
      },
    );

    testWidgets(
      'tamamlanan projede Tamamlandı etiketi görünür, aktif projede görünmez',
      (tester) async {
        await registerDependencies(FirebaseSuccess(sampleProjects));

        await tester.pumpApp(wrapSection());

        final completedCard = find.ancestor(
          of: find.text(projectWeb.name),
          matching: find.byType(ProjectCard),
        );
        final activeCard = find.ancestor(
          of: find.text(projectAutonomous.name),
          matching: find.byType(ProjectCard),
        );

        expect(
          find.descendant(
            of: completedCard,
            matching: find.text(l10n.projectsStatusCompleted),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: activeCard,
            matching: find.text(l10n.projectsStatusCompleted),
          ),
          findsNothing,
        );
      },
    );

    testWidgets('hata durumunda TfErrorState görünür ve Tekrar dene çalışır', (
      tester,
    ) async {
      await registerDependencies(
        const FirebaseFailure(FirestoreError.unavailable),
      );

      await tester.pumpApp(wrapSection());

      expect(find.byType(TfErrorState), findsOneWidget);
      expect(find.text(l10n.projectsErrorMessage), findsOneWidget);
      expect(fake.fetchCount, 1);

      fake.result = FirebaseSuccess(sampleProjects);
      await tester.tap(find.text(l10n.commonRetry));
      await tester.pumpAndSettle();

      expect(fake.fetchCount, 2);
      expect(find.byType(TfErrorState), findsNothing);
      expect(find.byType(ProjectCard), findsNWidgets(3));
    });

    testWidgets(
      'yükleniyor durumunda TfLoadingState görünür ve veri gelince doluya geçer',
      (tester) async {
        await registerDependencies(const FirebaseSuccess([]));
        final completer = Completer<FirestoreResult<List<ProjectModel>>>();
        fake.pending = completer;

        await tester.pumpApp(wrapSection(), settle: false);

        expect(find.byType(TfLoadingState), findsOneWidget);

        completer.complete(FirebaseSuccess(sampleProjects));
        await tester.pumpAndSettle();

        expect(find.byType(TfLoadingState), findsNothing);
        expect(find.byType(ProjectCard), findsNWidgets(3));
      },
    );

    testWidgets('hiç proje yokken TfEmptyState görünür; filtre ve arama yok', (
      tester,
    ) async {
      await registerDependencies(const FirebaseSuccess([]));

      await tester.pumpApp(wrapSection());

      expect(find.byType(TfEmptyState), findsOneWidget);
      expect(find.text(l10n.projectsEmptyTitle), findsOneWidget);
      expect(find.byType(TfTag), findsNothing);
      expect(find.byType(TfTextField), findsNothing);
    });

    testWidgets(
      'çipler ve arama klavyeyle gezilir; seçili durum ekran okuyucuya bildirilir',
      (tester) async {
        await registerDependencies(FirebaseSuccess(sampleProjects));
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(wrapSection());

          expect(
            tester.getSemantics(filterChip(l10n.projectsFilterAll)),
            isSemantics(
              label: l10n.projectsFilterAll,
              isButton: true,
              isSelected: true,
              hasSelectedState: true,
              hasTapAction: true,
            ),
          );
          expect(
            find.bySemanticsLabel(
              RegExp(RegExp.escape(l10n.projectsSearchLabel)),
            ),
            findsOneWidget,
          );

          // İlk Tab: Tümü çipi; ikinci Tab: Otonom çipi; Enter ile seçilir.
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();

          expect(
            tester.widget<TfTag>(filterChip('Otonom')).selected,
            isTrue,
          );
          expect(find.byType(ProjectCard), findsOneWidget);
          expect(find.text(projectAutonomous.name), findsOneWidget);

          // Kalan çipleri geçip arama kutusuna Tab ile ulaşılır.
          for (var i = 0; i < 5; i++) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
          }
          expect(
            FocusManager.instance.primaryFocus?.context
                ?.findAncestorWidgetOfExactType<TfTextField>(),
            isNotNull,
          );
        } finally {
          semantics.dispose();
        }
      },
    );
  });

  group('ProjectsSection · responsive düzen, sütunlar ve taşma', () {
    for (final size in [TfTestSizes.desktop, TfTestSizes.wide]) {
      testWidgets(
        '${size.width.toInt()} px masaüstünde filtre ve arama yan yana, ızgara 3 sütunlu',
        (tester) async {
          await registerDependencies(FirebaseSuccess(sampleProjects));

          await tester.pumpApp(wrapSection(), size: size);

          final allChipPos = tester.getTopLeft(
            filterChip(l10n.projectsFilterAll),
          );
          final searchPos = tester.getTopLeft(find.byType(TfTextField));
          expect(allChipPos.dx, lessThan(searchPos.dx));
          expect(allChipPos.dy, searchPos.dy);

          final card0 = tester.getTopLeft(find.byType(ProjectCard).at(0));
          final card1 = tester.getTopLeft(find.byType(ProjectCard).at(1));
          final card2 = tester.getTopLeft(find.byType(ProjectCard).at(2));
          expect(card0.dy, card1.dy);
          expect(card1.dy, card2.dy);
          expect(card0.dx, lessThan(card1.dx));
          expect(card1.dx, lessThan(card2.dx));
        },
      );
    }

    testWidgets('768 px tablette arama altta, ızgara 2 sütunlu', (
      tester,
    ) async {
      await registerDependencies(FirebaseSuccess(sampleProjects));

      await tester.pumpApp(wrapSection(), size: TfTestSizes.tablet);

      final allChipPos = tester.getTopLeft(filterChip(l10n.projectsFilterAll));
      final searchPos = tester.getTopLeft(find.byType(TfTextField));
      expect(searchPos.dy, greaterThan(allChipPos.dy));

      final card0 = tester.getTopLeft(find.byType(ProjectCard).at(0));
      final card1 = tester.getTopLeft(find.byType(ProjectCard).at(1));
      final card2 = tester.getTopLeft(find.byType(ProjectCard).at(2));
      expect(card0.dy, card1.dy);
      expect(card0.dx, lessThan(card1.dx));
      expect(card2.dy, greaterThan(card0.dy));
    });

    testWidgets('320 px mobilde arama altta, ızgara 1 sütunlu', (tester) async {
      await registerDependencies(FirebaseSuccess(sampleProjects));

      await tester.pumpApp(wrapSection(), size: TfTestSizes.mobile);

      final allChipPos = tester.getTopLeft(filterChip(l10n.projectsFilterAll));
      final searchPos = tester.getTopLeft(find.byType(TfTextField));
      expect(searchPos.dy, greaterThan(allChipPos.dy));

      final card0 = tester.getTopLeft(find.byType(ProjectCard).at(0));
      final card1 = tester.getTopLeft(find.byType(ProjectCard).at(1));
      final card2 = tester.getTopLeft(find.byType(ProjectCard).at(2));
      expect(card1.dy, greaterThan(card0.dy));
      expect(card2.dy, greaterThan(card1.dy));
    });

    for (final size in TfTestSizes.all) {
      testWidgets('uzun içerikle taşma yok: ${size.width.toInt()} px', (
        tester,
      ) async {
        final longProject = ProjectModel(
          id: 'long',
          name:
              'Çok Uzun Bir Proje Adı Teknofest Gümüşhane Otonom Sistemi ' * 2,
          description:
              'Dar 320 px ekranda en fazla dört satırla sınırlanıp üç nokta '
                  'ile kısaltılarak taşmadan görünmesi gereken uzun proje '
                  'açıklaması. ' *
              4,
          tags: const [
            'Otonom Sistemler',
            'Yapay Zekâ ve Görüntü İşleme',
            'Gömülü Yazılım',
          ],
          status: ProjectStatus.completed,
        );
        await registerDependencies(
          FirebaseSuccess([
            longProject,
            longProject.copyWith(id: 'long-2', status: ProjectStatus.active),
            longProject.copyWith(id: 'long-3', status: ProjectStatus.active),
          ]),
        );

        await tester.pumpApp(wrapSection(), size: size);

        expect(tester.takeException(), isNull);
        expect(find.byType(ProjectCard), findsNWidgets(3));
      });
    }
  });
}
