import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/provider/team_state.dart';
import 'package:gu_teknofest/features/landing/provider/team_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_member_repository.dart';

const _members = [
  MemberModel(
    id: 'm1',
    name: 'Ayşe Demir',
    title: 'Kulüp Başkanı',
    displayOrder: 1,
  ),
  MemberModel(
    id: 'm2',
    name: 'Mehmet Yılmaz',
    title: 'Teknik Lider',
    displayOrder: 2,
  ),
];

const FirestoreResult<List<MemberModel>> _failure = FirebaseFailure(
  FirestoreError.unavailable,
);

void main() {
  group('TeamViewModel', () {
    late FakeMemberRepository fake;
    late ProviderContainer container;

    Future<void> setUpContainer(
      FirestoreResult<List<MemberModel>> result,
    ) async {
      await ProjectDependency.reset();
      fake = FakeMemberRepository(result);
      GetIt.I.registerSingleton<MemberRepository>(fake);
      container = ProviderContainer();
      addTearDown(() async {
        container.dispose();
        await ProjectDependency.reset();
      });
    }

    test('başlangıç durumu boştur ve okuma başlatmaz', () async {
      await setUpContainer(const FirebaseSuccess(_members));

      expect(container.read(teamViewModelProvider), const TeamState());
      expect(fake.fetchCount, 0);
    });

    test(
      'fetch başarıda üyeleri yazar ve includeInactive false verir',
      () async {
        await setUpContainer(const FirebaseSuccess(_members));

        await container.read(teamViewModelProvider.notifier).fetch();

        final state = container.read(teamViewModelProvider);
        expect(state.members, _members);
        expect(state.isFetching, isFalse);
        expect(state.isError, isFalse);
        expect(fake.fetchCount, 1);
        expect(fake.includeInactiveCalls, [false]);
      },
    );

    test('fetch hatada isError true yapar', () async {
      await setUpContainer(_failure);

      await container.read(teamViewModelProvider.notifier).fetch();

      final state = container.read(teamViewModelProvider);
      expect(state.members, isEmpty);
      expect(state.isFetching, isFalse);
      expect(state.isError, isTrue);
      expect(fake.fetchCount, 1);
    });

    test(
      'tek okuma: okuma sürerken ve başarıdan sonra tekrar okumaz',
      () async {
        await setUpContainer(const FirebaseSuccess(_members));
        final completer = Completer<FirestoreResult<List<MemberModel>>>();
        fake.pending = completer;

        final notifier = container.read(teamViewModelProvider.notifier);
        final first = notifier.fetch();
        expect(container.read(teamViewModelProvider).isFetching, isTrue);

        // Okuma sürerken ikinci çağrı yok sayılır.
        await notifier.fetch();
        expect(fake.fetchCount, 1);

        completer.complete(const FirebaseSuccess(_members));
        await first;

        // Başarıdan sonra tekrar çağrı yine okumaz.
        await notifier.fetch();
        expect(fake.fetchCount, 1);
      },
    );

    test('hatadan sonra fetch yeniden dener ve başarıya döner', () async {
      await setUpContainer(_failure);
      final notifier = container.read(teamViewModelProvider.notifier);

      await notifier.fetch();
      expect(container.read(teamViewModelProvider).isError, isTrue);

      fake.result = const FirebaseSuccess(_members);
      await notifier.fetch();

      final state = container.read(teamViewModelProvider);
      expect(state.isError, isFalse);
      expect(state.isFetching, isFalse);
      expect(state.members, _members);
      expect(fake.fetchCount, 2);
    });
  });
}
