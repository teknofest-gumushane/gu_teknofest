// Test fixture constructors intentionally spell defaults for contract clarity.
// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_events_state.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  test('varsayılan durum ve copyWith tüm alanları taşır', () {
    final event = EventModel(
      id: 'e1',
      name: 'Etkinlik',
      eventTime: DateTime.utc(2027, 1, 1),
    );
    final time = DateTime.utc(2026, 12, 1);
    final state = const AdminEventsState().copyWith(
      events: [event],
      showDeleted: true,
      isFetching: true,
      isError: true,
      hasFetched: true,
      busyIds: const {'e1'},
      referenceTime: time,
    );
    expect(state.events, [event]);
    expect(state.showDeleted, isTrue);
    expect(state.isFetching, isTrue);
    expect(state.isError, isTrue);
    expect(state.hasFetched, isTrue);
    expect(state.busyIds, const {'e1'});
    expect(state.referenceTime, time);
    expect(state, state.copyWith());
  });
}
