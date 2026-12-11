import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/gallery/view/admin_gallery_item_form_view.dart';
import 'package:gu_teknofest/features/admin/gallery/view/admin_gallery_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_image_batch_progress.dart';
import 'package:gu_teknofest/product/widget/tf_list_row.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_gallery_repository.dart';
import '../../../../fakes/fake_image_file_picker.dart';
import '../../../../fakes/fake_image_upload_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

const _liveItems = [
  GalleryItemModel(
    id: 'g1',
    imagePath: 'gallery/g1/1.jpg',
    title: 'Atölye Günü',
    description: 'Takım hazırlık fotoğrafı.',
  ),
  GalleryItemModel(
    id: 'g2',
    imagePath: 'gallery/g2/2.jpg',
    displayOrder: 2,
  ),
];

const _deletedItems = [
  GalleryItemModel(
    id: 'g3',
    imagePath: 'gallery/g3/3.jpg',
    title: 'Silinmiş Görsel',
    displayOrder: 3,
    isDeleted: true,
  ),
];

Finder _addButton(AppLocalizations l10n) =>
    find.widgetWithText(TfButton, l10n.adminGalleryAdd);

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
    fake = FakeGalleryRepository(const FirebaseSuccess(_liveItems))
      ..deletedResult = const FirebaseSuccess(_deletedItems);
    await GetIt.I.unregister<GalleryRepository>();
    GetIt.I.registerSingleton<GalleryRepository>(fake);
    picker = FakeImageFilePicker();
    await registerFakeImageFilePicker(picker);
    upload = FakeImageUploadRepository();
    await GetIt.I.unregister<ImageUploadRepository>();
    GetIt.I.registerSingleton<ImageUploadRepository>(upload);
  });

  Future<void> pumpAdminGalleryRoute(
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
      initialLocation: '${AppPaths.admin}/gallery',
      session: session,
    );
    addTearDown(() {
      router.dispose();
      session.dispose();
    });
    await tester.pumpRouter(router, size: size);
  }

  bool isFocusedAncestor(WidgetTester tester, Finder finder) {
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

  group('AdminGalleryView · durumlar', () {
    testWidgets(
      'dolu durumda önizleme, başlık (boşsa Başlıksız görsel), sıra rozeti ve '
      'Görsel ekle butonu görünür; eski bilgi satırı yoktur',
      (tester) async {
        await tester.pumpApp(const Scaffold(body: AdminGalleryView()));

        expect(_addButton(l10n), findsOneWidget);
        expect(find.text(l10n.adminGalleryEmptyDescription), findsNothing);
        expect(find.byType(TfImageBatchProgress), findsNothing);
        expect(find.byType(TfListRow), findsNWidgets(2));
        expect(find.byType(TfNetworkImage), findsNWidgets(2));
        expect(find.text('Takım hazırlık fotoğrafı.'), findsOneWidget);
        expect(find.text(l10n.formDisplayOrderBadge(0)), findsOneWidget);
        expect(find.text(l10n.formDisplayOrderBadge(2)), findsOneWidget);

        final firstRow = tester.widget<TfListRow>(find.byType(TfListRow).at(0));
        expect(firstRow.title, 'Atölye Günü');
        expect(firstRow.subtitle, 'Takım hazırlık fotoğrafı.');

        final secondRow = tester.widget<TfListRow>(
          find.byType(TfListRow).at(1),
        );
        expect(secondRow.title, l10n.adminGalleryUntitled);
        expect(secondRow.subtitle, isNull);

        final firstThumb = tester.widget<TfNetworkImage>(
          find.byType(TfNetworkImage).at(0),
        );
        expect(firstThumb.path, 'gallery/g1/1.jpg');
        expect(firstThumb.placeholderLabel, 'Atölye Günü');
        expect(firstThumb.aspectRatio, TfSizes.galleryAspectRatio);
        expect(firstThumb.borderRadius, TfRadius.smAll);
        expect(firstThumb.semanticLabel, isNull);

        final secondThumb = tester.widget<TfNetworkImage>(
          find.byType(TfNetworkImage).at(1),
        );
        expect(secondThumb.placeholderLabel, l10n.adminGalleryUntitled);
        expect(secondThumb.semanticLabel, isNull);
      },
    );

    testWidgets('okuma sürerken TfLoadingState görünür', (tester) async {
      final completer = Completer<FirestoreResult<List<GalleryItemModel>>>();
      fake.pending = completer;

      await tester.pumpApp(
        const Scaffold(body: AdminGalleryView()),
        settle: false,
      );
      await tester.pump();

      expect(find.byType(TfLoadingState), findsOneWidget);
      expect(find.byType(TfListRow), findsNothing);

      completer.complete(const FirebaseSuccess(_liveItems));
      await tester.pumpAndSettle();
      expect(find.byType(TfListRow), findsNWidgets(2));
    });

    testWidgets(
      'hata durumunda adminGalleryErrorMessage ve Tekrar dene çalışır',
      (tester) async {
        fake.result = const FirebaseFailure(FirestoreError.unavailable);

        await tester.pumpApp(const Scaffold(body: AdminGalleryView()));

        expect(find.byType(TfErrorState), findsOneWidget);
        expect(find.text(l10n.adminGalleryErrorMessage), findsOneWidget);

        fake.result = const FirebaseSuccess(_liveItems);
        await tester.tap(find.widgetWithText(TfButton, l10n.commonRetry));
        await tester.pumpAndSettle();

        expect(find.byType(TfErrorState), findsNothing);
        expect(find.byType(TfListRow), findsNWidgets(2));
      },
    );

    testWidgets(
      'boş canlı listede adminGalleryEmptyTitle ve yeni açıklama görünür',
      (tester) async {
        fake.result = const FirebaseSuccess([]);

        await tester.pumpApp(const Scaffold(body: AdminGalleryView()));

        final empty = tester.widget<TfEmptyState>(find.byType(TfEmptyState));
        expect(empty.title, l10n.adminGalleryEmptyTitle);
        expect(empty.description, l10n.adminGalleryEmptyDescription);
        expect(empty.actionLabel, isNull);
      },
    );
  });

  group('AdminGalleryView · görsel ekleme', () {
    testWidgets(
      'Görsel ekle → ilerleme listesi → özet bildirimi; bitince liste '
      'kapatılabilir',
      (tester) async {
        picker.images = [
          samplePng(name: 'atolye.png'),
          sampleJpeg(name: 'yaris.jpg'),
        ];
        final completer = Completer<StorageResult<String>>();
        upload.pending = completer;
        await tester.pumpApp(const Scaffold(body: AdminGalleryView()));

        await tester.tap(_addButton(l10n));
        await tester.pump();
        await tester.pump();

        final progress = tester.widget<TfImageBatchProgress>(
          find.byType(TfImageBatchProgress),
        );
        expect(progress.entries.map((entry) => entry.status), [
          ImageBatchStatus.uploading,
          ImageBatchStatus.pending,
        ]);
        expect(progress.onClose, isNull);
        expect(tester.widget<TfButton>(_addButton(l10n)).isLoading, isTrue);

        completer.complete(
          FirebaseSuccess(
            const ImageOwner.gallery(
              'gorsel-taslak',
            ).pathFor(FakeImageUploadRepository.defaultFileName),
          ),
        );
        await tester.pumpAndSettle();

        expect(fake.createdItems, hasLength(2));
        expect(find.text(l10n.imageBatchSummary(2, 0).trim()), findsOneWidget);
        final done = tester.widget<TfImageBatchProgress>(
          find.byType(TfImageBatchProgress),
        );
        expect(
          done.entries.map((entry) => entry.status),
          everyElement(ImageBatchStatus.done),
        );
        expect(done.onClose, isNotNull);

        await tester.tap(find.byTooltip(l10n.commonClose));
        await tester.pumpAndSettle();
        expect(find.byType(TfImageBatchProgress), findsNothing);
      },
    );
  });

  group('AdminGalleryView · silme, silinenler ve geri alma', () {
    testWidgets(
      'sil onay penceresi açar (başlıksızda Başlıksız görsel); onayda siler, '
      'hatada korur',
      (tester) async {
        await tester.pumpApp(const Scaffold(body: AdminGalleryView()));

        // Başlıksız kayıt için onay penceresinde Başlıksız görsel görünür;
        // Vazgeç silmez.
        await tester.tap(
          find.byTooltip(l10n.commonDeleteSemantics(l10n.adminGalleryUntitled)),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsOneWidget);
        expect(
          find.text(l10n.commonDeleteConfirmTitle(l10n.adminGalleryUntitled)),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(TfButton, l10n.commonCancel));
        await tester.pumpAndSettle();
        expect(fake.softDeletedIds, isEmpty);

        // Onay + hata → kayıt korunur, hata bildirimi çıkar.
        fake.softDeleteResult = const FirebaseFailure(
          FirestoreError.unavailable,
        );
        await tester.tap(
          find.byTooltip(l10n.commonDeleteSemantics('Atölye Günü')),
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
          find.byTooltip(l10n.commonDeleteSemantics('Atölye Günü')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TfButton, l10n.commonDelete));
        await tester.pump();
        await tester.pump();

        final editBtn = tester.widget<TfIconButton>(
          find.ancestor(
            of: find.byTooltip(l10n.commonEditSemantics('Atölye Günü')),
            matching: find.byType(TfIconButton),
          ),
        );
        expect(editBtn.onPressed, isNull);

        completer.complete(const FirebaseSuccess(null));
        await tester.pumpAndSettle();

        expect(find.text(l10n.commonDeletedMessage), findsOneWidget);
        expect(find.byType(TfListRow), findsOneWidget);
      },
    );

    testWidgets(
      'Silinenleri göster soluk satır ve Silindi rozeti gösterir; geri al '
      'onaysız çalışır ve boş silinenler mesajını gösterir',
      (tester) async {
        await tester.pumpApp(const Scaffold(body: AdminGalleryView()));

        await tester.tap(find.text(l10n.commonShowDeleted));
        await tester.pumpAndSettle();

        expect(fake.fetchDeletedCount, 1);
        expect(_addButton(l10n), findsNothing);
        final row = tester.widget<TfListRow>(find.byType(TfListRow));
        expect(row.isMuted, isTrue);
        expect(find.text(l10n.commonDeletedBadge), findsOneWidget);
        expect(
          find.byTooltip(l10n.commonEditSemantics('Silinmiş Görsel')),
          findsNothing,
        );

        // Hata durumu.
        fake.restoreResult = const FirebaseFailure(FirestoreError.unavailable);
        await tester.tap(
          find.byTooltip(l10n.commonRestoreSemantics('Silinmiş Görsel')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsNothing);
        expect(find.text(l10n.commonActionFailed), findsOneWidget);
        expect(find.byType(TfListRow), findsOneWidget);

        // Başarı durumu.
        fake.restoreResult = const FirebaseSuccess(null);
        await tester.tap(
          find.byTooltip(l10n.commonRestoreSemantics('Silinmiş Görsel')),
        );
        await tester.pumpAndSettle();

        expect(find.text(l10n.commonRestoredMessage), findsOneWidget);
        expect(find.byType(TfEmptyState), findsOneWidget);
        expect(find.text(l10n.adminGalleryDeletedEmptyTitle), findsOneWidget);
      },
    );
  });

  group('AdminGalleryView · gezinme, erişilebilirlik ve genişlikler', () {
    testWidgets('düzenle düğmesi /admin/gallery/:id/edit sayfasına gider', (
      tester,
    ) async {
      await pumpAdminGalleryRoute(tester);

      await tester.tap(find.byTooltip(l10n.commonEditSemantics('Atölye Günü')));
      await tester.pumpAndSettle();

      final form = tester.widget<AdminGalleryItemFormView>(
        find.byType(AdminGalleryItemFormView),
      );
      expect(form.id, 'g1');
    });

    testWidgets(
      'Tab sırası Silinenleri göster, Görsel ekle ve satır düğmeleri; '
      'önizleme ekran okuyucuda ayrı öğe değildir',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(const Scaffold(body: AdminGalleryView()));

          // Önizleme ExcludeSemantics ile sarılıdır; kendi Semantics düğümünü
          // oluşturmaz, satır düğümüyle aynı kimliği paylaşır ve görsel
          // bayrağı taşımaz.
          final thumbFinder = find.byType(TfNetworkImage).first;
          expect(
            find.descendant(
              of: thumbFinder,
              matching: find.byType(ExcludeSemantics),
            ),
            findsOneWidget,
          );
          final thumbSemantics = tester.getSemantics(thumbFinder);
          final rowSemantics = tester.getSemantics(
            find.byType(TfListRow).first,
          );
          expect(thumbSemantics.id, rowSemantics.id);
          expect(thumbSemantics.flagsCollection.isImage, isFalse);

          // İlk odaklanabilir öğe Silinenleri göster, ardından Görsel ekle,
          // sonra 1. satır düzenle ve sil düğmeleri.
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(isFocusedAncestor(tester, find.byType(TfSwitch)), isTrue);

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(isFocusedAncestor(tester, _addButton(l10n)), isTrue);

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            isFocusedAncestor(
              tester,
              find.byWidgetPredicate(
                (w) =>
                    w is TfIconButton &&
                    w.label == l10n.commonEditSemantics('Atölye Günü'),
              ),
            ),
            isTrue,
          );

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            isFocusedAncestor(
              tester,
              find.byWidgetPredicate(
                (w) =>
                    w is TfIconButton &&
                    w.label == l10n.commonDeleteSemantics('Atölye Günü'),
              ),
            ),
            isTrue,
          );
        } finally {
          semantics.dispose();
        }
      },
    );

    for (final size in TfTestSizes.all) {
      testWidgets(
        'uzun başlık, açıklama ve yükleme satırıyla taşma yok — '
        '${size.width.toInt()} px',
        (tester) async {
          fake.result = const FirebaseSuccess([
            GalleryItemModel(
              id: 'g-long',
              imagePath: 'gallery/g-long/hero.jpg',
              title:
                  'Gümüşhane Üniversitesi Teknofest Kulübü Otonom Araç '
                  'Yarışması Hazırlık Kampı',
              description:
                  'Çok uzun galeri fotoğraf açıklaması; takım üyeleriyle '
                  'atölyede yürütülen mekanik, elektronik ve yazılım testleri.',
              displayOrder: 15,
            ),
          ]);

          picker.images = [
            samplePng(
              name:
                  'gumushane-universitesi-teknofest-otonom-arac-yarismasi-'
                  'hazirlik-kampi-final-fotografi.png',
            ),
          ];
          upload.result = const FirebaseFailure(StorageError.sizeLimit);

          await tester.pumpApp(
            const Scaffold(body: AdminGalleryView()),
            size: size,
          );
          await tester.tap(_addButton(l10n));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.byType(TfListRow), findsOneWidget);
          expect(find.byType(TfImageBatchProgress), findsOneWidget);
        },
      );
    }
  });
}
