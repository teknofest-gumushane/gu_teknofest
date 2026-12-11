import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_application_detail_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_join_application_repository.dart';

const _activeApp = JoinApplicationModel(
  id: 'app-active',
  firstName: 'Örnek',
  lastName: 'Başvuran',
  classYear: '2. sınıf',
  department: 'Bilgisayar Mühendisliği',
  email: 'ornek@ornek.test',
  phone: '+905550000000',
);

const _deletedApp = JoinApplicationModel(
  id: 'app-deleted',
  firstName: 'Silinmiş',
  lastName: 'Başvuran',
  classYear: '3. sınıf',
  department: 'Yazılım Mühendisliği',
  email: 'silinmis@ornek.test',
  phone: '+905550000001',
  isDeleted: true,
);

void main() {
  late FakeJoinApplicationRepository repository;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    repository = FakeJoinApplicationRepository()
      ..fetchResult = const FirebaseSuccess([_activeApp])
      ..deletedResult = const FirebaseSuccess([_deletedApp]);
    GetIt.I.registerSingleton<JoinApplicationRepository>(repository);
    container = ProviderContainer();
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  test('canlı listede bulunan başvuru isDeleted: false ile döner', () async {
    final sub = container.listen(
      adminApplicationDetailViewModelProvider,
      (_, _) {},
    );
    addTearDown(sub.close);

    await container
        .read(adminApplicationDetailViewModelProvider.notifier)
        .load('app-active');

    final state = container.read(adminApplicationDetailViewModelProvider);
    expect(state.application, _activeApp);
    expect(state.isDeleted, isFalse);
    expect(state.isLoading, isFalse);
    expect(state.isLoadError, isFalse);
    expect(state.isNotFound, isFalse);
    expect(repository.fetchDeletedCount, 0);
  });

  test(
    'yalnızca silinmiş listede bulunan başvuru isDeleted: true ile döner',
    () async {
      final sub = container.listen(
        adminApplicationDetailViewModelProvider,
        (_, _) {},
      );
      addTearDown(sub.close);

      await container
          .read(adminApplicationDetailViewModelProvider.notifier)
          .load('app-deleted');

      final state = container.read(adminApplicationDetailViewModelProvider);
      expect(state.application, _deletedApp);
      expect(state.isDeleted, isTrue);
      expect(state.isNotFound, isFalse);
      expect(repository.fetchCount, 1);
      expect(repository.fetchDeletedCount, 1);
    },
  );

  test('hiçbir listede olmayan kimlik isNotFound döner', () async {
    final sub = container.listen(
      adminApplicationDetailViewModelProvider,
      (_, _) {},
    );
    addTearDown(sub.close);

    await container
        .read(adminApplicationDetailViewModelProvider.notifier)
        .load('bilinmeyen');

    final state = container.read(adminApplicationDetailViewModelProvider);
    expect(state.application, isNull);
    expect(state.isNotFound, isTrue);
    expect(state.isLoadError, isFalse);
  });

  test('canlı liste okuma hatası isLoadError döner', () async {
    repository.fetchResult = const FirebaseFailure(FirestoreError.unavailable);
    final sub = container.listen(
      adminApplicationDetailViewModelProvider,
      (_, _) {},
    );
    addTearDown(sub.close);

    await container
        .read(adminApplicationDetailViewModelProvider.notifier)
        .load('app-active');

    final state = container.read(adminApplicationDetailViewModelProvider);
    expect(state.isLoadError, isTrue);
    expect(state.isLoading, isFalse);
    expect(state.application, isNull);
  });

  test('silinmiş liste okuma hatası isLoadError döner', () async {
    repository.deletedResult = const FirebaseFailure(
      FirestoreError.unavailable,
    );
    final sub = container.listen(
      adminApplicationDetailViewModelProvider,
      (_, _) {},
    );
    addTearDown(sub.close);

    await container
        .read(adminApplicationDetailViewModelProvider.notifier)
        .load('app-deleted');

    final state = container.read(adminApplicationDetailViewModelProvider);
    expect(state.isLoadError, isTrue);
    expect(state.isLoading, isFalse);
    expect(state.application, isNull);
  });

  test(
    'dinleyici kapatılınca sağlayıcı sıfırlanır (kalıcı tutulmaz)',
    () async {
      final sub = container.listen(
        adminApplicationDetailViewModelProvider,
        (_, _) {},
      );
      await container
          .read(adminApplicationDetailViewModelProvider.notifier)
          .load('app-active');
      expect(
        container.read(adminApplicationDetailViewModelProvider).application,
        _activeApp,
      );

      sub.close();
      await Future<void>.delayed(Duration.zero);

      expect(
        container.read(adminApplicationDetailViewModelProvider).application,
        isNull,
      );
    },
  );
}
