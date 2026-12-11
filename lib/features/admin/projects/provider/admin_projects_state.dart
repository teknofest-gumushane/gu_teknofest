import 'package:equatable/equatable.dart';
import 'package:tf_data/tf_data.dart';

/// Admin projeler listesi ekranının durumu.
final class AdminProjectsState extends Equatable {
  /// Projeler listesi durumu oluşturur.
  const AdminProjectsState({
    this.projects = const [],
    this.showDeleted = false,
    this.isFetching = false,
    this.isError = false,
    this.hasFetched = false,
    this.busyIds = const {},
  });

  /// Ekranda gösterilen projeler (canlı ya da silinmiş).
  final List<ProjectModel> projects;

  /// "Silinenleri göster" anahtarı açık mı.
  final bool showDeleted;

  /// Liste okuma sürüyor mu.
  final bool isFetching;

  /// Son okuma hatayla sonuçlandı mı.
  final bool isError;

  /// En az bir kez okuma tamamlandı mı.
  final bool hasFetched;

  /// Silme veya geri alma işlemi süren proje kimlikleri.
  final Set<String> busyIds;

  /// Verilen alanları değişmiş kopya.
  AdminProjectsState copyWith({
    List<ProjectModel>? projects,
    bool? showDeleted,
    bool? isFetching,
    bool? isError,
    bool? hasFetched,
    Set<String>? busyIds,
  }) => AdminProjectsState(
    projects: projects ?? this.projects,
    showDeleted: showDeleted ?? this.showDeleted,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
    hasFetched: hasFetched ?? this.hasFetched,
    busyIds: busyIds ?? this.busyIds,
  );

  @override
  List<Object?> get props => [
    projects,
    showDeleted,
    isFetching,
    isError,
    hasFetched,
    busyIds,
  ];
}
