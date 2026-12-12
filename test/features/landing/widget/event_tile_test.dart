import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_tile.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  setUp(() async {
    await ProjectDependency.reset();
    GetIt.I.registerSingleton<ImageUrlRepository>(
      const MockImageUrlRepository(),
    );
    addTearDown(ProjectDependency.reset);
  });

  Widget onBand(Widget child) => ColoredBox(
    color: TfColors.light.bandDeep,
    child: Padding(padding: const EdgeInsets.all(24), child: child),
  );

  Finder textsIn(Finder tile) =>
      find.descendant(of: tile, matching: find.byType(Text));

  final fullEvent = EventModel(
    id: 'e1',
    name: 'Tanışma Toplantısı',
    description: 'Yeni dönem planları konuşulacak.',
    eventTime: DateTime.utc(2027, 2, 18, 13),
    location: 'Gümüşhane Üniversitesi',
    place: 'Örnek Toplantı Salonu',
  );

  final threeImages = [
    for (var i = 0; i < 4; i++)
      EventImageModel(
        path: 'events/e2/20261022T12000${i}Z_00000000000000a$i.jpg',
        title: i == 1 ? null : 'Kare ${i + 1}',
      ),
  ];

  group('EventTile · zaman çizelgesi kartı', () {
    testWidgets(
      'büyük harfli tarih, ad, tam bilgi satırı ve açıklamayı çizer',
      (
        tester,
      ) async {
        await tester.pumpApp(onBand(EventTile(event: fullEvent)));

        expect(find.text('18 ŞUBAT 2027'), findsOneWidget);
        expect(find.text('Tanışma Toplantısı'), findsOneWidget);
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
        expect(find.text('Yeni dönem planları konuşulacak.'), findsOneWidget);
        expect(textsIn(find.byType(EventTile)), findsNWidgets(4));
        // Geri çağırma yokken görsel ve buton çizilmez.
        expect(find.byType(TfButton), findsNothing);
        expect(find.byType(TfNetworkImage), findsNothing);
      },
    );

    testWidgets('yalnız konum doluyken konum şablonunu kullanır', (
      tester,
    ) async {
      final event = EventModel(
        id: 'e2',
        name: 'Teknik Gezi',
        eventTime: DateTime.utc(2026, 10, 22, 7),
        location: 'Örnek Teknopark',
      );

      await tester.pumpApp(onBand(EventTile(event: event)));

      expect(
        find.text(l10n.eventsMetaLocation('10:00', 'Örnek Teknopark')),
        findsOneWidget,
      );
    });

    testWidgets('yalnız mekan doluyken mekan şablonunu kullanır', (
      tester,
    ) async {
      final event = EventModel(
        id: 'e3',
        name: 'Atölye Çalışması',
        eventTime: DateTime.utc(2026, 9, 30, 11),
        place: 'Konferans Salonu',
      );

      await tester.pumpApp(onBand(EventTile(event: event)));

      expect(
        find.text(l10n.eventsMetaPlace('14:00', 'Konferans Salonu')),
        findsOneWidget,
      );
      expect(textsIn(find.byType(EventTile)), findsNWidgets(3));
    });

    testWidgets(
      'yalnız boşluk karakteri içeren alanlarda ayırıcı artığı ve açıklama bırakmaz',
      (tester) async {
        final event = EventModel(
          id: 'e4',
          name: 'Çevrim İçi Sunum',
          description: '   ',
          eventTime: DateTime.utc(2026, 9, 12, 17),
          location: '   ',
          place: ' \t ',
        );

        await tester.pumpApp(onBand(EventTile(event: event)));

        expect(find.text('20:00'), findsOneWidget);
        expect(find.textContaining('·'), findsNothing);
        expect(find.textContaining('-'), findsNothing);
        expect(textsIn(find.byType(EventTile)), findsNWidgets(3));
      },
    );

    testWidgets('baş ve son boşlukları temizleyerek metinleri gösterir', (
      tester,
    ) async {
      final event = EventModel(
        id: 'e5',
        name: 'Söyleşi',
        description: '  Kısa açıklama.  ',
        eventTime: DateTime.utc(2027, 3, 1, 10),
        location: '  Gümüşhane  ',
        place: '  Salon B  ',
      );

      await tester.pumpApp(onBand(EventTile(event: event)));

      expect(
        find.text(l10n.eventsMetaFull('13:00', 'Gümüşhane', 'Salon B')),
        findsOneWidget,
      );
      expect(find.text('Kısa açıklama.'), findsOneWidget);
    });

    testWidgets(
      'en fazla üç küçük görsel ve tüm görsel sayılı ghost buton çizer; '
      'küçük görsel kendi sırasından, buton ilk görselden açar',
      (tester) async {
        final opened = <int>[];
        await tester.pumpApp(
          onBand(
            EventTile(
              event: fullEvent.copyWith(images: threeImages),
              onViewImages: opened.add,
            ),
          ),
        );

        expect(find.byType(TfNetworkImage), findsNWidgets(3));
        final button = tester.widget<TfButton>(find.byType(TfButton));
        expect(button.variant, TfButtonVariant.ghost);
        expect(find.text(l10n.eventsViewImages(4)), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('Kare 3'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.eventsViewImages(4)));
        await tester.pumpAndSettle();

        expect(opened, [2, 0]);
      },
    );

    testWidgets(
      'küçük görseller başlıkla, başlık yoksa sıra etiketiyle düğme olarak '
      'okunur',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            onBand(
              EventTile(
                event: fullEvent.copyWith(images: threeImages),
                onViewImages: (_) {},
              ),
            ),
          );

          expect(
            tester.getSemantics(find.bySemanticsLabel('Kare 1')),
            isSemantics(
              label: 'Kare 1',
              isButton: true,
              hasTapAction: true,
            ),
          );
          expect(
            find.bySemanticsLabel(l10n.eventsImageThumbFallback(2)),
            findsOneWidget,
          );
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('tek görselde üç sütun korunur, görsel ilk sütunda kalır', (
      tester,
    ) async {
      await tester.pumpApp(
        onBand(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 600,
              child: EventTile(
                event: fullEvent.copyWith(images: threeImages.take(1).toList()),
                onViewImages: (_) {},
              ),
            ),
          ),
        ),
      );

      final thumb = tester.getSize(find.byType(TfNetworkImage));
      expect(thumb.width, lessThan(600 / 2));
      expect(
        thumb.width / thumb.height,
        moreOrLessEquals(TfSizes.galleryAspectRatio, epsilon: 0.01),
      );
      expect(find.text(l10n.eventsViewImages(1)), findsOneWidget);
    });

    testWidgets(
      'küçük görsel Tab ile odaklanır, Enter ve Space ile açılır',
      (tester) async {
        final opened = <int>[];
        await tester.pumpApp(
          onBand(
            EventTile(
              event: fullEvent.copyWith(images: threeImages),
              onViewImages: opened.add,
            ),
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();

        expect(opened, [0, 1]);

        // Odaktaki küçük görselin üstünde görünür beyaz çerçeve vardır.
        final focusFrames = find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.foregroundDecoration is BoxDecoration &&
              (widget.foregroundDecoration! as BoxDecoration).border ==
                  Border.all(
                    color: TfColors.light.onBrand,
                    width: TfSizes.focusRing,
                  ),
        );
        expect(focusFrames, findsOneWidget);
      },
    );

    testWidgets('üzerine gelince kart yükselir ve ışıma gölgesi alır', (
      tester,
    ) async {
      await tester.pumpApp(onBand(EventTile(event: fullEvent)));

      BoxDecoration decoration() =>
          tester
                  .widget<AnimatedContainer>(
                    find.descendant(
                      of: find.byType(EventTile),
                      matching: find.byType(AnimatedContainer),
                    ),
                  )
                  .decoration!
              as BoxDecoration;

      expect(decoration().boxShadow, isEmpty);
      expect(decoration().border, Border.all(color: TfColors.light.bandLine));

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.text('Tanışma Toplantısı')));
      await tester.pumpAndSettle();

      expect(decoration().boxShadow, TfShadows.timelineHover);
      expect(
        decoration().border,
        Border.all(color: TfColors.light.glassBorder),
      );
      final transform = tester
          .widget<AnimatedContainer>(
            find.descendant(
              of: find.byType(EventTile),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .transform!;
      expect(transform.getTranslation().y, -TfSizes.timelineLift);
    });
  });

  group('EventTile · öne çıkan ve sade kart', () {
    testWidgets(
      'öne çıkan kart büyük gün, ay ve yıl bloğu, yıldız ve yörünge süsü '
      'çizer; görsel düğmesi yoktur',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            onBand(
              EventTile(
                event: fullEvent.copyWith(images: threeImages),
                variant: EventTileVariant.featured,
                onViewImages: (_) {},
              ),
            ),
          );

          expect(find.text('18'), findsOneWidget);
          expect(find.text('ŞUBAT'), findsOneWidget);
          expect(find.text('2027'), findsOneWidget);
          expect(find.bySemanticsLabel('18 Şubat 2027'), findsOneWidget);
          expect(find.text('Tanışma Toplantısı'), findsOneWidget);
          expect(find.text(fullEvent.description), findsOneWidget);
          expect(find.byType(TfStarField), findsOneWidget);
          expect(find.byType(TfOrbitRings), findsNWidgets(2));
          expect(find.byType(TfButton), findsNothing);
          expect(find.byType(TfNetworkImage), findsNothing);
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('sade kart tarih, ad ve bilgi satırını çizer; görsel yoktur', (
      tester,
    ) async {
      await tester.pumpApp(
        onBand(
          EventTile(
            event: fullEvent.copyWith(images: threeImages),
            variant: EventTileVariant.compact,
            onViewImages: (_) {},
          ),
        ),
      );

      expect(find.text('18 ŞUBAT 2027'), findsOneWidget);
      expect(find.text('Tanışma Toplantısı'), findsOneWidget);
      expect(find.byType(TfButton), findsNothing);
      expect(find.byType(TfNetworkImage), findsNothing);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('uzun içerikle taşma yok: ${size.width.toInt()} px', (
        tester,
      ) async {
        final long = fullEvent.copyWith(
          name: 'Çok Uzun Bir Etkinlik Adı Teknofest Gümüşhane ' * 3,
          description: 'Uzun açıklama satırı. ' * 12,
          images: threeImages,
        );
        await tester.pumpApp(
          SingleChildScrollView(
            child: onBand(
              Column(
                children: [
                  for (final variant in EventTileVariant.values)
                    EventTile(
                      event: long,
                      variant: variant,
                      onViewImages: (_) {},
                    ),
                ],
              ),
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
