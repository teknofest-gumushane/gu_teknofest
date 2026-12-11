import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/events/view/admin_event_form_view.dart';
import 'package:gu_teknofest/features/admin/events/view/admin_events_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_image_batch_progress.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_event_repository.dart';
import '../../../../fakes/fake_image_file_picker.dart';
import '../../../../fakes/fake_image_upload_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

final _existingEvents = [
  EventModel(
    id: 'e1',
    name: 'Kulüp buluşması',
    description: 'Dönem planı konuşulur.',
    // İstanbul 18 Şubat 2027, 16:00.
    eventTime: DateTime.utc(2027, 2, 18, 13),
    location: 'Gümüşhane',
    place: 'Konferans salonu',
    images: const [
      EventImageModel(path: 'events/e1/a.jpg', title: 'Sahne'),
      EventImageModel(path: 'events/e1/b.jpg'),
    ],
  ),
];

/// Taslak kimliğe yüklenen görselin fake yolu.
final String _draftPath = const ImageOwner.event(
  'etkinlik-taslak',
).pathFor(FakeImageUploadRepository.defaultFileName);

Finder _fieldByLabel(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is TfTextField && w.label == label),
  matching: find.byType(TextField),
);

Finder _imageTitleFields(AppLocalizations l10n) =>
    _fieldByLabel(l10n.adminEventFormImageTitle);

String _fieldText(WidgetTester tester, String label) =>
    tester.widget<TextField>(_fieldByLabel(label)).controller!.text;

bool _isFocusedField(WidgetTester tester, String label) => tester
    .widget<TfTextField>(
      find.byWidgetPredicate((w) => w is TfTextField && w.label == label),
    )
    .focusNode!
    .hasFocus;

