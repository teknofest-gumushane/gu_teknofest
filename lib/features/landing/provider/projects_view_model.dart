import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/landing/provider/projects_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'projects_view_model.g.dart';

/// Projeler bölümünün view model'i.
///
/// Projeleri [ProjectRepository] üzerinden okur (silinmemiş, `displayOrder`
/// sırasıyla); etiket seçimi ve arama durumunu yönetir.
@riverpod
final class ProjectsViewModel extends _$ProjectsViewModel
    with ProjectDependencyMixin {
  @override
  ProjectsState build() => const ProjectsState();

  /// Projeleri okur. Okuma zaten sürüyorsa yeniden başlatmaz.
  Future<void> fetch() async {
    if (state.isFetching) return;
    state = state.copyWith(isFetching: true, isError: false);
    final result = await projectRepository.fetchProjects();
    if (!ref.mounted) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        projects: List.unmodifiable(data),
        isFetching: false,
      ),
      FirebaseFailure() => state.copyWith(isFetching: false, isError: true),
    };
  }

  /// Etiket filtresini ayarlar; `null` tüm projeleri gösterir.
  void selectTag(String? tag) {
    state = tag == null
        ? state.copyWith(clearSelectedTag: true)
        : state.copyWith(selectedTag: tag);
  }

  /// Arama metnini günceller.
  void setQuery(String value) {
    state = state.copyWith(query: value);
  }

  /// Etiket filtresini "Tümü"'ne, aramayı boşa çevirir.
  void clearFilters() {
    state = state.copyWith(clearSelectedTag: true, query: '');
  }
}
