import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:tf_data/tf_data.dart';

/// Projeler bölümünün okuma, etiket filtresi ve arama durumu.
final class ProjectsState extends Equatable {
  /// Projeler durumu oluşturur.
  const ProjectsState({
    this.projects = const [],
    this.isFetching = false,
    this.isError = false,
    this.selectedTag,
    this.query = '',
  });

  /// Repository'den gelen silinmemiş projeler (`displayOrder` sırasıyla).
  final List<ProjectModel> projects;

  /// Okuma işlemi sürüyor mu.
  final bool isFetching;

  /// Son okuma hatayla sonuçlandı mı.
  final bool isError;

  /// Seçili etiket; `null` ise "Tümü" seçilidir.
  final String? selectedTag;

  /// Arama kutusundaki ham metin.
  final String query;

  /// Projelerdeki tekil etiketler, Türkçe alfabetik sırayla.
  List<String> get tags {
    final unique = <String>{};
    for (final project in projects) {
      unique.addAll(project.tags);
    }
    final sorted = unique.toList()..sort((a, b) => a.trCompareTo(b));
    return List.unmodifiable(sorted);
  }

  /// Seçili etikete ve aramaya uyan projeler (repository sırası korunur).
  List<ProjectModel> get visibleProjects {
    final normalizedQuery = query.trim().trLower();
    final tag = selectedTag;
    if (tag == null && normalizedQuery.isEmpty) {
      return projects;
    }
    return List.unmodifiable(
      projects.where((project) {
        if (tag != null && !project.tags.contains(tag)) return false;
        if (normalizedQuery.isEmpty) return true;
        return project.name.trLower().contains(normalizedQuery) ||
            project.description.trLower().contains(normalizedQuery);
      }),
    );
  }

  /// Etiket seçili ya da boşluk dışı arama metni var mı.
  bool get hasActiveFilter => selectedTag != null || query.trim().isNotEmpty;

  /// Verilen alanları değişmiş kopya; [clearSelectedTag] `true` ise
  /// [selectedTag] `null` ("Tümü") yapılır.
  ProjectsState copyWith({
    List<ProjectModel>? projects,
    bool? isFetching,
    bool? isError,
    String? selectedTag,
    bool clearSelectedTag = false,
    String? query,
  }) => ProjectsState(
    projects: projects ?? this.projects,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
    selectedTag: clearSelectedTag ? null : (selectedTag ?? this.selectedTag),
    query: query ?? this.query,
  );

  @override
  List<Object?> get props => [
    projects,
    isFetching,
    isError,
    selectedTag,
    query,
  ];
}
