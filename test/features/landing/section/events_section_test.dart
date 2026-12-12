import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/provider/events_state.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/section/events_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_tile.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_viewer_header.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_grid_pattern.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_app_clock.dart';
import '../../../fakes/fake_event_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;
  late FakeEventRepository fake;

  final fixedNow = FakeAppClock.defaultNow;

  final upcomingFull = EventModel(
    id: 'e1',
    name: 'Tanışma Toplantısı',
    description: 'Yeni dönem planları konuşulacak.',
    eventTime: DateTime.utc(2027, 2, 18, 13),
    location: 'Gümüşhane Üniversitesi',
    place: 'Örnek Toplantı Salonu',
  );
  final pastLocationOnly = EventModel(
    id: 'e2',
    name: 'Teknik Gezi',
    description: 'Saha ziyareti.',
    eventTime: DateTime.utc(2026, 10, 22, 7),
    location: 'Örnek Teknopark',
  );
  final pastPlaceOnly = EventModel(
    id: 'e3',
    name: 'Atölye Çalışması',
    eventTime: DateTime.utc(2026, 9, 30, 11),
    place: 'Konferans Salonu',
  );
  final pastTimeOnly = EventModel(
    id: 'e4',
    name: 'Çevrim İçi Sunum',
    eventTime: DateTime.utc(2026, 9, 12, 17),
  );

  setUpAll(() async => l10n = await loadL10n());

  Future<void> registerDependencies(
    FirestoreResult<List<EventModel>> result,
  ) async {
    await ProjectDependency.reset();
    fake = FakeEventRepository(result);
    GetIt.I
      ..registerSingleton<AppClock>(FakeAppClock(fixedNow))
      ..registerSingleton<EventRepository>(fake)
      ..registerSingleton<ImageUrlRepository>(const MockImageUrlRepository());
    addTearDown(ProjectDependency.reset);
  }

  Widget wrapSection() => const SingleChildScrollView(child: EventsSection());

  // Alt başlıklar büyük harfle çizilir, ekran okuyucuya özgün yazımla okunur.
  String upcomingTitle() => l10n.eventsUpcomingTitle.trUpper();
  String pastTitle() => l10n.eventsPastTitle.trUpper();

  Finder innerScroll() => find.descendant(
    of: find.byType(EventsSection),
    matching: find.byType(SingleChildScrollView),
  );

  Finder tileOf(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(EventTile));

  group('EventsSection · içerik ve durumlar', () {
    testWidgets(
      'deep bant, 03 numaralı başlık ve ızgara deseniyle çizilir',
      (tester) async {
        await registerDependencies(FirebaseSuccess([upcomingFull]));

        await tester.pumpApp(wrapSection());

        final frame = tester.widget<TfSectionFrame>(
          find.byType(TfSectionFrame),
        );
        expect(frame.tone, TfSectionTone.deep);
        expect(frame.number, LandingSectionId.events.number);
        expect(frame.pattern, TfSectionPattern.grid);
        expect(find.text('03'), findsOneWidget);
        expect(find.byType(TfGridPattern), findsOneWidget);
      },
    );

    testWidgets(
      'dolu durumda iki alt başlık; yaklaşan öne çıkan kartta, geçmiş zaman '
      'çizelgesinde; iç kaydırma yok',
      (tester) async {
        await registerDependencies(
          FirebaseSuccess([upcomingFull, pastTimeOnly, pastLocationOnly]),
        );

        await tester.pumpApp(wrapSection());

        expect(find.byType(TfComingSoon), findsNothing);
        expect(find.text(l10n.eventsEyebrow.trUpper()), findsOneWidget);
        expect(find.text(l10n.eventsTitle), findsOneWidget);
        expect(find.text(upcomingTitle()), findsOneWidget);
        expect(find.text(pastTitle()), findsOneWidget);
        expect(innerScroll(), findsNothing);

        final upcomingHeaderPos = tester.getTopLeft(find.text(upcomingTitle()));
        final pastHeaderPos = tester.getTopLeft(find.text(pastTitle()));
        expect(upcomingHeaderPos.dx, lessThan(pastHeaderPos.dx));

        // Yaklaşan etkinlik sol sütunda, büyük tarih bloklu öne çıkan kartta.
        final featured = tester.widget<EventTile>(
          tileOf('Tanışma Toplantısı'),
        );
        expect(featured.variant, EventTileVariant.featured);
        expect(find.text(upcomingFull.description), findsOneWidget);
        expect(find.text('18'), findsOneWidget);
        expect(find.text('ŞUBAT'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Tanışma Toplantısı')).dx,
          lessThan(pastHeaderPos.dx),
        );

        // Geçmiş etkinlikler sağ sütunda, zaman çizelgesi kartında, en yeni önce.
        expect(
          tester.widget<EventTile>(tileOf('Teknik Gezi')).variant,
          EventTileVariant.timeline,
        );
        expect(find.text(pastLocationOnly.description), findsOneWidget);
        expect(find.text('22 EKİM 2026'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Teknik Gezi')).dx,
          greaterThanOrEqualTo(pastHeaderPos.dx),
        );
        expect(
          tester.getTopLeft(find.text('Çevrim İçi Sunum')).dx,
          greaterThanOrEqualTo(pastHeaderPos.dx),
        );
        expect(
          tester.getTopLeft(find.text('Teknik Gezi')).dy,
          lessThan(tester.getTopLeft(find.text('Çevrim İçi Sunum')).dy),
        );
      },
    );

    testWidgets(
      'birden çok yaklaşan etkinlikte ilki öne çıkan, sonrakiler sade kart',
      (tester) async {
        final secondUpcoming = upcomingFull.copyWith(
          id: 'e1b',
          name: 'Bahar Atölyesi',
          eventTime: DateTime.utc(2027, 3, 4, 9),
        );
        await registerDependencies(
          FirebaseSuccess([secondUpcoming, upcomingFull]),
        );

        await tester.pumpApp(wrapSection());

        expect(
          tester.widget<EventTile>(tileOf('Tanışma Toplantısı')).variant,
          EventTileVariant.featured,
        );
        expect(
          tester.widget<EventTile>(tileOf('Bahar Atölyesi')).variant,
          EventTileVariant.compact,
        );
        expect(
          tester.getTopLeft(find.text('Tanışma Toplantısı')).dy,
          lessThan(tester.getTopLeft(find.text('Bahar Atölyesi')).dy),
        );
        expect(find.text('4 MART 2027'), findsOneWidget);
      },
    );

    testWidgets(
      'bilgi satırı dört durumda ayırıcı artığı bırakmadan biçimlenir',
      (tester) async {
        await registerDependencies(
          FirebaseSuccess([
            upcomingFull,
            pastLocationOnly,
            pastPlaceOnly,
            pastTimeOnly,
          ]),
        );

        await tester.pumpApp(wrapSection());

        expect(
          find.text(
            l10n.eventsMetaFull(
              '16:00',
              'Gümüşhane Üniversitesi',
              'Örnek Toplantı Salonu',
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.text(l10n.eventsMetaLocation('10:00', 'Örnek Teknopark')),
          findsOneWidget,
        );
        expect(
          find.text(l10n.eventsMetaPlace('14:00', 'Konferans Salonu')),
          findsOneWidget,
        );
        expect(find.text('20:00'), findsOneWidget);
      },
    );

    testWidgets(
      'dolu açıklama çizilir, boş ve yalnız boşluklu açıklama çizilmez',
      (
        tester,
      ) async {
        final whitespaceOnly = EventModel(
          id: 'e5',
          name: 'Boşluklu Etkinlik',
          description: '   ',
          eventTime: DateTime.utc(2026, 9, 12, 17),
          location: '   ',
          place: '   ',
        );
        await registerDependencies(
          FirebaseSuccess([upcomingFull, whitespaceOnly]),
        );

        await tester.pumpApp(wrapSection());

        // Gün, ay, yıl, ad, bilgi satırı, açıklama.
        expect(
          find.descendant(
            of: tileOf('Tanışma Toplantısı'),
            matching: find.byType(Text),
          ),
          findsNWidgets(6),
        );
        expect(find.text(upcomingFull.description), findsOneWidget);

        final whitespaceTile = tileOf('Boşluklu Etkinlik');
        expect(
          find.descendant(of: whitespaceTile, matching: find.byType(Text)),
          findsNWidgets(3),
        );
        expect(
          find.descendant(of: whitespaceTile, matching: find.text('20:00')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'yalnız yaklaşan listesi boşken kendi sütununda mesajı görünür',
      (
        tester,
      ) async {
        await registerDependencies(FirebaseSuccess([pastLocationOnly]));

        await tester.pumpApp(wrapSection());

        final upcomingHeaderPos = tester.getTopLeft(find.text(upcomingTitle()));
        final pastHeaderPos = tester.getTopLeft(find.text(pastTitle()));
        final emptyMsgPos = tester.getTopLeft(
          find.text(l10n.eventsUpcomingEmpty),
        );

        expect(find.text(l10n.eventsUpcomingEmpty), findsOneWidget);
        expect(find.text(l10n.eventsPastEmpty), findsNothing);
        expect(emptyMsgPos.dx, lessThan(pastHeaderPos.dx));
        expect(emptyMsgPos.dy, greaterThan(upcomingHeaderPos.dy));
        expect(find.text('Teknik Gezi'), findsOneWidget);
      },
    );

    testWidgets('yalnız geçmiş listesi boşken kendi sütununda mesajı görünür', (
      tester,
    ) async {
      await registerDependencies(FirebaseSuccess([upcomingFull]));

      await tester.pumpApp(wrapSection());

      final pastHeaderPos = tester.getTopLeft(find.text(pastTitle()));
      final emptyMsgPos = tester.getTopLeft(find.text(l10n.eventsPastEmpty));

      expect(find.text(l10n.eventsPastEmpty), findsOneWidget);
      expect(find.text(l10n.eventsUpcomingEmpty), findsNothing);
      // Mesaj sağ sütunda: öne çıkan kartın sağında, alt başlığın altında.
      expect(
        emptyMsgPos.dx,
        greaterThan(tester.getTopRight(tileOf('Tanışma Toplantısı')).dx),
      );
      expect(emptyMsgPos.dy, greaterThan(pastHeaderPos.dy));
      expect(
        tester.getTopLeft(find.text('Tanışma Toplantısı')).dx,
        lessThan(pastHeaderPos.dx),
      );
    });

    testWidgets('hiç etkinlik yokken TfEmptyState görünür', (tester) async {
      await registerDependencies(const FirebaseSuccess([]));

      await tester.pumpApp(wrapSection());

      expect(find.byType(TfEmptyState), findsOneWidget);
      // Koyu (deep) bantta okunur olması için açık renkli çizilir.
      expect(
        tester.widget<TfEmptyState>(find.byType(TfEmptyState)).onBrand,
        isTrue,
      );
      expect(find.text(l10n.eventsEmptyTitle), findsOneWidget);
      expect(find.text(upcomingTitle()), findsNothing);
      expect(find.text(pastTitle()), findsNothing);
    });

    testWidgets('hata durumunda TfErrorState görünür ve Tekrar dene çalışır', (
      tester,
    ) async {
      await registerDependencies(
        const FirebaseFailure(FirestoreError.unavailable),
      );

      await tester.pumpApp(wrapSection());

      expect(find.byType(TfErrorState), findsOneWidget);
      expect(
        tester.widget<TfErrorState>(find.byType(TfErrorState)).onBrand,
        isTrue,
      );
      expect(find.text(l10n.eventsErrorMessage), findsOneWidget);
      expect(fake.fetchCount, 1);

      fake.result = FirebaseSuccess([upcomingFull]);
      await tester.tap(find.text(l10n.commonRetry));
      await tester.pumpAndSettle();

      expect(fake.fetchCount, 2);
      expect(find.byType(TfErrorState), findsNothing);
      expect(find.text('Tanışma Toplantısı'), findsOneWidget);
    });

    testWidgets(
      'yükleniyor durumunda TfLoadingState görünür ve veri gelince doluya geçer',
      (tester) async {
        await registerDependencies(const FirebaseSuccess([]));
        final completer = Completer<FirestoreResult<List<EventModel>>>();
        fake.pending = completer;

        await tester.pumpApp(wrapSection(), settle: false);

        expect(find.byType(TfLoadingState), findsOneWidget);
        expect(find.byType(TfEmptyState), findsNothing);

        completer.complete(FirebaseSuccess([upcomingFull]));
        await tester.pumpAndSettle();

        expect(find.byType(TfLoadingState), findsNothing);
        expect(find.text('Tanışma Toplantısı'), findsOneWidget);
      },
    );

    testWidgets(
      'alt başlıklar ve öne çıkan tarih ekran okuyucuya özgün yazımla okunur',
      (tester) async {
        await registerDependencies(
          FirebaseSuccess([upcomingFull, pastLocationOnly]),
        );
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(wrapSection());

          expect(
            tester.getSemantics(find.text(upcomingTitle())),
            isSemantics(label: l10n.eventsUpcomingTitle, isHeader: true),
          );
          expect(
            tester.getSemantics(find.text(pastTitle())),
            isSemantics(label: l10n.eventsPastTitle, isHeader: true),
          );
          expect(find.bySemanticsLabel('18 Şubat 2027'), findsOneWidget);
        } finally {
          semantics.dispose();
        }
      },
    );
  });

  group('EventsSection · zaman çizelgesi ve Tümünü göster', () {
    List<EventModel> manyPastEvents(int count) => [
      upcomingFull,
      for (var i = 0; i < count; i++)
        EventModel(
          id: 'p$i',
          name: 'Geçmiş Etkinlik ${i + 1}',
          description: 'Uzun açıklama satırı ile geçmiş liste.',
          eventTime: DateTime.utc(2026, 10, 20 - i, 12),
          location: 'Gümüşhane Üniversitesi',
          place: 'Salon ${i + 1}',
        ),
    ];

    Finder timelineTiles() => find.byWidgetPredicate(
      (widget) =>
          widget is EventTile && widget.variant == EventTileVariant.timeline,
    );

    testWidgets(
      'ilk altı geçmiş etkinlik gösterilir; Tümünü göster kalanları açar ve '
      'kaybolur',
      (tester) async {
        await registerDependencies(FirebaseSuccess(manyPastEvents(8)));

        await tester.pumpApp(wrapSection());

        expect(timelineTiles(), findsNWidgets(EventsState.pastPreviewCount));
        expect(find.text('Geçmiş Etkinlik 6'), findsOneWidget);
        expect(find.text('Geçmiş Etkinlik 7'), findsNothing);
        final showAll = find.widgetWithText(TfButton, l10n.eventsPastShowAll);
        expect(showAll, findsOneWidget);
        expect(tester.widget<TfButton>(showAll).variant, TfButtonVariant.ghost);

        await tester.ensureVisible(showAll);
        await tester.tap(showAll);
        await tester.pumpAndSettle();

        expect(timelineTiles(), findsNWidgets(8));
        expect(find.text('Geçmiş Etkinlik 8'), findsOneWidget);
        expect(find.text(l10n.eventsPastShowAll), findsNothing);
      },
    );

    testWidgets('altı ya da daha az geçmiş etkinlikte Tümünü göster yok', (
      tester,
    ) async {
      await registerDependencies(
        FirebaseSuccess(manyPastEvents(EventsState.pastPreviewCount)),
      );

      await tester.pumpApp(wrapSection());

      expect(timelineTiles(), findsNWidgets(EventsState.pastPreviewCount));
      expect(find.text(l10n.eventsPastShowAll), findsNothing);
    });

    testWidgets(
      'her geçmiş kartın solunda zaman çizelgesi noktası ve dikey çizgi vardır',
      (tester) async {
        await registerDependencies(FirebaseSuccess(manyPastEvents(3)));

        await tester.pumpApp(wrapSection());

        final firstTile = timelineTiles().first;
        final firstLeft = tester.getTopLeft(firstTile).dx;
        final dots = find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).shape == BoxShape.circle &&
              (widget.decoration! as BoxDecoration).boxShadow != null,
        );
        expect(dots, findsNWidgets(3));
        for (final element in dots.evaluate()) {
          final box = element.renderObject! as RenderBox;
          final dotRight = box.localToGlobal(Offset.zero).dx + box.size.width;
          expect(dotRight, lessThan(firstLeft));
        }
      },
    );
  });

  group('EventsSection · responsive düzen ve taşma', () {
    List<EventModel> manyPastEvents() => [
      upcomingFull,
      for (var i = 0; i < 8; i++)
        EventModel(
          id: 'p$i',
          name: 'Geçmiş Etkinlik ${i + 1}',
          description: 'Uzun açıklama satırı ile geçmiş liste.',
          eventTime: DateTime.utc(2026, 10, 20 - i, 12),
          location: 'Gümüşhane Üniversitesi',
          place: 'Salon ${i + 1}',
        ),
    ];

    for (final size in [TfTestSizes.desktop, TfTestSizes.wide]) {
      testWidgets(
        '${size.width.toInt()} px masaüstünde 5 : 7 iki sütun, iç kaydırma '
        'yok ve sayfa kaydırması serbest',
        (tester) async {
          await registerDependencies(FirebaseSuccess(manyPastEvents()));
          final outerController = ScrollController();
          addTearDown(outerController.dispose);

          await tester.pumpApp(
            SingleChildScrollView(
              controller: outerController,
              child: const Column(
                children: [EventsSection(), SizedBox(height: 1200)],
              ),
            ),
            size: size,
          );

          final upcomingPos = tester.getTopLeft(find.text(upcomingTitle()));
          final pastPos = tester.getTopLeft(find.text(pastTitle()));
          expect(upcomingPos.dy, pastPos.dy);
          expect(upcomingPos.dx, lessThan(pastPos.dx));
          expect(innerScroll(), findsNothing);

          final featuredWidth = tester
              .getSize(tileOf('Tanışma Toplantısı'))
              .width;
          final timelineWidth = tester
              .getSize(tileOf('Geçmiş Etkinlik 1'))
              .width;
          expect(featuredWidth, lessThan(timelineWidth));

          await tester.drag(
            find.text(upcomingTitle()),
            const Offset(0, -200),
          );
          await tester.pumpAndSettle();
          expect(outerController.offset, greaterThan(0));
        },
      );
    }

    for (final size in [TfTestSizes.mobile, TfTestSizes.tablet]) {
      testWidgets(
        '${size.width.toInt()} px dar ekranda alt alta ve iç kaydırma yok',
        (tester) async {
          await registerDependencies(FirebaseSuccess(manyPastEvents()));

          await tester.pumpApp(wrapSection(), size: size);

          final upcomingTop = tester.getTopLeft(find.text(upcomingTitle())).dy;
          final pastTop = tester.getTopLeft(find.text(pastTitle())).dy;
          expect(pastTop, greaterThan(upcomingTop));
          expect(innerScroll(), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }

    for (final size in TfTestSizes.all) {
      testWidgets('uzun içerikle taşma yok: ${size.width.toInt()} px', (
        tester,
      ) async {
        final longEvent = EventModel(
          id: 'long',
          name: 'Çok Uzun Bir Etkinlik Adı Teknofest Gümüşhane Buluşması ' * 2,
          description:
              'Dar 320 px ekranda birkaç satıra sararak taşmadan görünmesi '
                  'gereken uzun bir etkinlik açıklaması. ' *
              4,
          eventTime: DateTime.utc(2027, 2, 18, 13),
          location: 'Gümüşhane Üniversitesi Mühendislik ve Doğa Bilimleri',
          place: 'Merkez Konferans ve Seminer Salonu',
          images: const [
            EventImageModel(
              path: 'events/long/20261001T120000Z_00000000000000d1.jpg',
              title: 'Uzun görsel başlığı',
            ),
          ],
        );
        await registerDependencies(
          FirebaseSuccess([
            longEvent,
            longEvent.copyWith(
              id: 'long-2',
              eventTime: DateTime.utc(2027, 3, 18, 13),
            ),
            longEvent.copyWith(
              id: 'long-past',
              eventTime: DateTime.utc(2026, 10, 1, 13),
            ),
          ]),
        );

        await tester.pumpApp(wrapSection(), size: size);

        expect(tester.takeException(), isNull);
        expect(find.byType(EventTile), findsNWidgets(3));
      });
    }
  });

  group('EventsSection · geçmiş etkinlik görsel penceresi', () {
    final pastTwoImages = EventModel(
      id: 'p-img-2',
      name: 'Proje Yazma Atölyesi',
      description: 'Başvuru süreçleri üzerine uygulamalı atölye.',
      eventTime: DateTime.utc(2026, 10, 22, 11),
      location: 'Gümüşhane Üniversitesi',
      place: 'Konferans Salonu',
      images: const [
        EventImageModel(
          path: 'events/e02/20261022T120000Z_00000000000000a1.jpg',
          title: 'Atölye Açılışı',
          description: 'İlk sunum karesi.',
        ),
        EventImageModel(
          path: 'events/e02/20261022T120500Z_00000000000000a2.jpg',
          title: 'Grup Çalışması',
          description: 'Takım masaları.',
        ),
      ],
    );
    final pastOneImageNoLocation = EventModel(
      id: 'p-img-1',
      name: 'Kodlama Günü',
      description: 'Ortak geliştirme buluşması.',
      eventTime: DateTime.utc(2026, 9, 15, 11),
      images: const [
        EventImageModel(
          path: 'events/e03/20260915T120000Z_00000000000000b1.jpg',
          title: 'Kodlama Karesi',
        ),
      ],
    );
    final upcomingWithImages = EventModel(
      id: 'u-img',
      name: 'Gelecek Seminer',
      eventTime: DateTime.utc(2027, 3, 10, 12),
      location: 'Gümüşhane Üniversitesi',
      images: const [
        EventImageModel(
          path: 'events/u1/20270310T120000Z_00000000000000c1.jpg',
          title: 'Afiş',
        ),
      ],
    );

    testWidgets(
      'buton yalnızca görseli olan geçmiş etkinliklerde görünür; çoğul etiketi '
      'görsel sayısına uyar',
      (tester) async {
        await registerDependencies(
          FirebaseSuccess([
            upcomingWithImages,
            pastTwoImages,
            pastOneImageNoLocation,
            pastTimeOnly,
          ]),
        );

        await tester.pumpApp(wrapSection());

        expect(find.byType(TfButton), findsNWidgets(2));
        expect(find.text(l10n.eventsViewImages(2)), findsOneWidget);
        expect(find.text(l10n.eventsViewImages(1)), findsOneWidget);

        // Yaklaşan etkinlikte ve görselsiz geçmiş etkinlikte buton yoktur.
        final upcomingTile = find.ancestor(
          of: find.text(upcomingWithImages.name),
          matching: find.byType(EventTile),
        );
        expect(
          find.descendant(of: upcomingTile, matching: find.byType(TfButton)),
          findsNothing,
        );

        final noImagesPastTile = find.ancestor(
          of: find.text(pastTimeOnly.name),
          matching: find.byType(EventTile),
        );
        expect(
          find.descendant(
            of: noImagesPastTile,
            matching: find.byType(TfButton),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'butona basınca pencere başlık, üst bilgi, sayaç ile açılır ve sonraki '
      'ikinci görsele geçer',
      (tester) async {
        await registerDependencies(FirebaseSuccess([pastTwoImages]));

        await tester.pumpApp(wrapSection());

        await tester.tap(find.text(l10n.eventsViewImages(2)));
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsOneWidget);
        expect(find.byType(EventViewerHeader), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TfDialog),
            matching: find.text(pastTwoImages.name),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EventViewerHeader),
            matching: find.text(
              l10n.eventsViewerMeta(
                pastTwoImages.eventTime.trLongDate,
                pastTwoImages.location,
              ),
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EventViewerHeader),
            matching: find.text(pastTwoImages.description),
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.viewerCounter(1, 2)), findsOneWidget);
        expect(find.text('Atölye Açılışı'), findsAtLeastNWidgets(1));
        expect(find.text('İlk sunum karesi.'), findsOneWidget);

        // Büyük görsel penceresinde gezinme satırı alçak ekranda kaydırılarak
        // görünür olur (pencere gövdesi kaydırılabilir).
        await tester.ensureVisible(find.byTooltip(l10n.viewerNext));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(l10n.viewerNext));
        await tester.pumpAndSettle();

        expect(find.text(l10n.viewerCounter(2, 2)), findsOneWidget);
        expect(find.text('Grup Çalışması'), findsAtLeastNWidgets(1));
        expect(find.text('Takım masaları.'), findsOneWidget);
      },
    );

    testWidgets(
      'küçük görsele basınca pencere o görselden açılır',
      (tester) async {
        await registerDependencies(FirebaseSuccess([pastTwoImages]));

        await tester.pumpApp(wrapSection());

        final thumbs = find.descendant(
          of: tileOf(pastTwoImages.name),
          matching: find.byType(TfNetworkImage),
        );
        expect(thumbs, findsNWidgets(2));

        await tester.tap(thumbs.at(1));
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsOneWidget);
        expect(find.text(l10n.viewerCounter(2, 2)), findsOneWidget);
        expect(find.text('Takım masaları.'), findsOneWidget);
      },
    );

    testWidgets('konumu boş etkinlikte üst bilgide yalnızca tarih görünür', (
      tester,
    ) async {
      await registerDependencies(FirebaseSuccess([pastOneImageNoLocation]));

      await tester.pumpApp(wrapSection());

      await tester.tap(find.text(l10n.eventsViewImages(1)));
      await tester.pumpAndSettle();

      expect(find.byType(EventViewerHeader), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(EventViewerHeader),
          matching: find.text(pastOneImageNoLocation.eventTime.trLongDate),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(EventViewerHeader),
          matching: find.textContaining('·'),
        ),
        findsNothing,
      );
    });

    testWidgets(
      'buton Tab ile odaklanır, Enter ile pencereyi açar; Esc kapatır ve '
      'odak butona döner',
      (tester) async {
        await registerDependencies(FirebaseSuccess([pastTwoImages]));

        await tester.pumpApp(wrapSection());

        final buttonFinder = find.widgetWithText(
          TfButton,
          l10n.eventsViewImages(2),
        );
        FocusNode? buttonFocusNode;
        for (var i = 0; i < 6; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          final focused = FocusManager.instance.primaryFocus;
          if (focused?.context?.findAncestorWidgetOfExactType<TfButton>() !=
              null) {
            buttonFocusNode = focused;
            break;
          }
        }
        expect(buttonFinder, findsOneWidget);
        expect(buttonFocusNode, isNotNull);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsNothing);
        expect(FocusManager.instance.primaryFocus, buttonFocusNode);
      },
    );

    for (final size in TfTestSizes.all) {
      testWidgets('pencere açıkken taşma yok: ${size.width.toInt()} px', (
        tester,
      ) async {
        await registerDependencies(
          FirebaseSuccess([upcomingWithImages, pastTwoImages]),
        );

        await tester.pumpApp(wrapSection(), size: size);

        final buttonFinder = find.text(l10n.eventsViewImages(2));
        await tester.ensureVisible(buttonFinder);
        await tester.tap(buttonFinder);
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
