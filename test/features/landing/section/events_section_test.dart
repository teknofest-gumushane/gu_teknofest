import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/section/events_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_tile.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_viewer_header.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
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

  group('EventsSection · içerik ve durumlar', () {
    testWidgets(
      'dolu durumda iki alt başlık ve etkinlikler doğru listede görünür',
      (tester) async {
        await registerDependencies(
          FirebaseSuccess([upcomingFull, pastTimeOnly, pastLocationOnly]),
        );

        await tester.pumpApp(wrapSection());

        expect(find.byType(TfComingSoon), findsNothing);
        expect(find.text(l10n.eventsEyebrow.trUpper()), findsOneWidget);
        expect(find.text(l10n.eventsTitle), findsOneWidget);
        expect(find.text(l10n.eventsUpcomingTitle), findsOneWidget);
        expect(find.text(l10n.eventsPastTitle), findsOneWidget);

        final upcomingHeaderPos = tester.getTopLeft(
          find.text(l10n.eventsUpcomingTitle),
        );
        final pastHeaderPos = tester.getTopLeft(
          find.text(l10n.eventsPastTitle),
        );
        expect(upcomingHeaderPos.dx, lessThan(pastHeaderPos.dx));

        final innerScroll = find.descendant(
          of: find.byType(EventsSection),
          matching: find.byType(SingleChildScrollView),
        );
        expect(innerScroll, findsOneWidget);

        // Yaklaşan etkinlik sol sütunda (iç kaydırma dışında) ve açıklamasıyla görünür.
        expect(find.text('Tanışma Toplantısı'), findsOneWidget);
        expect(find.text(upcomingFull.description), findsOneWidget);
        expect(find.text('18 Şubat 2027'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Tanışma Toplantısı')).dx,
          lessThan(pastHeaderPos.dx),
        );
        expect(
          find.descendant(
            of: innerScroll,
            matching: find.text('Tanışma Toplantısı'),
          ),
          findsNothing,
        );

        // Geçmiş etkinlikler sağ sütunda (iç kaydırma içinde) ve en yeni önce sıralıdır.
        expect(
          find.descendant(of: innerScroll, matching: find.text('Teknik Gezi')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: innerScroll,
            matching: find.text(pastLocationOnly.description),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: innerScroll,
            matching: find.text('Çevrim İçi Sunum'),
          ),
          findsOneWidget,
        );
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

        final upcomingTile = find.ancestor(
          of: find.text('Tanışma Toplantısı'),
          matching: find.byType(EventTile),
        );
        expect(
          find.descendant(of: upcomingTile, matching: find.byType(Text)),
          findsNWidgets(4),
        );
        expect(find.text(upcomingFull.description), findsOneWidget);

        final whitespaceTile = find.ancestor(
          of: find.text('Boşluklu Etkinlik'),
          matching: find.byType(EventTile),
        );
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

        final upcomingHeaderPos = tester.getTopLeft(
          find.text(l10n.eventsUpcomingTitle),
        );
        final pastHeaderPos = tester.getTopLeft(
          find.text(l10n.eventsPastTitle),
        );
        final emptyMsgPos = tester.getTopLeft(
          find.text(l10n.eventsUpcomingEmpty),
        );

        expect(find.text(l10n.eventsUpcomingEmpty), findsOneWidget);
        expect(find.text(l10n.eventsPastEmpty), findsNothing);
        expect(emptyMsgPos.dx, lessThan(pastHeaderPos.dx));
        expect(emptyMsgPos.dy, greaterThan(upcomingHeaderPos.dy));

        final innerScroll = find.descendant(
          of: find.byType(EventsSection),
          matching: find.byType(SingleChildScrollView),
        );
        expect(
          find.descendant(of: innerScroll, matching: find.text('Teknik Gezi')),
          findsOneWidget,
        );
      },
    );

    testWidgets('yalnız geçmiş listesi boşken kendi sütununda mesajı görünür', (
      tester,
    ) async {
      await registerDependencies(FirebaseSuccess([upcomingFull]));

      await tester.pumpApp(wrapSection());

      final pastHeaderPos = tester.getTopLeft(find.text(l10n.eventsPastTitle));
      final emptyMsgPos = tester.getTopLeft(find.text(l10n.eventsPastEmpty));

      expect(find.text(l10n.eventsPastEmpty), findsOneWidget);
      expect(find.text(l10n.eventsUpcomingEmpty), findsNothing);
      expect(emptyMsgPos.dx, greaterThanOrEqualTo(pastHeaderPos.dx));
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
      expect(find.text(l10n.eventsEmptyTitle), findsOneWidget);
      expect(find.text(l10n.eventsUpcomingTitle), findsNothing);
      expect(find.text(l10n.eventsPastTitle), findsNothing);
    });

    testWidgets('hata durumunda TfErrorState görünür ve Tekrar dene çalışır', (
      tester,
    ) async {
      await registerDependencies(
        const FirebaseFailure(FirestoreError.unavailable),
      );

      await tester.pumpApp(wrapSection());

      expect(find.byType(TfErrorState), findsOneWidget);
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

    testWidgets('alt başlıklar ekran okuyucuya başlık olarak bildirilir', (
      tester,
    ) async {
      await registerDependencies(
        FirebaseSuccess([upcomingFull, pastLocationOnly]),
      );
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(wrapSection());

        expect(
          tester.getSemantics(find.text(l10n.eventsUpcomingTitle)),
          isSemantics(label: l10n.eventsUpcomingTitle, isHeader: true),
        );
        expect(
          tester.getSemantics(find.text(l10n.eventsPastTitle)),
          isSemantics(label: l10n.eventsPastTitle, isHeader: true),
        );
      } finally {
        semantics.dispose();
      }
    });
  });

  group('EventsSection · responsive düzen ve taşma', () {
    List<EventModel> manyPastEvents() => [
      upcomingFull,
      for (var i = 0; i < 8; i++)
        EventModel(
          id: 'p$i',
          name: 'Geçmiş Etkinlik ${i + 1}',
          description: 'Uzun açıklama satırı ile geçmiş liste kaydırması.',
          eventTime: DateTime.utc(2026, 10, 20 - i, 12),
          location: 'Gümüşhane Üniversitesi',
          place: 'Salon ${i + 1}',
        ),
    ];

    for (final size in [TfTestSizes.desktop, TfTestSizes.wide]) {
      testWidgets(
        '${size.width.toInt()} px masaüstünde iki sütun, odak çerçeveli iç kaydırma ve serbest sayfa kaydırması',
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

          final upcomingPos = tester.getTopLeft(
            find.text(l10n.eventsUpcomingTitle),
          );
          final pastPos = tester.getTopLeft(find.text(l10n.eventsPastTitle));
          expect(upcomingPos.dy, pastPos.dy);
          expect(upcomingPos.dx, lessThan(pastPos.dx));

          final innerScroll = find.descendant(
            of: find.byType(EventsSection),
            matching: find.byType(SingleChildScrollView),
          );
          expect(innerScroll, findsOneWidget);
          final scrollWidget = tester.widget<SingleChildScrollView>(
            innerScroll,
          );
          expect(scrollWidget.primary, isFalse);
          expect(
            tester.getSize(innerScroll).height,
            lessThanOrEqualTo(TfSizes.pastEventsMaxHeight),
          );

          final controller = scrollWidget.controller!;
          expect(controller.position.maxScrollExtent, greaterThan(0));
          expect(outerController.position.maxScrollExtent, greaterThan(0));

          final focusBoxFinder = find
              .ancestor(of: innerScroll, matching: find.byType(DecoratedBox))
              .first;
          BoxDecoration focusDecoration() =>
              tester.widget<DecoratedBox>(focusBoxFinder).decoration
                  as BoxDecoration;

          // Odak öncesinde çerçeve görünmezdir.
          expect(
            focusDecoration().border,
            Border.all(color: Colors.transparent, width: TfSizes.focusRing),
          );

          // Klavyeyle Tab odağında görünür çerçeve çizilir ve aşağı okla iç liste kaydırılır.
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            focusDecoration().border,
            Border.all(color: TfColors.light.primary, width: TfSizes.focusRing),
          );
          expect(focusDecoration().borderRadius, TfRadius.lgAll);

          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          expect(controller.offset, greaterThan(0));
          expect(outerController.offset, 0);

          // Odak ayrılınca çerçeve kaybolur.
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          expect(
            focusDecoration().border,
            Border.all(color: Colors.transparent, width: TfSizes.focusRing),
          );

          // Dış sayfa kaydırması kilitlenmez.
          await tester.drag(
            find.text(l10n.eventsUpcomingTitle),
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

          final upcomingTop = tester
              .getTopLeft(find.text(l10n.eventsUpcomingTitle))
              .dy;
          final pastTop = tester.getTopLeft(find.text(l10n.eventsPastTitle)).dy;
          expect(pastTop, greaterThan(upcomingTop));

          final innerScroll = find.descendant(
            of: find.byType(EventsSection),
            matching: find.byType(SingleChildScrollView),
          );
          expect(innerScroll, findsNothing);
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
        );
        await registerDependencies(
          FirebaseSuccess([
            longEvent,
            longEvent.copyWith(
              id: 'long-past',
              eventTime: DateTime.utc(2026, 10, 1, 13),
            ),
          ]),
        );

        await tester.pumpApp(wrapSection(), size: size);

        expect(tester.takeException(), isNull);
        expect(find.byType(EventTile), findsNWidgets(2));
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

        await tester.tap(find.byTooltip(l10n.viewerNext));
        await tester.pumpAndSettle();

        expect(find.text(l10n.viewerCounter(2, 2)), findsOneWidget);
        expect(find.text('Grup Çalışması'), findsAtLeastNWidgets(1));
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
