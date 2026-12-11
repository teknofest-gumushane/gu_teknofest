import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/projects/view/admin_project_form_view.dart';
import 'package:gu_teknofest/features/admin/projects/view/admin_projects_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_list_row.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_project_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

const _liveProjects = [
  ProjectModel(
    id: 'p1',
    name: 'Otonom Araç',
    description: 'Engel algılayan küçük kara aracı prototipi.',
    tags: ['Robotik', 'Otonom'],
    displayOrder: 1,
  ),
  ProjectModel(
    id: 'p2',
    name: 'Kulüp Web Sitesi',
    tags: ['Web'],
    status: ProjectStatus.completed,
    displayOrder: 2,
  ),
];

const _deletedProjects = [
  ProjectModel(
    id: 'p4',
    name: 'Silinmiş Proje',
    description: 'Arşivden geri alınabilir kayıt.',
    tags: ['Robotik'],
    displayOrder: 4,
    isDeleted: true,
  ),
];

void main() {
  late AppLocalizations l10n;
  late FakeProjectRepository fake;

  setUpAll(() async {
    await preloadAdminRoutes();
    l10n = await loadL10n();
  });

  setUp(() async {
    await setUpTestDependencies();
    fake = FakeProjectRepository(const FirebaseSuccess(_liveProjects))
      ..deletedResult = const FirebaseSuccess(_deletedProjects);
    await GetIt.I.unregister<ProjectRepository>();
    GetIt.I.registerSingleton<ProjectRepository>(fake);
  });

  Future<void> pumpAdminProjectsRoute(
    WidgetTester tester, {
    Size size = TfTestSizes.desktop,
  }) async {
    final session = ValueNotifier<SessionState>(
      const SessionState(
        status: AuthStatus.signedIn,
        uid: 'admin-1',
        email: 'yonetici@ornek.test',
        isAdmin: true,
      ),
    );
    final router = AppRouter.create(
      initialLocation: '${AppPaths.admin}/projects',
      session: session,
    );
    addTearDown(() {
      router.dispose();
      session.dispose();
    });
    await tester.pumpRouter(router, size: size);
  }

  group('AdminProjectsView · durumlar', () {
    testWidgets(
      'dolu durumda satırlar, durum, sıra ve etiket rozetleri görünür',
      (
        tester,
      ) async {
        await tester.pumpApp(const Scaffold(body: AdminProjectsView()));

        expect(find.byType(TfListRow), findsNWidgets(2));
        expect(find.text('Otonom Araç'), findsOneWidget);
        expect(
          find.text('Engel algılayan küçük kara aracı prototipi.'),
          findsOneWidget,
        );
        expect(find.text(l10n.adminProjectStatusActive), findsOneWidget);
        expect(find.text(l10n.adminProjectStatusCompleted), findsOneWidget);
        expect(find.text(l10n.formDisplayOrderBadge(1)), findsOneWidget);
        expect(find.text(l10n.formDisplayOrderBadge(2)), findsOneWidget);
        expect(find.text('Robotik'), findsOneWidget);
        expect(find.text('Otonom'), findsOneWidget);
        expect(find.text('Web'), findsOneWidget);

        final secondRow = tester.widget<TfListRow>(
          find.byType(TfListRow).at(1),
        );
        expect(secondRow.subtitle, isNull);
      },
    );

    testWidgets('okuma sürerken TfLoadingState görünür', (tester) async {
      final completer = Completer<FirestoreResult<List<ProjectModel>>>();
      fake.pending = completer;

      await tester.pumpApp(
        const Scaffold(body: AdminProjectsView()),
        settle: false,
      );
      await tester.pump();

      expect(find.byType(TfLoadingState), findsOneWidget);
      expect(find.byType(TfListRow), findsNothing);

      completer.complete(const FirebaseSuccess(_liveProjects));
      await tester.pumpAndSettle();
      expect(find.byType(TfListRow), findsNWidgets(2));
    });

    testWidgets(
      'hata durumunda adminProjectsErrorMessage ve Tekrar dene çalışır',
      (
        tester,
      ) async {
        fake.result = const FirebaseFailure(FirestoreError.unavailable);

        await tester.pumpApp(const Scaffold(body: AdminProjectsView()));

        expect(find.byType(TfErrorState), findsOneWidget);
        expect(find.text(l10n.adminProjectsErrorMessage), findsOneWidget);

        fake.result = const FirebaseSuccess(_liveProjects);
        await tester.tap(find.widgetWithText(TfButton, l10n.commonRetry));
        await tester.pumpAndSettle();

        expect(find.byType(TfErrorState), findsNothing);
        expect(find.byType(TfListRow), findsNWidgets(2));
      },
    );

    testWidgets(
      'boş canlı listede adminProjectsEmptyTitle ve Yeni proje görünür',
      (
        tester,
      ) async {
        fake.result = const FirebaseSuccess([]);

        await tester.pumpApp(const Scaffold(body: AdminProjectsView()));

        expect(find.byType(TfEmptyState), findsOneWidget);
        expect(find.text(l10n.adminProjectsEmptyTitle), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TfEmptyState),
            matching: find.text(l10n.adminProjectsAdd),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('AdminProjectsView · silme, silinenler ve geri alma', () {
    testWidgets(
      'sil onay penceresi açar; onayda kaydı kaldırır ve bildirim gösterir; '
      'hatada kaydı korur',
      (tester) async {
        await tester.pumpApp(const Scaffold(body: AdminProjectsView()));

        // Vazgeç → silmez.
        await tester.tap(
          find.byTooltip(l10n.commonDeleteSemantics('Otonom Araç')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsOneWidget);
        expect(
          find.text(l10n.commonDeleteConfirmTitle('Otonom Araç')),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(TfButton, l10n.commonCancel));
        await tester.pumpAndSettle();
        expect(fake.softDeletedIds, isEmpty);
        expect(find.byType(TfListRow), findsNWidgets(2));

        // Onay + hata → kayıt durur, hata bildirimi çıkar.
        fake.softDeleteResult = const FirebaseFailure(
          FirestoreError.unavailable,
        );
        await tester.tap(
          find.byTooltip(l10n.commonDeleteSemantics('Otonom Araç')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TfButton, l10n.commonDelete));
        await tester.pumpAndSettle();
        expect(find.text(l10n.commonActionFailed), findsOneWidget);
        expect(find.byType(TfListRow), findsNWidgets(2));

        // Onay + başarı → işlem sürerken düğmeler devre dışı, bitince silinir.
        fake.softDeleteResult = const FirebaseSuccess(null);
        final completer = Completer<FirestoreResult<void>>();
        fake.softDeletePending = completer;

        await tester.tap(
          find.byTooltip(l10n.commonDeleteSemantics('Otonom Araç')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TfButton, l10n.commonDelete));
        await tester.pump();
        await tester.pump();

        final editBtn = tester.widget<TfIconButton>(
          find.ancestor(
            of: find.byTooltip(l10n.commonEditSemantics('Otonom Araç')),
            matching: find.byType(TfIconButton),
          ),
        );
        expect(editBtn.onPressed, isNull);

        completer.complete(const FirebaseSuccess(null));
        await tester.pumpAndSettle();

        expect(find.text(l10n.commonDeletedMessage), findsOneWidget);
        expect(find.text('Otonom Araç'), findsNothing);
        expect(find.byType(TfListRow), findsOneWidget);
      },
    );

    testWidgets(
      'Silinenleri göster soluk satır ve Silindi rozeti gösterir; geri al '
      'onaysız çalışır ve boş silinenler mesajını gösterir',
      (tester) async {
        await tester.pumpApp(const Scaffold(body: AdminProjectsView()));

        await tester.tap(find.text(l10n.commonShowDeleted));
        await tester.pumpAndSettle();

        expect(fake.fetchDeletedCount, 1);
        final row = tester.widget<TfListRow>(find.byType(TfListRow));
        expect(row.isMuted, isTrue);
        expect(find.text('Silinmiş Proje'), findsOneWidget);
        expect(find.text(l10n.commonDeletedBadge), findsOneWidget);
        expect(
          find.byTooltip(l10n.commonEditSemantics('Silinmiş Proje')),
          findsNothing,
        );

        // Hata durumu.
        fake.restoreResult = const FirebaseFailure(FirestoreError.unavailable);
        await tester.tap(
          find.byTooltip(l10n.commonRestoreSemantics('Silinmiş Proje')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsNothing);
        expect(find.text(l10n.commonActionFailed), findsOneWidget);
        expect(find.byType(TfListRow), findsOneWidget);

        // Başarı durumu.
        fake.restoreResult = const FirebaseSuccess(null);
        await tester.tap(
          find.byTooltip(l10n.commonRestoreSemantics('Silinmiş Proje')),
        );
        await tester.pumpAndSettle();

        expect(find.text(l10n.commonRestoredMessage), findsOneWidget);
        expect(find.byType(TfEmptyState), findsOneWidget);
        expect(find.text(l10n.adminProjectsDeletedEmptyTitle), findsOneWidget);
      },
    );
  });

  group('AdminProjectsView · gezinme ve genişlikler', () {
    testWidgets(
      'Yeni proje /admin/projects/new ve düzenle /edit rotasına gider',
      (
        tester,
      ) async {
        await pumpAdminProjectsRoute(tester);

        await tester.tap(find.widgetWithText(TfButton, l10n.adminProjectsAdd));
        await tester.pumpAndSettle();

        final createForm = tester.widget<AdminProjectFormView>(
          find.byType(AdminProjectFormView),
        );
        expect(createForm.id, isNull);

        // Listeye geri dön ve düzenleye bas.
        await tester.ensureVisible(
          find.widgetWithText(TfButton, l10n.commonCancel),
        );
        await tester.tap(find.widgetWithText(TfButton, l10n.commonCancel));
        await tester.pumpAndSettle();
        expect(find.byType(AdminProjectsView), findsOneWidget);

        await tester.tap(
          find.byTooltip(l10n.commonEditSemantics('Otonom Araç')),
        );
        await tester.pumpAndSettle();

        final editForm = tester.widget<AdminProjectFormView>(
          find.byType(AdminProjectFormView),
        );
        expect(editForm.id, 'p1');
      },
    );

    for (final size in TfTestSizes.all) {
      testWidgets(
        'on etiketli uzun projeyle taşma yok — ${size.width.toInt()} px',
        (tester) async {
          fake.result = FirebaseSuccess([
            ProjectModel(
              id: 'p-long',
              name:
                  'Gümüşhane Üniversitesi Otonom İnsansız Hava ve Kara Aracı '
                  'Görev Sistemi',
              description:
                  'Çok uzun örnek proje açıklaması; sensör füzyonu, görüntü '
                  'işleme ve yer istasyonu haberleşmesi içerir.',
              tags: [
                for (var i = 1; i <= Limits.tagsMaxCount; i++) 'Etiket $i',
              ],
              displayOrder: 12,
            ),
          ]);

          await tester.pumpApp(
            const Scaffold(body: AdminProjectsView()),
            size: size,
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(TfListRow), findsOneWidget);
        },
      );
    }
  });
}
