import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/features/admin/dashboard/provider/admin_dashboard_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_app_clock.dart';
import '../../../../fakes/fake_club_info_repository.dart';
import '../../../../fakes/fake_event_repository.dart';
import '../../../../fakes/fake_member_repository.dart';
import '../../../../fakes/fake_project_repository.dart';
import '../../../../helpers/pump_app.dart';

final class _FailingJoinApplicationRepository
    implements JoinApplicationRepository {
  @override
  Future<FirestoreResult<List<JoinApplicationModel>>>
  fetchApplications() async =>
      const FirebaseFailure(FirestoreError.unavailable);

  @override
  Future<FirestoreResult<List<JoinApplicationModel>>>
  fetchDeletedApplications() => throw UnimplementedError();

  @override
  Future<FirestoreResult<JoinApplicationModel>> submitApplication(
    JoinApplicationModel application,
  ) => throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> softDeleteApplication(String id) =>
      throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> restoreApplication(String id) =>
      throw UnimplementedError();
}

List<Map<String, Object?>> _readMockList(String name) => (jsonDecode(
  File('assets/mock/$name.json').readAsStringSync(),
) as List<Object?>).cast<Map<String, Object?>>();

Map<String, Object?> _readMockMap(String name) =>
    jsonDecode(File('assets/mock/$name.json').readAsStringSync())
        as Map<String, Object?>;

