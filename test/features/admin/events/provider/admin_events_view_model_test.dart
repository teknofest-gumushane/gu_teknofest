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

  test('fetch başarı → liste dolar, referenceTime saatin anıdır', () async {
    await container.read(adminEventsViewModelProvider.notifier).fetch();
    final state = container.read(adminEventsViewModelProvider);
    expect(state.events, _live);
    expect(state.isFetching, isFalse);
    expect(state.isError, isFalse);
    expect(state.hasFetched, isTrue);
    expect(state.referenceTime, FakeAppClock.defaultNow);
  });

  test('fetch hata → isError', () async {
    fake.result = const FirebaseFailure(FirestoreError.unavailable);
    await container.read(adminEventsViewModelProvider.notifier).fetch();
    final state = container.read(adminEventsViewModelProvider);
    expect(state.isError, isTrue);
    expect(state.isFetching, isFalse);
    expect(state.events, isEmpty);
  });

  test('canlı ve silinmiş listeleri okur', () async {
    final notifier = container.read(adminEventsViewModelProvider.notifier);
    await notifier.fetch();
    expect(container.read(adminEventsViewModelProvider).events, _live);
    await notifier.setShowDeleted(true);
    expect(container.read(adminEventsViewModelProvider).events, _deleted);
    expect(fake.fetchDeletedCount, 1);
    final fetchesBefore = fake.fetchCount;
    await notifier.setShowDeleted(false);
    expect(fake.fetchCount, fetchesBefore + 1);
    expect(container.read(adminEventsViewModelProvider).events, _live);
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

  test("softDelete süresince busyIds id'yi içerir", () async {
    final notifier = container.read(adminEventsViewModelProvider.notifier);
    await notifier.fetch();
    final pending = notifier.softDelete('e1');
    expect(container.read(adminEventsViewModelProvider).busyIds, {'e1'});
    await pending;
    expect(container.read(adminEventsViewModelProvider).busyIds, isEmpty);
  });

  test('softDelete hata → kayıt kalır, false', () async {
    fake.softDeleteResult = const FirebaseFailure(FirestoreError.unavailable);
    final notifier = container.read(adminEventsViewModelProvider.notifier);
    await notifier.fetch();
    expect(await notifier.softDelete('e1'), isFalse);
    final state = container.read(adminEventsViewModelProvider);
    expect(state.events, _live);
    expect(state.busyIds, isEmpty);
    expect(fake.softDeletedIds, ['e1']);
  });

  test("restore süresince busyIds id'yi içerir", () async {
    final notifier = container.read(adminEventsViewModelProvider.notifier);
    await notifier.setShowDeleted(true);
    final pending = notifier.restore('e2');
    expect(container.read(adminEventsViewModelProvider).busyIds, {'e2'});
    await pending;
    expect(container.read(adminEventsViewModelProvider).busyIds, isEmpty);
  });

  test('restore hata → kayıt kalır, false', () async {
    fake.restoreResult = const FirebaseFailure(FirestoreError.unavailable);
    final notifier = container.read(adminEventsViewModelProvider.notifier);
    await notifier.setShowDeleted(true);
    expect(await notifier.restore('e2'), isFalse);
    final state = container.read(adminEventsViewModelProvider);
    expect(state.events, _deleted);
    expect(state.busyIds, isEmpty);
    expect(fake.restoredIds, ['e2']);
  });
}
