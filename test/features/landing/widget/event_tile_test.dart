import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_tile.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../helpers/pump_app.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  group('EventTile', () {
    testWidgets('tarih, ad, tam bilgi satırı ve dolu açıklamayı çizer', (
      tester,
    ) async {
      final event = EventModel(
        id: 'e1',
        name: 'Tanışma Toplantısı',
        description: 'Yeni dönem planları konuşulacak.',
        eventTime: DateTime.utc(2027, 2, 18, 13),
        location: 'Gümüşhane Üniversitesi',
        place: 'Örnek Toplantı Salonu',
      );

      await tester.pumpApp(EventTile(event: event));

      expect(find.text('18 Şubat 2027'), findsOneWidget);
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
      expect(
        find.descendant(
          of: find.byType(EventTile),
          matching: find.byType(Text),
        ),
        findsNWidgets(4),
      );
    });

    testWidgets('yalnız konum doluyken konum şablonunu kullanır', (
      tester,
    ) async {
      final event = EventModel(
        id: 'e2',
        name: 'Teknik Gezi',
        eventTime: DateTime.utc(2026, 10, 22, 7),
        location: 'Örnek Teknopark',
      );

      await tester.pumpApp(EventTile(event: event));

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

      await tester.pumpApp(EventTile(event: event));

      expect(
        find.text(l10n.eventsMetaPlace('14:00', 'Konferans Salonu')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(EventTile),
          matching: find.byType(Text),
        ),
        findsNWidgets(3),
      );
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

        await tester.pumpApp(EventTile(event: event));

        expect(find.text('20:00'), findsOneWidget);
        expect(find.textContaining('·'), findsNothing);
        expect(find.textContaining('-'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(EventTile),
            matching: find.byType(Text),
          ),
          findsNWidgets(3),
        );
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

      await tester.pumpApp(EventTile(event: event));

      expect(
        find.text(l10n.eventsMetaFull('13:00', 'Gümüşhane', 'Salon B')),
        findsOneWidget,
      );
      expect(find.text('Kısa açıklama.'), findsOneWidget);
    });
  });
}
