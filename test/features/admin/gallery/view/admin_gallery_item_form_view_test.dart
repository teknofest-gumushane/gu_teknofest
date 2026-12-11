import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/gallery/view/admin_gallery_item_form_view.dart';
import 'package:gu_teknofest/features/admin/gallery/view/admin_gallery_view.dart';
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
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_gallery_repository.dart';
import '../../../../fakes/fake_image_file_picker.dart';
import '../../../../fakes/fake_image_upload_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

const _existingItems = [
  GalleryItemModel(
    id: 'g1',
    imagePath: 'gallery/g1/hero.jpg',
    title: 'Atölye Günü',
    description: 'Takım hazırlık fotoğrafı.',
    displayOrder: 2,
  ),
  GalleryItemModel(
    id: 'g2',
    imagePath: 'gallery/g2/2.jpg',
    displayOrder: 5,
  ),
];

Finder _fieldByLabel(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is TfTextField && w.label == label),
  matching: find.byType(TextField),
);

void main() {
  late AppLocalizations l10n;
  late FakeGalleryRepository fake;
  late FakeImageFilePicker picker;
  late FakeImageUploadRepository upload;

  setUpAll(() async {
    await preloadAdminRoutes();
    l10n = await loadL10n();
  });

  setUp(() async {
    await setUpTestDependencies();
    fake = FakeGalleryRepository(const FirebaseSuccess(_existingItems));
    await GetIt.I.unregister<GalleryRepository>();
    GetIt.I.registerSingleton<GalleryRepository>(fake);
    picker = FakeImageFilePicker(image: samplePng());
    await registerFakeImageFilePicker(picker);
    upload = FakeImageUploadRepository();
    await GetIt.I.unregister<ImageUploadRepository>();
    GetIt.I.registerSingleton<ImageUploadRepository>(upload);
  });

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

  group('AdminGalleryItemFormView · yükleme durumları', () {
    testWidgets(
      'yüklenirken TfLoadingState, hata durumunda Tekrar dene çalışır',
      (tester) async {
        final completer = Completer<FirestoreResult<List<GalleryItemModel>>>();
        fake.pending = completer;

        await tester.pumpApp(
          const Scaffold(body: AdminGalleryItemFormView(id: 'g1')),
          settle: false,
        );
        await tester.pump();
        expect(find.byType(TfLoadingState), findsOneWidget);

        completer.complete(const FirebaseFailure(FirestoreError.unavailable));
        await tester.pumpAndSettle();

        expect(find.byType(TfErrorState), findsOneWidget);
        expect(find.text(l10n.commonLoadFailed), findsOneWidget);

        fake.result = const FirebaseSuccess(_existingItems);
        await tester.tap(find.widgetWithText(TfButton, l10n.commonRetry));
        await tester.pumpAndSettle();

        expect(find.byType(TfErrorState), findsNothing);
        expect(find.text(l10n.adminGalleryFormEditTitle), findsOneWidget);
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.adminGalleryFormTitle))
              .controller
              ?.text,
          'Atölye Günü',
        );
      },
    );

    testWidgets(
      'bilinmeyen kimlikte commonRecordNotFound görünür ve Listeye dön çalışır',
      (tester) async {
        await pumpRoute(tester, '${AppPaths.admin}/gallery/yok/edit');

        expect(find.byType(TfEmptyState), findsOneWidget);
        expect(find.text(l10n.commonRecordNotFound), findsOneWidget);

        await tester.tap(find.widgetWithText(TfButton, l10n.commonBackToList));
        await tester.pumpAndSettle();
        expect(find.byType(AdminGalleryView), findsOneWidget);
      },
    );

    testWidgets('mevcut alanlar ve görsel alanı (kaldır düğmesi yok) dolar', (
      tester,
    ) async {
      await tester.pumpApp(
        const Scaffold(body: AdminGalleryItemFormView(id: 'g1')),
      );

      expect(find.text(l10n.adminGalleryFormEditTitle), findsOneWidget);
      expect(
        tester
            .widget<TextField>(_fieldByLabel(l10n.adminGalleryFormTitle))
            .controller
            ?.text,
        'Atölye Günü',
      );
      expect(
        tester
            .widget<TextField>(_fieldByLabel(l10n.formDescription))
            .controller
            ?.text,
        'Takım hazırlık fotoğrafı.',
      );
      expect(
        tester
            .widget<TextField>(_fieldByLabel(l10n.formDisplayOrder))
            .controller
            ?.text,
        '2',
      );
      final field = tester.widget<TfImageUploadField>(
        find.byType(TfImageUploadField),
      );
      expect(field.owner, const ImageOwner.gallery('g1'));
      expect(field.path, 'gallery/g1/hero.jpg');
      expect(field.label, l10n.adminGalleryFormImage);
      expect(field.placeholderLabel, 'Atölye Günü');
      expect(field.aspectRatio, TfSizes.galleryAspectRatio);
      expect(field.allowRemove, isFalse);
      expect(find.text(l10n.imageUploadChange), findsOneWidget);
      expect(find.text(l10n.imageUploadRemove), findsNothing);
      expect(
        tester.widget<TfNetworkImage>(find.byType(TfNetworkImage)).path,
        'gallery/g1/hero.jpg',
      );
    });
  });

  group('AdminGalleryItemFormView · doğrulama, kaydetme, vazgeç ve klavye', () {
    testWidgets(
      'geçersiz sıra hata gösterir, ilk hatalı alana odaklanır ve repository '
      'çağrılmaz',
      (tester) async {
        await tester.pumpApp(
          const Scaffold(body: AdminGalleryItemFormView(id: 'g1')),
        );

        await tester.enterText(_fieldByLabel(l10n.formDisplayOrder), 'abc');
        await tester.ensureVisible(
          find.widgetWithText(TfButton, l10n.commonSave),
        );
        await tester.tap(find.widgetWithText(TfButton, l10n.commonSave));
        await tester.pump();

        expect(find.text(l10n.formErrorInvalidFormat), findsOneWidget);
        expect(fake.savedItems, isEmpty);

        final orderField = tester.widget<TfTextField>(
          find.byWidgetPredicate(
            (w) => w is TfTextField && w.label == l10n.formDisplayOrder,
          ),
        );
        expect(orderField.focusNode?.hasFocus, isTrue);

        // Düzenleme hatayı temizler.
        await tester.enterText(_fieldByLabel(l10n.formDisplayOrder), '3');
        await tester.pump();
        expect(find.text(l10n.formErrorInvalidFormat), findsNothing);
      },
    );

    testWidgets(
      'geçerli kaydet savedItems yazar, /admin/gallery rotasına döner, '
      'listeyi yeniden okur ve Kaydedildi gösterir',
      (tester) async {
        await pumpRoute(tester, '${AppPaths.admin}/gallery/g1/edit');
        final fetchesBefore = fake.fetchCount;

        await tester.enterText(
          _fieldByLabel(l10n.adminGalleryFormTitle),
          '  Final Sunumu  ',
        );
        await tester.enterText(_fieldByLabel(l10n.formDescription), '   ');
        await tester.enterText(_fieldByLabel(l10n.formDisplayOrder), '6');

        await tester.ensureVisible(
          find.widgetWithText(TfButton, l10n.commonSave),
        );
        await tester.tap(find.widgetWithText(TfButton, l10n.commonSave));
        await tester.pumpAndSettle();

        expect(fake.savedItems, hasLength(1));
        expect(fake.savedItems.single.id, 'g1');
        expect(fake.savedItems.single.imagePath, 'gallery/g1/hero.jpg');
        expect(fake.savedItems.single.title, 'Final Sunumu');
        expect(fake.savedItems.single.description, isNull);
        expect(fake.savedItems.single.displayOrder, 6);
        expect(find.byType(AdminGalleryView), findsOneWidget);
        expect(fake.fetchCount, greaterThan(fetchesBefore));
        expect(find.text(l10n.commonSaved), findsOneWidget);
      },
    );

    testWidgets(
      'görseli değiştir: yükleme sürerken Kaydet kapalı; kaydet yeni yolu '
      'yazar',
      (tester) async {
        final completer = Completer<StorageResult<String>>();
        upload.pending = completer;
        await pumpRoute(tester, '${AppPaths.admin}/gallery/g1/edit');

        await tester.tap(find.text(l10n.imageUploadChange));
        await tester.pump();
        await tester.pump();

        final saveButton = find.widgetWithText(TfButton, l10n.commonSave);
        expect(tester.widget<TfButton>(saveButton).onPressed, isNull);

        final newPath = const ImageOwner.gallery(
          'g1',
        ).pathFor(FakeImageUploadRepository.defaultFileName);
        completer.complete(FirebaseSuccess(newPath));
        await tester.pumpAndSettle();

        expect(upload.calls.single.owner, const ImageOwner.gallery('g1'));
        expect(
          tester
              .widget<TfImageUploadField>(find.byType(TfImageUploadField))
              .path,
          newPath,
        );
        expect(tester.widget<TfButton>(saveButton).onPressed, isNotNull);

        await tester.ensureVisible(saveButton);
        await tester.tap(saveButton);
        await tester.pumpAndSettle();

        expect(fake.savedItems.single.id, 'g1');
        expect(fake.savedItems.single.imagePath, newPath);
        expect(find.byType(AdminGalleryView), findsOneWidget);
      },
    );

    testWidgets(
      'kayıt hatasında sayfada kalınır, commonSaveFailed görünür ve değerler '
      'korunur',
      (tester) async {
        fake.saveResult = const FirebaseFailure(FirestoreError.unavailable);
        await pumpRoute(tester, '${AppPaths.admin}/gallery/g1/edit');

        await tester.enterText(
          _fieldByLabel(l10n.adminGalleryFormTitle),
          'Korumalı Başlık',
        );

        await tester.ensureVisible(
          find.widgetWithText(TfButton, l10n.commonSave),
        );
        await tester.tap(find.widgetWithText(TfButton, l10n.commonSave));
        await tester.pumpAndSettle();

        expect(find.byType(AdminGalleryItemFormView), findsOneWidget);
        expect(find.text(l10n.commonSaveFailed), findsOneWidget);
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.adminGalleryFormTitle))
              .controller
              ?.text,
          'Korumalı Başlık',
        );
      },
    );

    testWidgets('Vazgeç kaydetmeden /admin/gallery listesine döner', (
      tester,
    ) async {
      await pumpRoute(tester, '${AppPaths.admin}/gallery/g1/edit');

      await tester.ensureVisible(
        find.widgetWithText(TfButton, l10n.commonCancel),
      );
      await tester.tap(find.widgetWithText(TfButton, l10n.commonCancel));
      await tester.pumpAndSettle();

      expect(fake.savedItems, isEmpty);
      expect(find.byType(AdminGalleryView), findsOneWidget);
    });

    testWidgets('Tab sırası tablo sırası, ardından Vazgeç ve Kaydet gelir', (
      tester,
    ) async {
      await tester.pumpApp(
        const Scaffold(body: AdminGalleryItemFormView(id: 'g1')),
      );

      await tester.tap(_fieldByLabel(l10n.adminGalleryFormTitle));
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

      expect(isFocusedField(l10n.adminGalleryFormTitle), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(isFocusedField(l10n.formDescription), isTrue);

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
        'uzun başlık ve açıklamayla taşma yok — ${size.width.toInt()} px',
        (tester) async {
          fake.result = FirebaseSuccess([
            GalleryItemModel(
              id: 'g-long',
              imagePath: 'gallery/g-long/hero.jpg',
              title:
                  'Gümüşhane Üniversitesi Teknofest Kulübü Otonom Araç '
                  'Yarışması Hazırlık Kampı',
              description: 'Uzun galeri fotoğraf açıklaması satırı. ' * 8,
              displayOrder: 15,
            ),
          ]);

          await tester.pumpApp(
            const Scaffold(body: AdminGalleryItemFormView(id: 'g-long')),
            size: size,
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(TfNetworkImage), findsOneWidget);
        },
      );
    }
  });
}
