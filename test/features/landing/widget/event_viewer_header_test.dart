import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_viewer_header.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../helpers/pump_app.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  group('EventViewerHeader', () {
    final eventTime = DateTime.utc(2026, 10, 22, 11);

    testWidgets(
      'dolu etkinlikte tarih · konum ve açıklamayı çizer, adı yazmaz',
      (
        tester,
      ) async {
        final event = EventModel(
          id: 'e1',
          name: 'Proje Yazma Atölyesi',
          description: 'Uygulamalı proje metni yazımı.',
          eventTime: eventTime,
          location: 'Gümüşhane Üniversitesi',
        );

        await tester.pumpApp(EventViewerHeader(event: event));

        expect(
          find.text(
            l10n.eventsViewerMeta(
              eventTime.trLongDate,
              'Gümüşhane Üniversitesi',
            ),
          ),
          findsOneWidget,
        );
        expect(find.text('Uygulamalı proje metni yazımı.'), findsOneWidget);
        expect(find.text('Proje Yazma Atölyesi'), findsNothing);
      },
    );

    testWidgets(
      'konumu boş etkinlikte yalnızca tarihi çizer, ayırıcı artığı yok',
      (
        tester,
      ) async {
        final event = EventModel(
          id: 'e2',
          name: 'Çevrim İçi Buluşma',
          description: 'Kısa açıklama.',
          eventTime: eventTime,
          location: '   ',
        );

        await tester.pumpApp(EventViewerHeader(event: event));

        expect(find.text(eventTime.trLongDate), findsOneWidget);
        expect(find.textContaining('·'), findsNothing);
        expect(find.text('Kısa açıklama.'), findsOneWidget);
      },
    );

    testWidgets(
      'açıklaması boş etkinlikte yalnızca tarih · konum satırı çizilir',
      (
        tester,
      ) async {
        final event = EventModel(
          id: 'e3',
          name: 'Teknik Gezi',
          description: '   ',
          eventTime: eventTime,
          location: 'Teknopark',
        );

        await tester.pumpApp(EventViewerHeader(event: event));

        expect(
          find.text(l10n.eventsViewerMeta(eventTime.trLongDate, 'Teknopark')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EventViewerHeader),
            matching: find.byType(Text),
          ),
          findsOneWidget,
        );
      },
    );
  });
}
