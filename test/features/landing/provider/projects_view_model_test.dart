import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/provider/projects_state.dart';
import 'package:gu_teknofest/features/landing/provider/projects_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_project_repository.dart';

void main() {
  const first = ProjectModel(
    id: 'p1',
    name: 'Birinci Proje',
    tags: ['Robotik'],
    displayOrder: 1,
  );
  const second = ProjectModel(
    id: 'p2',
    name: 'İkinci Proje',
    tags: ['Web'],
    status: ProjectStatus.completed,
    displayOrder: 2,
  );

  late FakeProjectRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeProjectRepository(const FirebaseSuccess([first, second]));
    GetIt.I.registerSingleton<ProjectRepository>(fake);
    container = ProviderContainer()
      ..listen(projectsViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  group('ProjectsViewModel', () {
    test('başlangıç durumu boştur ve repository çağrılmaz', () {
      expect(container.read(projectsViewModelProvider), const ProjectsState());
      expect(fake.fetchCount, 0);
    });

    test('fetch projeleri repository sırasıyla yükler', () async {
      await container.read(projectsViewModelProvider.notifier).fetch();

      final state = container.read(projectsViewModelProvider);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(state.projects, [first, second]);
      expect(fake.fetchCount, 1);
    });

    test('okuma sürerken isFetching true olur, bitince false döner', () async {
      final completer = Completer<FirestoreResult<List<ProjectModel>>>();
      fake.pending = completer;

      final states = <ProjectsState>[];
      container.listen(
        projectsViewModelProvider,
        (_, next) => states.add(next),
      );

      final future = container.read(projectsViewModelProvider.notifier).fetch();
      expect(
        container.read(projectsViewModelProvider),
        const ProjectsState(isFetching: true),
      );

      completer.complete(const FirebaseSuccess([first]));
      await future;

      expect(states, const [
        ProjectsState(isFetching: true),
        ProjectsState(projects: [first]),
      ]);
    });

    test('hata durumunda isError true olur ve tekrar denenebilir', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);
      final notifier = container.read(projectsViewModelProvider.notifier);

      await notifier.fetch();
      expect(container.read(projectsViewModelProvider).isError, isTrue);
      expect(container.read(projectsViewModelProvider).isFetching, isFalse);
      expect(fake.fetchCount, 1);

      fake.result = const FirebaseSuccess([first, second]);
      await notifier.fetch();

      final state = container.read(projectsViewModelProvider);
      expect(fake.fetchCount, 2);
      expect(state.isError, isFalse);
      expect(state.isFetching, isFalse);
      expect(state.projects, [first, second]);
    });

    test('okuma sürerken art arda iki fetch tek okuma yapar', () async {
      final completer = Completer<FirestoreResult<List<ProjectModel>>>();
      fake.pending = completer;
      final notifier = container.read(projectsViewModelProvider.notifier);

      final call1 = notifier.fetch();
      final call2 = notifier.fetch();
      expect(fake.fetchCount, 1);

      completer.complete(const FirebaseSuccess([first]));
      await Future.wait([call1, call2]);

      expect(fake.fetchCount, 1);
    });

    test('selectTag, setQuery ve clearFilters state i günceller', () async {
      final notifier = container.read(projectsViewModelProvider.notifier);
      await notifier.fetch();

      notifier.selectTag('Robotik');
      expect(container.read(projectsViewModelProvider).selectedTag, 'Robotik');

      notifier.selectTag('Web');
      expect(container.read(projectsViewModelProvider).selectedTag, 'Web');

      notifier.setQuery('ikinci');
      expect(container.read(projectsViewModelProvider).query, 'ikinci');

      notifier.selectTag(null);
      expect(container.read(projectsViewModelProvider).selectedTag, isNull);
      expect(container.read(projectsViewModelProvider).query, 'ikinci');

      notifier
        ..selectTag('Web')
        ..clearFilters();
      final cleared = container.read(projectsViewModelProvider);
      expect(cleared.selectedTag, isNull);
      expect(cleared.query, isEmpty);
      expect(cleared.projects, [first, second]);
    });

    test('okuma sürerken container kapanırsa hata fırlatmaz', () async {
      final completer = Completer<FirestoreResult<List<ProjectModel>>>();
      fake.pending = completer;

      final future = container.read(projectsViewModelProvider.notifier).fetch();
      container.dispose();
      completer.complete(const FirebaseSuccess([first]));

      await expectLater(future, completes);
    });
  });

  group('FakeProjectRepository', () {
    test('yazma ve silme metotları desteklenmez', () {
      expect(() => fake.saveProject(first), throwsUnimplementedError);
      expect(() => fake.softDeleteProject('p1'), throwsUnimplementedError);
      expect(() => fake.restoreProject('p1'), throwsUnimplementedError);
    });
  });
}
