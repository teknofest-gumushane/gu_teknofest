import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_applications_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_join_application_repository.dart';

const _first = JoinApplicationModel(
  id: 'app-2',
  firstName: 'Örnek',
  lastName: 'Birinci',
  classYear: '2. sınıf',
  department: 'Bilgisayar Mühendisliği',
  email: 'birinci@ornek.test',
  phone: '+905550000001',
);

const _second = JoinApplicationModel(
  id: 'app-1',
  firstName: 'Örnek',
  lastName: 'İkinci',
  classYear: '3. sınıf',
  department: 'Yazılım Mühendisliği',
  email: 'ikinci@ornek.test',
  phone: '+905550000002',
);

const _deleted = JoinApplicationModel(
  id: 'app-del',
  firstName: 'Silinmiş',
  lastName: 'Başvuran',
  classYear: '4. sınıf',
  department: 'Makine Mühendisliği',
  email: 'silinmis@ornek.test',
  phone: '+905550000003',
  isDeleted: true,
);

void main() {
  late FakeJoinApplicationRepository repository;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    repository = FakeJoinApplicationRepository()
      ..fetchResult = const FirebaseSuccess([_first, _second])
      ..deletedResult = const FirebaseSuccess([_deleted]);
    GetIt.I.registerSingleton<JoinApplicationRepository>(repository);
    container = ProviderContainer();
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  test(
    'fetch sırayı korur ve okuma sürerken ikinci çağrıyı engeller',
    () async {
      final pending = Completer<FirestoreResult<List<JoinApplicationModel>>>();
      repository.pendingFetch = pending;

      final sub = container.listen(
        adminApplicationsViewModelProvider,
        (_, _) {},
      );
      addTearDown(sub.close);

      final notifier = container.read(
        adminApplicationsViewModelProvider.notifier,
      );
      final firstCall = notifier.fetch();
      expect(
        container.read(adminApplicationsViewModelProvider).isFetching,
        isTrue,
      );

      await notifier.fetch();
      expect(repository.fetchCount, 1);

      pending.complete(const FirebaseSuccess([_first, _second]));
      await firstCall;

      final state = container.read(adminApplicationsViewModelProvider);
      expect(state.isFetching, isFalse);
      expect(state.hasFetched, isTrue);
      expect(state.isError, isFalse);
      expect(state.applications, const [_first, _second]);
    },
  );

  test('fetch hata dönerse isError true olur', () async {
    repository.fetchResult = const FirebaseFailure(FirestoreError.unavailable);
    final sub = container.listen(adminApplicationsViewModelProvider, (_, _) {});
    addTearDown(sub.close);

    await container.read(adminApplicationsViewModelProvider.notifier).fetch();

    final state = container.read(adminApplicationsViewModelProvider);
    expect(state.isError, isTrue);
    expect(state.isFetching, isFalse);
    expect(state.hasFetched, isTrue);
  });

  test('setShowDeleted true silinenleri, false canlıları okur', () async {
    final sub = container.listen(adminApplicationsViewModelProvider, (_, _) {});
    addTearDown(sub.close);

    final notifier = container.read(
      adminApplicationsViewModelProvider.notifier,
    );
    await notifier.fetch();
    expect(
      container.read(adminApplicationsViewModelProvider).applications,
      const [_first, _second],
    );

    await notifier.setShowDeleted(true);
    expect(repository.fetchDeletedCount, 1);
    expect(
      container.read(adminApplicationsViewModelProvider).showDeleted,
      isTrue,
    );
    expect(
      container.read(adminApplicationsViewModelProvider).applications,
      const [_deleted],
    );

    await notifier.setShowDeleted(false);
    expect(repository.fetchCount, 2);
    expect(
      container.read(adminApplicationsViewModelProvider).showDeleted,
      isFalse,
    );
    expect(
      container.read(adminApplicationsViewModelProvider).applications,
      const [_first, _second],
    );
  });

  test('softDelete başarıda listeden çıkarır ve busyIds yönetir', () async {
    final pendingDelete = Completer<FirestoreResult<void>>();
    repository.pendingSoftDelete = pendingDelete;

    final sub = container.listen(adminApplicationsViewModelProvider, (_, _) {});
    addTearDown(sub.close);

    final notifier = container.read(
      adminApplicationsViewModelProvider.notifier,
    );
    await notifier.fetch();

    final future = notifier.softDelete(_first.id);
    expect(
      container.read(adminApplicationsViewModelProvider).busyIds,
      contains(_first.id),
    );

    pendingDelete.complete(const FirebaseSuccess(null));
    final ok = await future;

    expect(ok, isTrue);
    expect(repository.softDeletedIds, [_first.id]);
    final state = container.read(adminApplicationsViewModelProvider);
    expect(state.busyIds, isEmpty);
    expect(state.applications, const [_second]);
  });

  test('softDelete hata dönerse satır kalır ve false döner', () async {
    repository.softDeleteResult = const FirebaseFailure(
      FirestoreError.unavailable,
    );
    final sub = container.listen(adminApplicationsViewModelProvider, (_, _) {});
    addTearDown(sub.close);

    final notifier = container.read(
      adminApplicationsViewModelProvider.notifier,
    );
    await notifier.fetch();

    final ok = await notifier.softDelete(_first.id);

    expect(ok, isFalse);
    final state = container.read(adminApplicationsViewModelProvider);
    expect(state.busyIds, isEmpty);
    expect(state.applications, const [_first, _second]);
  });

  test(
    'restore başarıda silinenlerden çıkarır; hata dönerse bırakır',
    () async {
      final sub = container.listen(
        adminApplicationsViewModelProvider,
        (_, _) {},
      );
      addTearDown(sub.close);

      final notifier = container.read(
        adminApplicationsViewModelProvider.notifier,
      );
      await notifier.setShowDeleted(true);

      repository.restoreResult = const FirebaseFailure(
        FirestoreError.unavailable,
      );
      expect(await notifier.restore(_deleted.id), isFalse);
      expect(
        container.read(adminApplicationsViewModelProvider).applications,
        const [_deleted],
      );

      final pendingRestore = Completer<FirestoreResult<void>>();
      repository.pendingRestore = pendingRestore;
      final future = notifier.restore(_deleted.id);
      expect(
        container.read(adminApplicationsViewModelProvider).busyIds,
        contains(_deleted.id),
      );

      pendingRestore.complete(const FirebaseSuccess(null));
      expect(await future, isTrue);
      expect(repository.restoredIds, [_deleted.id, _deleted.id]);
      expect(
        container.read(adminApplicationsViewModelProvider).applications,
        isEmpty,
      );
      expect(
        container.read(adminApplicationsViewModelProvider).busyIds,
        isEmpty,
      );
    },
  );

  test('dinleyici kapatılınca state sıfırlanır (otomatik kapanır)', () async {
    final sub = container.listen(adminApplicationsViewModelProvider, (_, _) {});
    await container.read(adminApplicationsViewModelProvider.notifier).fetch();
    expect(
      container.read(adminApplicationsViewModelProvider).applications,
      isNotEmpty,
    );

    sub.close();
    await Future<void>.delayed(Duration.zero);

    final fresh = container.read(adminApplicationsViewModelProvider);
    expect(fresh.applications, isEmpty);
    expect(fresh.hasFetched, isFalse);
  });
}
