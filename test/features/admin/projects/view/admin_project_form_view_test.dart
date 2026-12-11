import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/projects/view/admin_project_form_view.dart';
import 'package:gu_teknofest/features/admin/projects/view/admin_projects_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_image_upload_field.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_image_file_picker.dart';
import '../../../../fakes/fake_image_upload_repository.dart';
import '../../../../fakes/fake_project_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

const _existingProjects = [
  ProjectModel(
    id: 'p1',
    name: 'Otonom Araç',
    description: 'Engel algılayan prototip.',
    imagePath: 'projects/p1/hero.jpg',
    tags: ['Robotik', 'Otonom'],
    displayOrder: 1,
  ),
  ProjectModel(
    id: 'p2',
    name: 'Kulüp Web Sitesi',
    tags: ['Web'],
    status: ProjectStatus.completed,
    displayOrder: 3,
  ),
];

Finder _fieldByLabel(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is TfTextField && w.label == label),
  matching: find.byType(TextField),
);

void main() {
  late AppLocalizations l10n;
  late FakeProjectRepository fake;
  late FakeImageFilePicker picker;
  late FakeImageUploadRepository upload;

  setUpAll(() async {
    await preloadAdminRoutes();
    l10n = await loadL10n();
  });

  setUp(() async {
    await setUpTestDependencies();
    fake = FakeProjectRepository(const FirebaseSuccess(_existingProjects));
    await GetIt.I.unregister<ProjectRepository>();
    GetIt.I.registerSingleton<ProjectRepository>(fake);
    picker = FakeImageFilePicker(image: samplePng());
    await registerFakeImageFilePicker(picker);
    upload = FakeImageUploadRepository();
    await GetIt.I.unregister<ImageUploadRepository>();
    GetIt.I.registerSingleton<ImageUploadRepository>(upload);
  });

  TfButton saveButton(WidgetTester tester) =>
      tester.widget<TfButton>(find.widgetWithText(TfButton, l10n.commonSave));

  Future<void> pumpRoute(
    WidgetTester tester,
    String initialLocation, {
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
      initialLocation: initialLocation,
      session: session,
    );
    addTearDown(() {
      router.dispose();
      session.dispose();
    });
    await tester.pumpRouter(router, size: size);
  }

  group('AdminProjectFormView · yükleme durumları', () {
    testWidgets(
      'yüklenirken TfLoadingState, hata durumunda Tekrar dene çalışır',
      (
        tester,
      ) async {
        final completer = Completer<FirestoreResult<List<ProjectModel>>>();
        fake.pending = completer;

        await tester.pumpApp(
          const Scaffold(body: AdminProjectFormView()),
          settle: false,
        );
        await tester.pump();
        expect(find.byType(TfLoadingState), findsOneWidget);

        completer.complete(const FirebaseFailure(FirestoreError.unavailable));
        await tester.pumpAndSettle();

        expect(find.byType(TfErrorState), findsOneWidget);
        expect(find.text(l10n.commonLoadFailed), findsOneWidget);

        fake.result = const FirebaseSuccess(_existingProjects);
        await tester.tap(find.widgetWithText(TfButton, l10n.commonRetry));
        await tester.pumpAndSettle();

        expect(find.byType(TfErrorState), findsNothing);
        expect(find.text(l10n.adminProjectFormCreateTitle), findsOneWidget);
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.formDisplayOrder))
              .controller
              ?.text,
          '4',
        );
      },
    );

    testWidgets(
      'bilinmeyen kimlikte commonRecordNotFound görünür ve Listeye dön çalışır',
      (tester) async {
        await pumpRoute(tester, '${AppPaths.admin}/projects/yok/edit');

        expect(find.byType(TfEmptyState), findsOneWidget);
        expect(find.text(l10n.commonRecordNotFound), findsOneWidget);

        await tester.tap(find.widgetWithText(TfButton, l10n.commonBackToList));
        await tester.pumpAndSettle();
        expect(find.byType(AdminProjectsView), findsOneWidget);
      },
    );

    testWidgets(
      'düzenleme modunda mevcut alanlar, etiketler ve görsel alanı dolar',
      (tester) async {
        await tester.pumpApp(
          const Scaffold(body: AdminProjectFormView(id: 'p1')),
        );

        expect(find.text(l10n.adminProjectFormEditTitle), findsOneWidget);
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.adminProjectFormName))
              .controller
              ?.text,
          'Otonom Araç',
        );
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.formDescription))
              .controller
              ?.text,
          'Engel algılayan prototip.',
        );
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.formDisplayOrder))
              .controller
              ?.text,
          '1',
        );
        expect(find.text('Robotik'), findsOneWidget);
        expect(find.text('Otonom'), findsOneWidget);
        expect(find.byType(TfImageUploadField), findsOneWidget);
        expect(find.text(l10n.adminProjectFormImage), findsOneWidget);
        expect(find.text(l10n.formImageUploadLater), findsNothing);

        final field = tester.widget<TfImageUploadField>(
          find.byType(TfImageUploadField),
        );
        expect(field.owner, const ImageOwner.project('p1'));
        expect(field.allowRemove, isTrue);

        final preview = tester.widget<TfNetworkImage>(
          find.byType(TfNetworkImage),
        );
        expect(preview.path, 'projects/p1/hero.jpg');
        expect(preview.aspectRatio, TfSizes.cardImageAspectRatio);
      },
    );
  });

  group('AdminProjectFormView · kapak görseli', () {
    testWidgets('görsel seçilince önizleme yeni yolla görünür', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminProjectFormView()));
      expect(find.byType(TfNetworkImage), findsNothing);

      await tester.tap(find.text(l10n.imageUploadPick));
      await tester.pumpAndSettle();

      final expected = ImageOwner.project(
        fake.nextId,
      ).pathFor(FakeImageUploadRepository.defaultFileName);
      expect(picker.pickCount, 1);
      expect(upload.calls.single.owner, ImageOwner.project(fake.nextId));
      expect(
        tester.widget<TfNetworkImage>(find.byType(TfNetworkImage)).path,
        expected,
      );
    });

    testWidgets('yükleme sürerken Kaydet devre dışı', (tester) async {
      final completer = Completer<StorageResult<String>>();
      upload.pending = completer;
      await tester.pumpApp(const Scaffold(body: AdminProjectFormView()));
      expect(saveButton(tester).onPressed, isNotNull);

      await tester.tap(find.text(l10n.imageUploadPick));
      await tester.pump();
      expect(saveButton(tester).onPressed, isNull);

      completer.complete(
        FirebaseSuccess(
          ImageOwner.project(
            fake.nextId,
          ).pathFor(FakeImageUploadRepository.defaultFileName),
        ),
      );
      await tester.pumpAndSettle();
      expect(saveButton(tester).onPressed, isNotNull);
    });

    testWidgets('Görseli kaldır önizlemeyi boşaltır', (tester) async {
      await tester.pumpApp(
        const Scaffold(body: AdminProjectFormView(id: 'p1')),
      );
      expect(find.byType(TfNetworkImage), findsOneWidget);

      await tester.tap(find.text(l10n.imageUploadRemove));
      await tester.pumpAndSettle();

      expect(find.byType(TfNetworkImage), findsNothing);
      expect(find.text(l10n.imageUploadEmpty), findsOneWidget);
      expect(find.text(l10n.imageUploadRemove), findsNothing);
    });
  });

  group('AdminProjectFormView · etiket, durum ve doğrulama', () {
    testWidgets(
      'etiket alanında Enter ekler ve alanı temizler; kaldır düğmesi siler',
      (tester) async {
        await tester.pumpApp(const Scaffold(body: AdminProjectFormView()));

        final tagInput = _fieldByLabel(l10n.adminProjectFormTags);
        await tester.enterText(tagInput, '  Yapay Zekâ ');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();

        expect(find.text('Yapay Zekâ'), findsOneWidget);
        expect(tester.widget<TextField>(tagInput).controller?.text, isEmpty);

        // Odak etiket alanında kalır.
        final tagTf = tester.widget<TfTextField>(
          find.byWidgetPredicate(
            (w) => w is TfTextField && w.label == l10n.adminProjectFormTags,
          ),
        );
        expect(tagTf.focusNode?.hasFocus, isTrue);

        // Kaldır düğmesi etiketi siler.
        await tester.ensureVisible(
          find.byTooltip(l10n.adminProjectFormRemoveTag('Yapay Zekâ')),
        );
        await tester.tap(
          find.byTooltip(l10n.adminProjectFormRemoveTag('Yapay Zekâ')),
        );
        await tester.pump();
        expect(find.text('Yapay Zekâ'), findsNothing);
      },
    );

    testWidgets('durum seçimi Semantics(selected) taşır ve değişir', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(const Scaffold(body: AdminProjectFormView()));

        expect(
          tester.getSemantics(
            find.widgetWithText(TfTag, l10n.adminProjectStatusActive),
          ),
          isSemantics(
            label: l10n.adminProjectStatusActive,
            isButton: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );
        expect(
          tester.getSemantics(
            find.widgetWithText(TfTag, l10n.adminProjectStatusCompleted),
          ),
          isSemantics(
            label: l10n.adminProjectStatusCompleted,
            isButton: true,
            isSelected: false,
            hasTapAction: true,
          ),
        );

        await tester.ensureVisible(
          find.widgetWithText(TfTag, l10n.adminProjectStatusCompleted),
        );
        await tester.tap(
          find.widgetWithText(TfTag, l10n.adminProjectStatusCompleted),
        );
        await tester.pump();

        expect(
          tester.getSemantics(
            find.widgetWithText(TfTag, l10n.adminProjectStatusCompleted),
          ),
          isSemantics(
            label: l10n.adminProjectStatusCompleted,
            isButton: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('boş kaydet hata gösterir ve ilk hatalı alana odaklanır', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminProjectFormView()));

      await tester.ensureVisible(
        find.widgetWithText(TfButton, l10n.commonSave),
      );
      await tester.tap(find.widgetWithText(TfButton, l10n.commonSave));
      await tester.pump();

      expect(find.text(l10n.formErrorRequired), findsOneWidget);
      expect(fake.createdItems, isEmpty);

      final nameField = tester.widget<TfTextField>(
        find.byWidgetPredicate(
          (w) => w is TfTextField && w.label == l10n.adminProjectFormName,
        ),
      );
      expect(nameField.focusNode?.hasFocus, isTrue);
    });
  });

  group('AdminProjectFormView · kaydetme, hata, vazgeç, klavye ve taşma', () {
    testWidgets(
      'geçerli kaydet createdItems yazar, /admin/projects rotasına döner, '
      'listeyi yeniden okur ve Kaydedildi gösterir',
      (tester) async {
        await pumpRoute(tester, '${AppPaths.admin}/projects/new');
        final fetchesBefore = fake.fetchCount;

        await tester.enterText(
          _fieldByLabel(l10n.adminProjectFormName),
          'İHA Sistemi',
        );
        await tester.enterText(
          _fieldByLabel(l10n.formDescription),
          'Otonom uçuş projesi.',
        );
        await tester.enterText(
          _fieldByLabel(l10n.adminProjectFormTags),
          'Havacılık',
        );
        await tester.ensureVisible(
          find.widgetWithText(TfButton, l10n.adminProjectFormAddTag),
        );
        await tester.tap(
          find.widgetWithText(TfButton, l10n.adminProjectFormAddTag),
        );
        await tester.pump();

        await tester.ensureVisible(
          find.widgetWithText(TfButton, l10n.commonSave),
        );
        await tester.tap(find.widgetWithText(TfButton, l10n.commonSave));
        await tester.pumpAndSettle();

        expect(fake.createdItems, hasLength(1));
        expect(fake.createdItems.single.id, fake.nextId);
        expect(fake.createdItems.single.name, 'İHA Sistemi');
        expect(fake.createdItems.single.tags, const ['Havacılık']);
        expect(fake.createdItems.single.displayOrder, 4);
        expect(find.byType(AdminProjectsView), findsOneWidget);
        expect(fake.fetchCount, greaterThan(fetchesBefore));
        expect(find.text(l10n.commonSaved), findsOneWidget);
      },
    );

    testWidgets(
      'kayıt hatasında sayfada kalınır, commonSaveFailed görünür ve etiketler '
      'korunur',
      (tester) async {
        fake.createResult = const FirebaseFailure(FirestoreError.unavailable);
        await pumpRoute(tester, '${AppPaths.admin}/projects/new');

        await tester.enterText(
          _fieldByLabel(l10n.adminProjectFormName),
          'Roket Projesi',
        );
        await tester.enterText(
          _fieldByLabel(l10n.adminProjectFormTags),
          'Roket',
        );
        await tester.ensureVisible(
          find.widgetWithText(TfButton, l10n.adminProjectFormAddTag),
        );
        await tester.tap(
          find.widgetWithText(TfButton, l10n.adminProjectFormAddTag),
        );
        await tester.pump();

        await tester.ensureVisible(
          find.widgetWithText(TfButton, l10n.commonSave),
        );
        await tester.tap(find.widgetWithText(TfButton, l10n.commonSave));
        await tester.pumpAndSettle();

        expect(find.byType(AdminProjectFormView), findsOneWidget);
        expect(find.text(l10n.commonSaveFailed), findsOneWidget);
        expect(find.text('Roket'), findsOneWidget);
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.adminProjectFormName))
              .controller
              ?.text,
          'Roket Projesi',
        );
      },
    );

    testWidgets('Vazgeç kaydetmeden /admin/projects listesine döner', (
      tester,
    ) async {
      await pumpRoute(tester, '${AppPaths.admin}/projects/new');

      await tester.ensureVisible(
        find.widgetWithText(TfButton, l10n.commonCancel),
      );
      await tester.tap(find.widgetWithText(TfButton, l10n.commonCancel));
      await tester.pumpAndSettle();

      expect(fake.createdItems, isEmpty);
      expect(find.byType(AdminProjectsView), findsOneWidget);
    });

    testWidgets('Tab sırası tablo sırası, ardından Vazgeç ve Kaydet gelir', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminProjectFormView()));

      await tester.tap(_fieldByLabel(l10n.adminProjectFormName));
      await tester.pump();

      bool isFocusedField(String label) => tester
          .widget<TfTextField>(
            find.byWidgetPredicate((w) => w is TfTextField && w.label == label),
          )
          .focusNode!
          .hasFocus;

      bool isFocusedAncestor(Finder finder) {
        final focused = primaryFocus?.context;
        if (focused == null) return false;
        final target = tester.element(finder);
        if (focused == target) return true;
        var found = false;
        focused.visitAncestorElements((ancestor) {
          if (ancestor == target) {
            found = true;
            return false;
          }
          return true;
        });
        return found;
      }

      expect(isFocusedField(l10n.adminProjectFormName), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(isFocusedField(l10n.formDescription), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(isFocusedField(l10n.adminProjectFormTags), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        isFocusedAncestor(
          find.widgetWithText(TfButton, l10n.adminProjectFormAddTag),
        ),
        isTrue,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        isFocusedAncestor(
          find.widgetWithText(TfTag, l10n.adminProjectStatusActive),
        ),
        isTrue,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        isFocusedAncestor(
          find.widgetWithText(TfTag, l10n.adminProjectStatusCompleted),
        ),
        isTrue,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(isFocusedField(l10n.formDisplayOrder), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        isFocusedAncestor(find.widgetWithText(TfButton, l10n.commonCancel)),
        isTrue,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        isFocusedAncestor(find.widgetWithText(TfButton, l10n.commonSave)),
        isTrue,
      );
    });

    for (final size in TfTestSizes.all) {
      testWidgets(
        'on etiketli ve görselli uzun projeyle taşma yok — '
        '${size.width.toInt()} px',
        (tester) async {
          fake.result = FirebaseSuccess([
            ProjectModel(
              id: 'p-long',
              name: 'Gümüşhane Üniversitesi Otonom İnsansız Hava ve Kara Aracı',
              description: 'Uzun proje açıklaması satırı. ' * 8,
              imagePath: 'projects/p-long/hero.jpg',
              tags: [
                'Gümüşhane Üniversitesi Robotik',
                for (var i = 2; i <= Limits.tagsMaxCount; i++) 'Etiket $i',
              ],
              status: ProjectStatus.completed,
              displayOrder: 7,
            ),
          ]);

          await tester.pumpApp(
            const Scaffold(body: AdminProjectFormView(id: 'p-long')),
            size: size,
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(TfNetworkImage), findsOneWidget);
        },
      );
    }
  });
}
