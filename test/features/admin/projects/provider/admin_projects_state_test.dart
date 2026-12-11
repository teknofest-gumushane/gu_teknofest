import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_projects_state.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  const sample = ProjectModel(id: 'p1', name: 'Örnek Proje');

  group('AdminProjectsState', () {
    test('varsayılan değerler boştur', () {
      const state = AdminProjectsState();

      expect(state.projects, isEmpty);
      expect(state.showDeleted, isFalse);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(state.hasFetched, isFalse);
      expect(state.busyIds, isEmpty);
    });

    test('copyWith her alanı ayrı ayrı günceller ve diğerlerini korur', () {
      const initial = AdminProjectsState();

      final withProjects = initial.copyWith(projects: const [sample]);
      expect(withProjects.projects, const [sample]);
      expect(withProjects.showDeleted, isFalse);

      final withDeleted = withProjects.copyWith(showDeleted: true);
      expect(withDeleted.projects, const [sample]);
      expect(withDeleted.showDeleted, isTrue);

      final fetching = withDeleted.copyWith(isFetching: true);
      expect(fetching.isFetching, isTrue);
      expect(fetching.isError, isFalse);

      final errored = fetching.copyWith(isError: true);
      expect(errored.isError, isTrue);
      expect(errored.hasFetched, isFalse);

      final fetched = errored.copyWith(hasFetched: true);
      expect(fetched.hasFetched, isTrue);
      expect(fetched.busyIds, isEmpty);

      final busy = fetched.copyWith(busyIds: const {'p1'});
      expect(busy.busyIds, const {'p1'});
      expect(busy.projects, const [sample]);
    });

    test('eşitlik altı alanın tamamını karşılaştırır', () {
      const a = AdminProjectsState(
        projects: [sample],
        showDeleted: true,
        isFetching: true,
        isError: true,
        hasFetched: true,
        busyIds: {'p1'},
      );
      const b = AdminProjectsState(
        projects: [sample],
        showDeleted: true,
        isFetching: true,
        isError: true,
        hasFetched: true,
        busyIds: {'p1'},
      );

      expect(a, equals(b));
      expect(a, isNot(equals(a.copyWith(projects: const []))));
      expect(a, isNot(equals(a.copyWith(showDeleted: false))));
      expect(a, isNot(equals(a.copyWith(isFetching: false))));
      expect(a, isNot(equals(a.copyWith(isError: false))));
      expect(a, isNot(equals(a.copyWith(hasFetched: false))));
      expect(a, isNot(equals(a.copyWith(busyIds: const {}))));
    });
  });
}
