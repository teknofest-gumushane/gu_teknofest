import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_projects_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_projects_view_model.g.dart';

/// Admin projeler listesini okuyan, silen ve geri alan view model.
@riverpod
final class AdminProjectsViewModel extends _$AdminProjectsViewModel
    with ProjectDependencyMixin {
  int _requestId = 0;

  @override
  AdminProjectsState build() => const AdminProjectsState();

  /// Aktif görünüme (canlı ya da silinmiş) göre projeleri okur. Okuma
  /// sürüyorsa ikinci isteği başlatmaz.
  Future<void> fetch() async {
    if (state.isFetching) return;
    await _loadCurrent(showDeleted: state.showDeleted);
  }

  /// "Silinenleri göster" geçişini yapar ve ilgili listeyi okur.
  Future<void> setShowDeleted(bool value) async {
    if (value == state.showDeleted) return;
    state = state.copyWith(
      showDeleted: value,
      projects: const [],
      isError: false,
      hasFetched: false,
    );
    await _loadCurrent(showDeleted: value);
  }

  Future<void> _loadCurrent({required bool showDeleted}) async {
    final requestId = ++_requestId;
    state = state.copyWith(isFetching: true, isError: false);

    final result = showDeleted
        ? await projectRepository.fetchDeletedProjects()
        : await projectRepository.fetchProjects();
    if (!ref.mounted || requestId != _requestId) return;

    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        projects: List.unmodifiable(data),
        isFetching: false,
        isError: false,
        hasFetched: true,
      ),
      FirebaseFailure() => state.copyWith(
        isFetching: false,
        isError: true,
        hasFetched: true,
      ),
    };
  }

  /// [id] kimlikli projeyi silinmiş işaretler (soft delete, D-10).
  Future<bool> softDelete(String id) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));

    final result = await projectRepository.softDeleteProject(id);
    if (!ref.mounted) return false;

    final nextBusy = Set<String>.of(state.busyIds)..remove(id);
    return switch (result) {
      FirebaseSuccess() => () {
        state = state.copyWith(
          projects: state.showDeleted
              ? state.projects
              : List.unmodifiable(
                  state.projects.where((project) => project.id != id),
                ),
          busyIds: Set.unmodifiable(nextBusy),
        );
        return true;
      }(),
      FirebaseFailure() => () {
        state = state.copyWith(busyIds: Set.unmodifiable(nextBusy));
        return false;
      }(),
    };
  }

  /// [id] kimlikli silinmiş projeyi geri alır.
  Future<bool> restore(String id) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));

    final result = await projectRepository.restoreProject(id);
    if (!ref.mounted) return false;

    final nextBusy = Set<String>.of(state.busyIds)..remove(id);
    return switch (result) {
      FirebaseSuccess() => () {
        state = state.copyWith(
          projects: state.showDeleted
              ? List.unmodifiable(
                  state.projects.where((project) => project.id != id),
                )
              : state.projects,
          busyIds: Set.unmodifiable(nextBusy),
        );
        return true;
      }(),
      FirebaseFailure() => () {
        state = state.copyWith(busyIds: Set.unmodifiable(nextBusy));
        return false;
      }(),
    };
  }
}
