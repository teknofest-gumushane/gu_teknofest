import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_state.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_club_info_repository.dart';

void main() {
  const openInfo = ClubInfoModel(
    memberCount: 48,
    activeMemberCount: 21,
    projectCount: 3,
    isApplicationOpen: true,
  );
  const closedInfo = ClubInfoModel(
    memberCount: 12,
    activeMemberCount: 4,
    projectCount: 1,
  );

  late FakeClubInfoRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeClubInfoRepository(const FirebaseSuccess(openInfo));
    GetIt.I.registerSingleton<ClubInfoRepository>(fake);
    container = ProviderContainer()
      ..listen(clubInfoViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  group('ClubInfoViewModel', () {
    test('başlangıç durumu boş ve isApplicationOpen null', () {
      final state = container.read(clubInfoViewModelProvider);

      expect(state, const ClubInfoState());
      expect(state.isApplicationOpen, isNull);
      expect(fake.fetchCount, 0);
    });

    test(
      'fetch başarıda info alanını doldurur ve isApplicationOpen döner',
      () async {
        await container.read(clubInfoViewModelProvider.notifier).fetch();

        final state = container.read(clubInfoViewModelProvider);
        expect(state.info, openInfo);
        expect(state.isFetching, isFalse);
        expect(state.isError, isFalse);
        expect(state.isApplicationOpen, isTrue);
        expect(fake.fetchCount, 1);
      },
    );

    test('fetch başvurular kapalıyken isApplicationOpen false döner', () async {
      fake.result = const FirebaseSuccess(closedInfo);

      await container.read(clubInfoViewModelProvider.notifier).fetch();

      final state = container.read(clubInfoViewModelProvider);
      expect(state.info, closedInfo);
      expect(state.isApplicationOpen, isFalse);
    });

    test(
      'okuma sürerken isFetching true olur ve tamamlanınca false döner',
      () async {
        final completer = Completer<FirestoreResult<ClubInfoModel>>();
        fake.pending = completer;

        final states = <ClubInfoState>[];
        container.listen(
          clubInfoViewModelProvider,
          (_, next) => states.add(next),
        );

        final future = container
            .read(clubInfoViewModelProvider.notifier)
            .fetch();

        expect(
          container.read(clubInfoViewModelProvider),
          const ClubInfoState(isFetching: true),
        );
        expect(
          container.read(clubInfoViewModelProvider).isApplicationOpen,
          isNull,
        );

        completer.complete(const FirebaseSuccess(openInfo));
        await future;

        expect(states, const [
          ClubInfoState(isFetching: true),
          ClubInfoState(info: openInfo),
        ]);
      },
    );

    test('hata durumunda isError true olur ve info null kalır', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);

      await container.read(clubInfoViewModelProvider.notifier).fetch();

      final state = container.read(clubInfoViewModelProvider);
      expect(state.isError, isTrue);
      expect(state.isFetching, isFalse);
      expect(state.info, isNull);
      expect(state.isApplicationOpen, isNull);
      expect(fake.fetchCount, 1);
    });

    test('art arda iki fetch çağrısı tek okuma yapar', () async {
      final completer = Completer<FirestoreResult<ClubInfoModel>>();
      fake.pending = completer;
      final notifier = container.read(clubInfoViewModelProvider.notifier);

      final first = notifier.fetch();
      final second = notifier.fetch();

      expect(fake.fetchCount, 1);

      completer.complete(const FirebaseSuccess(openInfo));
      await Future.wait([first, second]);

      expect(fake.fetchCount, 1);
      expect(container.read(clubInfoViewModelProvider).info, openInfo);
    });

    test('veri varken tekrar fetch çağrıldığında yeniden okumaz', () async {
      final notifier = container.read(clubInfoViewModelProvider.notifier);

      await notifier.fetch();
      await notifier.fetch();

      expect(fake.fetchCount, 1);
      expect(container.read(clubInfoViewModelProvider).info, openInfo);
    });

    test(
      'hatadan sonra retry yeniden okur ve başarıda veriyi doldurur',
      () async {
        fake.result = const FirebaseFailure(FirestoreError.unavailable);
        final notifier = container.read(clubInfoViewModelProvider.notifier);

        await notifier.fetch();
        expect(container.read(clubInfoViewModelProvider).isError, isTrue);
        expect(fake.fetchCount, 1);

        fake.result = const FirebaseSuccess(openInfo);
        await notifier.retry();

        final state = container.read(clubInfoViewModelProvider);
        expect(fake.fetchCount, 2);
        expect(state.isError, isFalse);
        expect(state.isFetching, isFalse);
        expect(state.info, openInfo);
        expect(state.isApplicationOpen, isTrue);
      },
    );

    test('okuma sürerken container kapanırsa hata fırlatmaz', () async {
      final completer = Completer<FirestoreResult<ClubInfoModel>>();
      fake.pending = completer;

      final future = container.read(clubInfoViewModelProvider.notifier).fetch();
      container.dispose();
      completer.complete(const FirebaseSuccess(openInfo));

      await expectLater(future, completes);
    });
  });

  group('FakeClubInfoRepository', () {
    test(
      'saveClubInfo kaydedileni tutar ve varsayılan olarak başarı döner',
      () async {
        final result = await fake.saveClubInfo(openInfo);

        expect(
          result,
          isA<FirebaseSuccess<ClubInfoModel, FirestoreError>>().having(
            (s) => s.data,
            'data',
            openInfo,
          ),
        );
        expect(fake.savedInfos, [openInfo]);
      },
    );
  });
}
