import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/core/error/app_logger.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_applications_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_applications_view_model.g.dart';

/// Admin başvurular listesini yöneten otomatik kapanan view model.
///
/// Ekrandan çıkınca veri bellekten düşer; günlük kayıtlarına yalnızca hata
/// kodu yazılır, kişisel veri aktarılmaz.
@riverpod
final class AdminApplicationsViewModel extends _$AdminApplicationsViewModel
    with ProjectDependencyMixin {
  int _requestId = 0;

  @override
  AdminApplicationsState build() => const AdminApplicationsState();

  /// Aktif görünüme (canlı ya da silinmiş) göre başvuruları okur.
  ///
  /// Okuma sürüyorsa ikinci isteği başlatmaz.
  Future<void> fetch() async {
    if (state.isFetching) return;
    await _loadCurrent(showDeleted: state.showDeleted);
  }

  /// "Silinenleri göster" anahtarını değiştirir, listeyi boşaltıp diğer listeyi
  /// okur.
  Future<void> setShowDeleted(bool value) async {
    if (value == state.showDeleted) return;
    state = state.copyWith(
      showDeleted: value,
      applications: const [],
      isError: false,
      hasFetched: false,
    );
    await _loadCurrent(showDeleted: value);
  }

  Future<void> _loadCurrent({required bool showDeleted}) async {
    final requestId = ++_requestId;
    state = state.copyWith(isFetching: true, isError: false);

    final result = showDeleted
        ? await joinApplicationRepository.fetchDeletedApplications()
        : await joinApplicationRepository.fetchApplications();
    if (!ref.mounted || requestId != _requestId) return;

    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        applications: List.unmodifiable(data),
        isFetching: false,
        isError: false,
        hasFetched: true,
      ),
      FirebaseFailure(:final error) => () {
        AppLogger.warn('Başvurular yüklenemedi: ${error.name}');
        return state.copyWith(
          isFetching: false,
          isError: true,
          hasFetched: true,
        );
      }(),
    };
  }

  /// [id] kimlikli başvuruyu silinmiş işaretler (soft delete, D-10).
  Future<bool> softDelete(String id) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));

    final result = await joinApplicationRepository.softDeleteApplication(id);
    if (!ref.mounted) return false;

    final nextBusy = Set<String>.of(state.busyIds)..remove(id);
    return switch (result) {
      FirebaseSuccess() => () {
        state = state.copyWith(
          applications: state.showDeleted
              ? state.applications
              : List.unmodifiable(
                  state.applications.where((item) => item.id != id),
                ),
          busyIds: Set.unmodifiable(nextBusy),
        );
        return true;
      }(),
      FirebaseFailure(:final error) => () {
        AppLogger.warn('Başvuru silinemedi: ${error.name}');
        state = state.copyWith(busyIds: Set.unmodifiable(nextBusy));
        return false;
      }(),
    };
  }

  /// [id] kimlikli silinmiş başvuruyu geri alır.
  Future<bool> restore(String id) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));

    final result = await joinApplicationRepository.restoreApplication(id);
    if (!ref.mounted) return false;

    final nextBusy = Set<String>.of(state.busyIds)..remove(id);
    return switch (result) {
      FirebaseSuccess() => () {
        state = state.copyWith(
          applications: state.showDeleted
              ? List.unmodifiable(
                  state.applications.where((item) => item.id != id),
                )
              : state.applications,
          busyIds: Set.unmodifiable(nextBusy),
        );
        return true;
      }(),
      FirebaseFailure(:final error) => () {
        AppLogger.warn('Başvuru geri alınamadı: ${error.name}');
        state = state.copyWith(busyIds: Set.unmodifiable(nextBusy));
        return false;
      }(),
    };
  }
}
