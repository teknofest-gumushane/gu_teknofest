import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_projects_state.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_projects_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_project_repository.dart';

const _liveProjects = [
  ProjectModel(id: 'p1', name: 'Otonom Araç', displayOrder: 1),
  ProjectModel(
    id: 'p2',
    name: 'Web Sitesi',
    status: ProjectStatus.completed,
    displayOrder: 2,
  ),
];

const _deletedProjects = [
  ProjectModel(id: 'p3', name: 'Silinmiş Proje', isDeleted: true),
];

void main() {
  late FakeProjectRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeProjectRepository(const FirebaseSuccess(_liveProjects))
      ..deletedResult = const FirebaseSuccess(_deletedProjects);
    GetIt.I.registerSingleton<ProjectRepository>(fake);
    container = ProviderContainer()
      ..listen(adminProjectsViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  group('AdminProjectsViewModel', () {
    test('başlangıç durumu boştur', () {
      expect(
        container.read(adminProjectsViewModelProvider),
        const AdminProjectsState(),
      );
      expect(fake.fetchCount, 0);
    });

    test('fetch başarıda canlı projeleri doldurur', () async {
      await container.read(adminProjectsViewModelProvider.notifier).fetch();

      final state = container.read(adminProjectsViewModelProvider);
      expect(state.projects, _liveProjects);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(state.hasFetched, isTrue);
      expect(fake.fetchCount, 1);
      expect(fake.fetchDeletedCount, 0);
    });

    test('fetch hatada isError true yapar', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);

      await container.read(adminProjectsViewModelProvider.notifier).fetch();

      final state = container.read(adminProjectsViewModelProvider);
      expect(state.isError, isTrue);
      expect(state.isFetching, isFalse);
      expect(state.hasFetched, isTrue);
      expect(state.projects, isEmpty);
    });

    test('art arda iki fetch çağrısı tek istek yapar', () async {
      final completer = Completer<FirestoreResult<List<ProjectModel>>>();
      fake.pending = completer;
      final notifier = container.read(adminProjectsViewModelProvider.notifier);

      final first = notifier.fetch();
      final second = notifier.fetch();
      expect(fake.fetchCount, 1);

      completer.complete(const FirebaseSuccess(_liveProjects));
      await Future.wait([first, second]);

      expect(fake.fetchCount, 1);
      expect(
        container.read(adminProjectsViewModelProvider).projects,
        _liveProjects,
      );
    });

    test(
      'setShowDeleted true iken fetchDeletedProjects, false iken '
      'fetchProjects çağırır',
      () async {
        final notifier = container.read(
          adminProjectsViewModelProvider.notifier,
        );

        await notifier.setShowDeleted(true);
        var state = container.read(adminProjectsViewModelProvider);
        expect(state.showDeleted, isTrue);
        expect(state.projects, _deletedProjects);
        expect(fake.fetchDeletedCount, 1);
        expect(fake.fetchCount, 0);

        // Aynı değer tekrar verilirse yeni okuma yapmaz.
        await notifier.setShowDeleted(true);
        expect(fake.fetchDeletedCount, 1);

        await notifier.setShowDeleted(false);
        state = container.read(adminProjectsViewModelProvider);
        expect(state.showDeleted, isFalse);
        expect(state.projects, _liveProjects);
        expect(fake.fetchCount, 1);
      },
    );

    test(
      'softDelete busyIds yönetir; başarıda kaydı listeden kaldırır',
      () async {
        final notifier = container.read(
          adminProjectsViewModelProvider.notifier,
        );
        await notifier.fetch();

        final completer = Completer<FirestoreResult<void>>();
        fake.softDeletePending = completer;

        final first = notifier.softDelete('p1');
        expect(
          container.read(adminProjectsViewModelProvider).busyIds,
          const {'p1'},
        );

        // Aynı kimlik için ikinci çağrı işlem sürerken reddedilir.
        final duplicate = await notifier.softDelete('p1');
        expect(duplicate, isFalse);
        expect(fake.softDeletedIds, const ['p1']);

        completer.complete(const FirebaseSuccess(null));
        expect(await first, isTrue);

        final state = container.read(adminProjectsViewModelProvider);
        expect(state.busyIds, isEmpty);
        expect(state.projects.map((p) => p.id), const ['p2']);
      },
    );

    test('softDelete hatada false döner ve kaydı korur', () async {
      final notifier = container.read(adminProjectsViewModelProvider.notifier);
      await notifier.fetch();
      fake.softDeleteResult = const FirebaseFailure(FirestoreError.unavailable);

      final ok = await notifier.softDelete('p1');

      expect(ok, isFalse);
      final state = container.read(adminProjectsViewModelProvider);
      expect(state.busyIds, isEmpty);
      expect(state.projects, _liveProjects);
    });

    test(
      'restore busyIds yönetir; başarıda listeden kaldırır, hatada korur',
      () async {
        final notifier = container.read(
          adminProjectsViewModelProvider.notifier,
        );
        await notifier.setShowDeleted(true);

        // Önce hata.
        fake.restoreResult = const FirebaseFailure(FirestoreError.unavailable);
        expect(await notifier.restore('p3'), isFalse);
        expect(
          container.read(adminProjectsViewModelProvider).projects,
          _deletedProjects,
        );

        // Sonra başarı + busyIds.
        fake.restoreResult = const FirebaseSuccess(null);
        final completer = Completer<FirestoreResult<void>>();
        fake.restorePending = completer;

        final future = notifier.restore('p3');
        expect(
          container.read(adminProjectsViewModelProvider).busyIds,
          const {'p3'},
        );
        expect(await notifier.restore('p3'), isFalse);

        completer.complete(const FirebaseSuccess(null));
        expect(await future, isTrue);

        final state = container.read(adminProjectsViewModelProvider);
        expect(state.busyIds, isEmpty);
        expect(state.projects, isEmpty);
        expect(fake.restoredIds, const ['p3', 'p3']);
      },
    );

    test('okuma sürerken container kapanırsa hata fırlatmaz', () async {
      final completer = Completer<FirestoreResult<List<ProjectModel>>>();
      fake.pending = completer;

      final future = container
          .read(adminProjectsViewModelProvider.notifier)
          .fetch();
      container.dispose();
      completer.complete(const FirebaseSuccess(_liveProjects));

      await expectLater(future, completes);
    });
  });
}
