// Test fixture constructors intentionally spell defaults for contract clarity.
// ignore_for_file: avoid_redundant_argument_values

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_events_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_app_clock.dart';
import '../../../../fakes/fake_event_repository.dart';

final _live = [
  EventModel(id: 'e1', name: 'Yaklaşan', eventTime: DateTime.utc(2027, 1, 1)),
];
final _deleted = [
  EventModel(
    id: 'e2',
    name: 'Silinmiş',
    eventTime: DateTime.utc(2026, 1, 1),
    isDeleted: true,
  ),
];

void main() {
  late FakeEventRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeEventRepository(FirebaseSuccess(_live))
      ..deletedResult = FirebaseSuccess(_deleted);
    GetIt.I
      ..registerSingleton<EventRepository>(fake)
      ..registerSingleton<AppClock>(FakeAppClock());
    container = ProviderContainer()
      ..listen(adminEventsViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  test('canlı ve silinmiş listeleri okur', () async {
    final notifier = container.read(adminEventsViewModelProvider.notifier);
    await notifier.fetch();
    expect(container.read(adminEventsViewModelProvider).events, _live);
    await notifier.setShowDeleted(true);
    expect(container.read(adminEventsViewModelProvider).events, _deleted);
    expect(fake.fetchDeletedCount, 1);
  });

  test('okuma sürerken ikinci fetch tek çağrı olur', () async {
    final completer = Completer<FirestoreResult<List<EventModel>>>();
    fake.pending = completer;
    final notifier = container.read(adminEventsViewModelProvider.notifier);
    final first = notifier.fetch();
    final second = notifier.fetch();
    expect(fake.fetchCount, 1);
    completer.complete(FirebaseSuccess(_live));
    await Future.wait([first, second]);
  });

  test('soft delete ve restore başarı/hata durumlarını yönetir', () async {
    final notifier = container.read(adminEventsViewModelProvider.notifier);
    await notifier.fetch();
    expect(await notifier.softDelete('e1'), isTrue);
    expect(container.read(adminEventsViewModelProvider).events, isEmpty);
    await notifier.setShowDeleted(true);
    expect(await notifier.restore('e2'), isTrue);
    expect(container.read(adminEventsViewModelProvider).events, isEmpty);
  });
}
