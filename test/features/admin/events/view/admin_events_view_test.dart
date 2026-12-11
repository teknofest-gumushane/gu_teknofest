import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/features/admin/events/view/admin_events_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/widget/tf_list_row.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_event_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

final _events = [
  EventModel(
    id: 'e1',
    name: 'Kulüp buluşması',
    eventTime: DateTime.utc(2027, 1, 1, 15),
  ),
];
final _deletedEvents = [
  EventModel(
    id: 'e2',
    name: 'Arşiv etkinliği',
    eventTime: DateTime.utc(2026, 1, 1, 15),
    isDeleted: true,
  ),
];

void main() {
  late FakeEventRepository fake;
  late AppLocalizations l10n;

  setUp(() async {
    await setUpTestDependencies();
    l10n = await loadL10n();
    fake = FakeEventRepository(FirebaseSuccess(_events))
      ..deletedResult = FirebaseSuccess(_deletedEvents);
    await GetIt.I.unregister<EventRepository>();
    GetIt.I.registerSingleton<EventRepository>(fake);
  });

  testWidgets('dolu listede tarih ve yaklaşan rozeti görünür', (tester) async {
    await tester.pumpApp(const Scaffold(body: AdminEventsView()));
    expect(find.byType(TfListRow), findsOneWidget);
    expect(find.text('Kulüp buluşması'), findsOneWidget);
    expect(find.text(l10n.adminEventsUpcomingBadge), findsOneWidget);
  });

  testWidgets('silinenler anahtarı yalnızca silinen listeyi gösterir', (
    tester,
  ) async {
    await tester.pumpApp(const Scaffold(body: AdminEventsView()));
    await tester.tap(find.byType(TfSwitch));
    await tester.pumpAndSettle();
    expect(fake.fetchDeletedCount, 1);
    expect(find.text('Arşiv etkinliği'), findsOneWidget);
    expect(find.text('Kulüp buluşması'), findsNothing);
  });

  for (final size in TfTestSizes.all) {
    testWidgets('etkinlik listesi taşmaz — ${size.width.toInt()} px', (
      tester,
    ) async {
      await tester.pumpApp(
        const Scaffold(body: AdminEventsView()),
        size: size,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