bool _isFocusedAncestor(WidgetTester tester, Finder finder) {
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

void main() {
  late AppLocalizations l10n;
  late FakeEventRepository fake;
  late FakeImageFilePicker picker;
  late FakeImageUploadRepository upload;

  setUpAll(() async {
    await preloadAdminRoutes();
    l10n = await loadL10n();
  });

  setUp(() async {
    await setUpTestDependencies();
    fake = FakeEventRepository(FirebaseSuccess(_existingEvents));
    await GetIt.I.unregister<EventRepository>();
    GetIt.I.registerSingleton<EventRepository>(fake);
    picker = FakeImageFilePicker();
    await registerFakeImageFilePicker(picker);
    upload = FakeImageUploadRepository();
    await GetIt.I.unregister<ImageUploadRepository>();
    GetIt.I.registerSingleton<ImageUploadRepository>(upload);
  });

  Future<GoRouter> pumpRoute(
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
    return router;
  }

  String currentPath(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.path;

  Future<void> tapButton(WidgetTester tester, String label) async {
    final finder = find.widgetWithText(TfButton, label);
    await tester.ensureVisible(finder);
    await tester.tap(finder);
  }

  Future<void> confirmPicker(WidgetTester tester) async {
    final ok = MaterialLocalizations.of(
      tester.element(find.byType(Dialog)),
    ).okButtonLabel;
    await tester.tap(find.text(ok));
    await tester.pumpAndSettle();
  }

  group('AdminEventFormView · doğrulama', () {
    testWidgets('boş kaydet üç hata gösterir ve odak ilk hatalı alana gider', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminEventFormView()));

      await tapButton(tester, l10n.commonSave);
      await tester.pump();

      expect(find.text(l10n.formErrorRequired), findsNWidgets(3));
      expect(fake.savedItems, isEmpty);
      expect(_isFocusedField(tester, l10n.adminEventFormName), isTrue);

      // Ad geçerliyse odak tarih seçici düğmesine gider.
      await tester.enterText(
        _fieldByLabel(l10n.adminEventFormName),
        'Kulüp buluşması',
      );
      await tapButton(tester, l10n.commonSave);
      await tester.pump();

      expect(find.text(l10n.formErrorRequired), findsNWidgets(2));
      expect(
        _isFocusedAncestor(
          tester,
          find.widgetWithText(TfButton, l10n.adminEventFormPickDate),
        ),
        isTrue,
      );
      expect(fake.savedItems, isEmpty);
    });
  });

  group('AdminEventFormView · kaydetme ve vazgeç', () {
    testWidgets(
      'seçicilerle doldurup kaydet taslak kimlikle createdItems yazar, '
      '/admin/events adresine döner, listeyi yeniden okur ve Kaydedildi '
      'gösterir',
      (tester) async {
        final router = await pumpRoute(tester, '${AppPaths.admin}/events/new');
        final fetchesBefore = fake.fetchCount;

        await tester.enterText(
          _fieldByLabel(l10n.adminEventFormName),
          '  Yeni buluşma  ',
        );

        await tapButton(tester, l10n.adminEventFormPickDate);
        await tester.pumpAndSettle();
        await tester.tap(find.text('20'));
        await tester.pump();
        await confirmPicker(tester);
        expect(find.text('20 Kasım 2026'), findsOneWidget);

        await tapButton(tester, l10n.adminEventFormPickTime);
        await tester.pumpAndSettle();
        await confirmPicker(tester);
        expect(find.text('12:00'), findsOneWidget);

        await tapButton(tester, l10n.commonSave);
        await tester.pumpAndSettle();

        expect(fake.savedItems, isEmpty);
        final sent = fake.createdItems.single;
        expect(sent.id, 'etkinlik-taslak');
        expect(sent.name, 'Yeni buluşma');
        // İstanbul 20 Kasım 2026 12:00 → 09:00Z.
        expect(sent.eventTime, DateTime.utc(2026, 11, 20, 9));
        expect(currentPath(router), '${AppPaths.admin}/events');
        expect(find.byType(AdminEventsView), findsOneWidget);
        expect(fake.fetchCount, greaterThan(fetchesBefore));
        expect(find.text(l10n.commonSaved), findsOneWidget);
      },
    );

    testWidgets(
      'kayıt hatasında sayfada kalınır, commonSaveFailed görünür ve değerler '
      'korunur',
      (tester) async {
        fake.saveResult = const FirebaseFailure(FirestoreError.unavailable);
        final router = await pumpRoute(
          tester,
          '${AppPaths.admin}/events/e1/edit',
        );

        await tester.enterText(
          _fieldByLabel(l10n.adminEventFormName),
          'Güncel buluşma',
        );
        await tapButton(tester, l10n.commonSave);
        await tester.pumpAndSettle();

        expect(fake.savedItems, hasLength(1));
        expect(currentPath(router), '${AppPaths.admin}/events/e1/edit');
        expect(find.byType(AdminEventFormView), findsOneWidget);
        expect(find.text(l10n.commonSaveFailed), findsOneWidget);
        expect(
          _fieldText(tester, l10n.adminEventFormName),
          'Güncel buluşma',
        );
        expect(find.text('18 Şubat 2027'), findsOneWidget);
      },
    );

    testWidgets('Vazgeç kaydetmeden /admin/events adresine döner', (
      tester,
    ) async {
      final router = await pumpRoute(tester, '${AppPaths.admin}/events/new');

      await tester.enterText(
        _fieldByLabel(l10n.adminEventFormName),
        'Kaydedilmeyecek',
      );
      await tapButton(tester, l10n.commonCancel);
      await tester.pumpAndSettle();

      expect(fake.savedItems, isEmpty);
      expect(fake.createdItems, isEmpty);
      expect(currentPath(router), '${AppPaths.admin}/events');
      expect(find.byType(AdminEventsView), findsOneWidget);
    });
  });

  group('AdminEventFormView · yükleme durumları', () {
    testWidgets('düzenleme adresinde alanlar kayıttan dolar', (tester) async {
      await pumpRoute(tester, '${AppPaths.admin}/events/e1/edit');

      expect(find.text(l10n.adminEventFormEditTitle), findsOneWidget);
      expect(_fieldText(tester, l10n.adminEventFormName), 'Kulüp buluşması');
      expect(
        _fieldText(tester, l10n.formDescription),
        'Dönem planı konuşulur.',
      );
      expect(_fieldText(tester, l10n.adminEventFormLocation), 'Gümüşhane');
      expect(
        _fieldText(tester, l10n.adminEventFormPlace),
        'Konferans salonu',
      );
      expect(find.text('18 Şubat 2027'), findsOneWidget);
      expect(find.text('16:00'), findsOneWidget);
    });

    testWidgets(
      'bilinmeyen kimlikte commonRecordNotFound görünür ve Listeye dön çalışır',
      (tester) async {
        final router = await pumpRoute(
          tester,
          '${AppPaths.admin}/events/yok/edit',
        );

        expect(find.byType(TfEmptyState), findsOneWidget);
        expect(find.text(l10n.commonRecordNotFound), findsOneWidget);

        await tester.tap(find.widgetWithText(TfButton, l10n.commonBackToList));
        await tester.pumpAndSettle();
        expect(currentPath(router), '${AppPaths.admin}/events');
        expect(find.byType(AdminEventsView), findsOneWidget);
      },
    );

    testWidgets(
      'yüklenirken TfLoadingState, yükleme hatasında commonLoadFailed ve '
      'Tekrar dene yeniden okur',
      (tester) async {
        final completer = Completer<FirestoreResult<List<EventModel>>>();
        fake.pending = completer;

        await tester.pumpApp(
          const Scaffold(body: AdminEventFormView(id: 'e1')),
          settle: false,
        );
        await tester.pump();
        expect(find.byType(TfLoadingState), findsOneWidget);

        completer.complete(const FirebaseFailure(FirestoreError.unavailable));
        await tester.pumpAndSettle();

        expect(find.byType(TfErrorState), findsOneWidget);
        expect(find.text(l10n.commonLoadFailed), findsOneWidget);

        final fetchesBefore = fake.fetchCount;
        await tester.tap(find.widgetWithText(TfButton, l10n.commonRetry));
        await tester.pumpAndSettle();

        expect(fake.fetchCount, fetchesBefore + 1);
        expect(find.byType(TfErrorState), findsNothing);
        expect(_fieldText(tester, l10n.adminEventFormName), 'Kulüp buluşması');
      },
    );
  });

  group('AdminEventFormView · görseller', () {
    testWidgets('düzenlemede her görsel bir satırdır: önizleme ve alanlar', (
      tester,
    ) async {
      await pumpRoute(tester, '${AppPaths.admin}/events/e1/edit');

      expect(find.text(l10n.adminEventFormImages), findsOneWidget);
      expect(find.text(l10n.adminEventFormImagesEmpty), findsNothing);
      expect(_imageTitleFields(l10n), findsNWidgets(2));
      expect(
        _fieldByLabel(l10n.adminEventFormImageDescription),
        findsNWidgets(2),
      );
      final previews = tester
          .widgetList<TfNetworkImage>(find.byType(TfNetworkImage))
          .toList();
      expect(previews.map((image) => image.path), [
        'events/e1/a.jpg',
        'events/e1/b.jpg',
      ]);
      expect(previews.map((image) => image.placeholderLabel), [
        'Sahne',
        l10n.adminEventFormImageLabel(2),
      ]);
      expect(
        tester
            .widget<TextField>(_imageTitleFields(l10n).first)
            .controller!
            .text,
        'Sahne',
      );
      expect(
        find.widgetWithText(TfButton, l10n.imageUploadRemove),
        findsNWidgets(2),
      );
      expect(
        find.bySemanticsLabel(l10n.adminEventFormRemoveImage(2)),
        findsOneWidget,
      );
    });

    testWidgets('yeni etkinlikte görsel yoksa boş metni görünür', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminEventFormView()));

      expect(find.text(l10n.adminEventFormImagesEmpty), findsOneWidget);
      expect(_imageTitleFields(l10n), findsNothing);
      expect(fake.newIdCount, 1);
    });

    testWidgets(
      'Görsel ekle → ilerleme ve yüklenirken Kaydet kapalı → yeni satır; '
      'başlık yazınca kayıtta',
      (tester) async {
        picker.images = [samplePng(name: 'sahne.png')];
        final completer = Completer<StorageResult<String>>();
        upload.pending = completer;
        await pumpRoute(tester, '${AppPaths.admin}/events/new');

        await tapButton(tester, l10n.adminEventFormAddImages);
        await tester.pump();
        await tester.pump();

        final progress = tester.widget<TfImageBatchProgress>(
          find.byType(TfImageBatchProgress),
        );
        expect(progress.entries.single.status, ImageBatchStatus.uploading);
        expect(
          tester
              .widget<TfButton>(
                find.widgetWithText(TfButton, l10n.adminEventFormAddImages),
              )
              .isLoading,
          isTrue,
        );
        expect(
          tester
              .widget<TfButton>(find.widgetWithText(TfButton, l10n.commonSave))
              .onPressed,
          isNull,
        );
        expect(
          upload.calls.single.owner,
          const ImageOwner.event('etkinlik-taslak'),
        );

        completer.complete(FirebaseSuccess(_draftPath));
        await tester.pumpAndSettle();

        expect(find.text(l10n.imageBatchSummary(1, 0).trim()), findsOneWidget);
        expect(_imageTitleFields(l10n), findsOneWidget);
        expect(find.text(l10n.adminEventFormImagesEmpty), findsNothing);
        expect(
          tester
              .widget<TfButton>(find.widgetWithText(TfButton, l10n.commonSave))
              .onPressed,
          isNotNull,
        );
        expect(fake.createdItems, isEmpty);
        // Özet bildirimi Kaydet düğmesinin üstüne binmesin.
        ScaffoldMessenger.of(
          tester.element(find.byType(AdminEventFormView)),
        ).hideCurrentSnackBar();
        await tester.pumpAndSettle();

        await tester.enterText(_imageTitleFields(l10n), '  Ödül töreni  ');
        await tester.enterText(
          _fieldByLabel(l10n.adminEventFormName),
          'Yeni buluşma',
        );
        await tapButton(tester, l10n.adminEventFormPickDate);
        await tester.pumpAndSettle();
        await tester.tap(find.text('20'));
        await tester.pump();
        await confirmPicker(tester);
        await tapButton(tester, l10n.adminEventFormPickTime);
        await tester.pumpAndSettle();
        await confirmPicker(tester);

        await tapButton(tester, l10n.commonSave);
        await tester.pumpAndSettle();

        expect(fake.createdItems.single.id, 'etkinlik-taslak');
        expect(fake.createdItems.single.images, [
          EventImageModel(path: _draftPath, title: 'Ödül töreni'),
        ]);
      },
    );

    testWidgets(
      'kaldır görseli listeden çıkarır; kalan satır alanlarını korur',
      (
        tester,
      ) async {
        await pumpRoute(tester, '${AppPaths.admin}/events/e1/edit');
        await tester.enterText(_imageTitleFields(l10n).last, 'Kapanış');

        final remove = find.bySemanticsLabel(l10n.adminEventFormRemoveImage(1));
        await tester.ensureVisible(remove);
        await tester.tap(remove);
        await tester.pumpAndSettle();

        expect(_imageTitleFields(l10n), findsOneWidget);
        expect(
          tester.widget<TextField>(_imageTitleFields(l10n)).controller!.text,
          'Kapanış',
        );

        await tapButton(tester, l10n.commonSave);
        await tester.pumpAndSettle();

        expect(fake.savedItems.single.images, const [
          EventImageModel(path: 'events/e1/b.jpg', title: 'Kapanış'),
        ]);
      },
    );
  });

  group('AdminEventFormView · klavye ve taşma', () {
    testWidgets('Tab sırası tablo sırası, ardından Vazgeç ve Kaydet gelir', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminEventFormView()));

      await tester.tap(_fieldByLabel(l10n.adminEventFormName));
      await tester.pump();
      expect(_isFocusedField(tester, l10n.adminEventFormName), isTrue);

      Future<void> tab() async {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }

      await tab();
      expect(_isFocusedField(tester, l10n.formDescription), isTrue);

      await tab();
      expect(
        _isFocusedAncestor(
          tester,
          find.widgetWithText(TfButton, l10n.adminEventFormPickDate),
        ),
        isTrue,
      );

      await tab();
      expect(
        _isFocusedAncestor(
          tester,
          find.widgetWithText(TfButton, l10n.adminEventFormPickTime),
        ),
        isTrue,
      );

      await tab();
      expect(_isFocusedField(tester, l10n.adminEventFormLocation), isTrue);

      await tab();
      expect(_isFocusedField(tester, l10n.adminEventFormPlace), isTrue);

      await tab();
      expect(
        _isFocusedAncestor(
          tester,
          find.widgetWithText(TfButton, l10n.adminEventFormAddImages),
        ),
        isTrue,
      );

      await tab();
      expect(
        _isFocusedAncestor(
          tester,
          find.widgetWithText(TfButton, l10n.commonCancel),
        ),
        isTrue,
      );

      await tab();
      expect(
        _isFocusedAncestor(
          tester,
          find.widgetWithText(TfButton, l10n.commonSave),
        ),
        isTrue,
      );
    });

    for (final size in TfTestSizes.all) {
      testWidgets(
        'uzun adlı ve görselli etkinlikle form sayfası taşmaz — '
        '${size.width.toInt()} px',
        (tester) async {
          fake.result = FirebaseSuccess([
            EventModel(
              id: 'e-long',
              name:
                  'Gümüşhane Üniversitesi Teknofest Kulübü Bahar Dönemi '
                  'Tanışma ve Proje Paylaşım Buluşması',
              description: 'Uzun etkinlik açıklaması satırı. ' * 8,
              eventTime: DateTime.utc(2027, 9, 30, 13),
              location: 'Gümüşhane Üniversitesi Bağlarbaşı Yerleşkesi',
              place: 'Mühendislik ve Doğa Bilimleri Fakültesi Konferans Salonu',
              images: [
                EventImageModel(
                  path: 'events/e-long/a.jpg',
                  title:
                      'Bahar dönemi tanışma buluşmasında takımların proje '
                      'sunumları ve soru cevap bölümü',
                  description: 'Uzun görsel açıklaması satırı. ' * 6,
                ),
                const EventImageModel(path: 'events/e-long/b.jpg'),
              ],
            ),
          ]);

          await tester.pumpApp(
            const Scaffold(body: AdminEventFormView(id: 'e-long')),
            size: size,
          );

          expect(tester.takeException(), isNull);
          expect(find.text('30 Eylül 2027'), findsOneWidget);
          expect(_imageTitleFields(l10n), findsNWidgets(2));
        },
      );
    }
  });
}
