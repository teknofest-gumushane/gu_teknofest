import 'package:equatable/equatable.dart';
import 'package:tf_data/tf_data.dart';

/// Admin başvurular listesi ekranının durumu.
final class AdminApplicationsState extends Equatable {
  /// Liste durumunu oluşturur.
  const AdminApplicationsState({
    this.applications = const [],
    this.showDeleted = false,
    this.isFetching = false,
    this.isError = false,
    this.hasFetched = false,
    this.busyIds = const {},
  });

  /// Ekranda gösterilen başvurular (canlı ya da silinmiş).
  final List<JoinApplicationModel> applications;

  /// Silinmiş başvurular mı gösteriliyor.
  final bool showDeleted;

  /// Liste okuması sürüyor mu.
  final bool isFetching;

  /// Son okuma hata verdi mi.
  final bool isError;

  /// İlk okuma tamamlandı mı.
  final bool hasFetched;

  /// Silme ya da geri alma işlemi süren başvuru kimlikleri.
  final Set<String> busyIds;

  /// Verilen alanları güncellenmiş yeni kopya döner.
  AdminApplicationsState copyWith({
    List<JoinApplicationModel>? applications,
    bool? showDeleted,
    bool? isFetching,
    bool? isError,
    bool? hasFetched,
    Set<String>? busyIds,
  }) => AdminApplicationsState(
    applications: applications ?? this.applications,
    showDeleted: showDeleted ?? this.showDeleted,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
    hasFetched: hasFetched ?? this.hasFetched,
    busyIds: busyIds ?? this.busyIds,
  );

  @override
  List<Object?> get props => [
    applications,
    showDeleted,
    isFetching,
    isError,
    hasFetched,
    busyIds,
  ];
}
