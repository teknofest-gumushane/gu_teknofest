import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/provider/events_state.dart';
import 'package:gu_teknofest/features/landing/provider/events_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_app_clock.dart';
import '../../../fakes/fake_event_repository.dart';

void main() {
  final now = DateTime.utc(2026, 11, 15, 9);
  final upcomingFar = EventModel(
    id: 'u2',
    name: 'Uzak Etkinlik',
    eventTime: DateTime.utc(2027, 4, 10, 12),
  );
  final upcomingNear = EventModel(
    id: 'u1',
    name: 'Yakın Etkinlik',
    eventTime: DateTime.utc(2027, 2, 18, 13),
  );
  final pastRecent = EventModel(
    id: 'p1',
    name: 'Yakın Geçmiş',
    eventTime: DateTime.utc(2026, 10, 22, 11),
  );
  final pastOld = EventModel(
    id: 'p2',
    name: 'Eski Geçmiş',
    eventTime: DateTime.utc(2026, 9, 12, 17),
  );
  final exactNow = EventModel(
    id: 'p0',
    name: 'Tam Şu An',
    eventTime: now,
  );

  late FakeEventRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeEventRepository(
      FirebaseSuccess([pastOld, upcomingFar, pastRecent, upcomingNear]),
    );
    GetIt.I
      ..registerSingleton<AppClock>(FakeAppClock(now))
      ..registerSingleton<EventRepository>(fake);
    container = ProviderContainer()..listen(eventsViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  group('EventsViewModel', () {
    test('başlangıç durumu boştur ve repository çağrılmaz', () {
      final state = container.read(eventsViewModelProvider);

      expect(state, const EventsState());
      expect(fake.fetchCount, 0);
    });

    test(
      'fetch etkinlikleri sabit saate göre ayırır: yaklaşan artan, geçmiş azalan',
      () async {
        fake.result = FirebaseSuccess([
          pastOld,
          upcomingFar,
          exactNow,
          pastRecent,
          upcomingNear,
        ]);

        await container.read(eventsViewModelProvider.notifier).fetch();

        final state = container.read(eventsViewModelProvider);
        expect(state.isFetching, isFalse);
        expect(state.isError, isFalse);
        expect(state.hasFetched, isTrue);
        expect(state.isEmpty, isFalse);
        expect(state.upcoming, [upcomingNear, upcomingFar]);
        expect(state.past, [exactNow, pastRecent, pastOld]);
        expect(fake.fetchCount, 1);
      },
    );

    test('okuma sürerken isFetching true olur, bitince false döner', () async {
      final completer = Completer<FirestoreResult<List<EventModel>>>();
      fake.pending = completer;

      final states = <EventsState>[];
      container.listen(eventsViewModelProvider, (_, next) => states.add(next));

      final future = container.read(eventsViewModelProvider.notifier).fetch();

      expect(
        container.read(eventsViewModelProvider),
        const EventsState(isFetching: true),
      );

      completer.complete(FirebaseSuccess([upcomingNear]));
      await future;

      expect(states, [
        const EventsState(isFetching: true),
        EventsState(upcoming: [upcomingNear], hasFetched: true),
      ]);
    });

    test('hata durumunda isError true olur ve tekrar denenebilir', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);
      final notifier = container.read(eventsViewModelProvider.notifier);

      await notifier.fetch();
      expect(container.read(eventsViewModelProvider).isError, isTrue);
      expect(container.read(eventsViewModelProvider).isFetching, isFalse);
      expect(container.read(eventsViewModelProvider).hasFetched, isTrue);
      expect(fake.fetchCount, 1);

      fake.result = FirebaseSuccess([upcomingNear]);
      await notifier.fetch();

      final state = container.read(eventsViewModelProvider);
      expect(fake.fetchCount, 2);
      expect(state.isError, isFalse);
      expect(state.isFetching, isFalse);
      expect(state.hasFetched, isTrue);
      expect(state.upcoming, [upcomingNear]);
    });

    test('okuma sürerken art arda iki fetch tek okuma yapar', () async {
      final completer = Completer<FirestoreResult<List<EventModel>>>();
      fake.pending = completer;
      final notifier = container.read(eventsViewModelProvider.notifier);

      final first = notifier.fetch();
      final second = notifier.fetch();

      expect(fake.fetchCount, 1);

      completer.complete(FirebaseSuccess([upcomingNear]));
      await Future.wait([first, second]);

      expect(fake.fetchCount, 1);
    });

    test('hepsi geçmişse upcoming boş, past doludur', () async {
      fake.result = FirebaseSuccess([pastOld, pastRecent]);

      await container.read(eventsViewModelProvider.notifier).fetch();

      final state = container.read(eventsViewModelProvider);
      expect(state.upcoming, isEmpty);
      expect(state.past, [pastRecent, pastOld]);
      expect(state.isEmpty, isFalse);
    });

    test('hiç etkinlik yoksa state.isEmpty true olur', () async {
      fake.result = const FirebaseSuccess([]);

      await container.read(eventsViewModelProvider.notifier).fetch();

      final state = container.read(eventsViewModelProvider);
      expect(state.isEmpty, isTrue);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
    });

    test(
      'showAllPast geçmiş listeyi açar; yeniden okuma açık kalır ve tekrar '
      'çağrı durumu değiştirmez',
      () async {
        fake.result = FirebaseSuccess([
          for (var i = 0; i < EventsState.pastPreviewCount + 2; i++)
            EventModel(
              id: 'p$i',
              name: 'Geçmiş $i',
              eventTime: DateTime.utc(2026, 10, 20 - i, 12),
            ),
        ]);
        final notifier = container.read(eventsViewModelProvider.notifier);
        await notifier.fetch();

        var state = container.read(eventsViewModelProvider);
        expect(state.isPastExpanded, isFalse);
        expect(state.hasHiddenPast, isTrue);
        expect(state.visiblePast, hasLength(EventsState.pastPreviewCount));

        notifier.showAllPast();
        state = container.read(eventsViewModelProvider);
        expect(state.isPastExpanded, isTrue);
        expect(state.hasHiddenPast, isFalse);
        expect(state.visiblePast, hasLength(EventsState.pastPreviewCount + 2));

        final states = <EventsState>[];
        container.listen(
          eventsViewModelProvider,
          (_, next) => states.add(next),
        );
        notifier.showAllPast();
        expect(states, isEmpty);

        await notifier.fetch();
        expect(container.read(eventsViewModelProvider).isPastExpanded, isTrue);
      },
    );

    test('okuma sürerken container kapanırsa hata fırlatmaz', () async {
      final completer = Completer<FirestoreResult<List<EventModel>>>();
      fake.pending = completer;

      final future = container.read(eventsViewModelProvider.notifier).fetch();
      container.dispose();
      completer.complete(FirebaseSuccess([upcomingNear]));

      await expectLater(future, completes);
    });
  });

  group('FakeEventRepository', () {
    test('yazma ve soft delete metotları sonuç ve kayıt tutar', () async {
      final saved = await fake.saveEvent(upcomingNear);
      expect(saved.isSuccess, isTrue);
      await fake.softDeleteEvent('u1');
      await fake.restoreEvent('u1');
      expect(fake.softDeletedIds, ['u1']);
      expect(fake.restoredIds, ['u1']);
    });
  });
}