void main() {
  late ProviderContainer container;

  setUp(() async {
    await setUpTestDependencies();
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  test(
    'sahte veriden canlı kayıt sayılarını ve pasif üyeleri hesaplar',
    () async {
      final now = FakeAppClock.defaultNow;
      final rawEvents = _readMockList('events')
          .where((e) => e['isDeleted'] != true)
          .map((e) => EventModel.fromJson(e, id: (e['id'] as String?) ?? ''))
          .toList();
      final expectedUpcoming = rawEvents
          .where((e) => e.isUpcomingAt(now))
          .length;
      final expectedPast = rawEvents.length - expectedUpcoming;

      final rawMembers = _readMockList('members')
          .where((m) => m['isDeleted'] != true)
          .map((m) => MemberModel.fromJson(m, id: (m['id'] as String?) ?? ''))
          .toList();
      final expectedMembers = rawMembers.length;
      final expectedActive = rawMembers.where((m) => m.isActive).length;

      final expectedProjects = _readMockList('projects')
          .where((p) => p['isDeleted'] != true)
          .length;
      final expectedOpen = ClubInfoModel.fromJson(
        _readMockMap('club_info'),
      ).isApplicationOpen;

      await container.read(adminDashboardViewModelProvider.notifier).fetch();

      final state = container.read(adminDashboardViewModelProvider);
      expect(state.hasFetched, isTrue);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(state.upcomingEventCount, expectedUpcoming);
      expect(state.pastEventCount, expectedPast);
      expect(state.memberCount, expectedMembers);
      expect(state.activeMemberCount, expectedActive);
      expect(state.memberCount, greaterThan(state.activeMemberCount));
      expect(state.projectCount, expectedProjects);
      expect(state.applicationCount, 0);
      expect(state.isApplicationOpen, expectedOpen);
    },
  );

  test('fetchMembers includeInactive: true ile çağrılır', () async {
    final fakeMembers = FakeMemberRepository(
      const FirebaseSuccess([
        MemberModel(id: 'm1', name: 'Aktif'),
        MemberModel(id: 'm2', name: 'Pasif', isActive: false),
      ]),
    );
    await GetIt.I.unregister<MemberRepository>();
    GetIt.I.registerSingleton<MemberRepository>(fakeMembers);

    await container.read(adminDashboardViewModelProvider.notifier).fetch();

    expect(fakeMembers.includeInactiveCalls, [true]);
    final state = container.read(adminDashboardViewModelProvider);
    expect(state.memberCount, 2);
    expect(state.activeMemberCount, 1);
  });

  test(
    'yaklaşan ve geçmiş etkinlik ayrımı AppClock anına göre yapılır',
    () async {
      final fakeEvents = FakeEventRepository(
        FirebaseSuccess([
          EventModel(
            id: 'e-past',
            name: 'Geçmiş',
            eventTime: FakeAppClock.defaultNow.subtract(
              const Duration(days: 1),
            ),
          ),
          EventModel(
            id: 'e-now',
            name: 'Tam şimdi',
            eventTime: FakeAppClock.defaultNow,
          ),
          EventModel(
            id: 'e-future',
            name: 'Gelecek',
            eventTime: FakeAppClock.defaultNow.add(const Duration(hours: 1)),
          ),
        ]),
      );
      await GetIt.I.unregister<EventRepository>();
      GetIt.I.registerSingleton<EventRepository>(fakeEvents);

      await container.read(adminDashboardViewModelProvider.notifier).fetch();

      final state = container.read(adminDashboardViewModelProvider);
      expect(state.upcomingEventCount, 1);
      expect(state.pastEventCount, 2);
    },
  );

  group('beş repositoryden herhangi biri hata verirse isError true olur', () {
    test('EventRepository hatası', () async {
      await GetIt.I.unregister<EventRepository>();
      GetIt.I.registerSingleton<EventRepository>(
        FakeEventRepository(const FirebaseFailure(FirestoreError.unavailable)),
      );

      await container.read(adminDashboardViewModelProvider.notifier).fetch();

      final state = container.read(adminDashboardViewModelProvider);
      expect(state.isError, isTrue);
      expect(state.isFetching, isFalse);
    });

    test('MemberRepository hatası', () async {
      await GetIt.I.unregister<MemberRepository>();
      GetIt.I.registerSingleton<MemberRepository>(
        FakeMemberRepository(const FirebaseFailure(FirestoreError.unavailable)),
      );

      await container.read(adminDashboardViewModelProvider.notifier).fetch();

      final state = container.read(adminDashboardViewModelProvider);
      expect(state.isError, isTrue);
      expect(state.isFetching, isFalse);
    });

    test('ProjectRepository hatası', () async {
      await GetIt.I.unregister<ProjectRepository>();
      GetIt.I.registerSingleton<ProjectRepository>(
        FakeProjectRepository(
          const FirebaseFailure(FirestoreError.unavailable),
        ),
      );

      await container.read(adminDashboardViewModelProvider.notifier).fetch();

      final state = container.read(adminDashboardViewModelProvider);
      expect(state.isError, isTrue);
      expect(state.isFetching, isFalse);
    });

    test('JoinApplicationRepository hatası', () async {
      await GetIt.I.unregister<JoinApplicationRepository>();
      GetIt.I.registerSingleton<JoinApplicationRepository>(
        _FailingJoinApplicationRepository(),
      );

      await container.read(adminDashboardViewModelProvider.notifier).fetch();

      final state = container.read(adminDashboardViewModelProvider);
      expect(state.isError, isTrue);
      expect(state.isFetching, isFalse);
    });

    test('ClubInfoRepository hatası', () async {
      await GetIt.I.unregister<ClubInfoRepository>();
      GetIt.I.registerSingleton<ClubInfoRepository>(
        FakeClubInfoRepository(
          const FirebaseFailure(FirestoreError.unavailable),
        ),
      );

      await container.read(adminDashboardViewModelProvider.notifier).fetch();

      final state = container.read(adminDashboardViewModelProvider);
      expect(state.isError, isTrue);
      expect(state.isFetching, isFalse);
    });
  });

  test('okuma sürerken ikinci fetch repositoryleri yeniden çağırmaz', () async {
    final pending = Completer<FirestoreResult<List<EventModel>>>();
    final fakeEvents = FakeEventRepository(const FirebaseSuccess([]))
      ..pending = pending;
    await GetIt.I.unregister<EventRepository>();
    GetIt.I.registerSingleton<EventRepository>(fakeEvents);

    final notifier = container.read(adminDashboardViewModelProvider.notifier);
    final first = notifier.fetch();
    expect(container.read(adminDashboardViewModelProvider).isFetching, isTrue);

    await notifier.fetch();
    expect(fakeEvents.fetchCount, 1);

    pending.complete(const FirebaseSuccess([]));
    await first;
    expect(container.read(adminDashboardViewModelProvider).isFetching, isFalse);
  });
}
