import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_gallery_view_model.g.dart';

/// Admin galeri listesini okuyan, silen ve geri alan view model.
@riverpod
final class AdminGalleryViewModel extends _$AdminGalleryViewModel
    with ProjectDependencyMixin {
  int _requestId = 0;

  @override
  AdminGalleryState build() => const AdminGalleryState();

  /// Aktif görünüme (canlı ya da silinmiş) göre galeri kayıtlarını okur.
  /// Okuma sürüyorsa ikinci isteği başlatmaz.
  Future<void> fetch() async {
    if (state.isFetching) return;
    await _loadCurrent(showDeleted: state.showDeleted);
  }

  /// "Silinenleri göster" geçişini yapar ve ilgili listeyi okur.
  Future<void> setShowDeleted(bool value) async {
    if (value == state.showDeleted) return;
    state = state.copyWith(
      showDeleted: value,
      items: const [],
      isError: false,
      hasFetched: false,
    );
    await _loadCurrent(showDeleted: value);
  }

  Future<void> _loadCurrent({required bool showDeleted}) async {
    final requestId = ++_requestId;
    state = state.copyWith(isFetching: true, isError: false);

    final result = showDeleted
        ? await galleryRepository.fetchDeletedGalleryItems()
        : await galleryRepository.fetchGallery();
    if (!ref.mounted || requestId != _requestId) return;

    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        items: List.unmodifiable(data),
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

  /// [id] kimlikli galeri kaydını silinmiş işaretler (soft delete, D-10).
  Future<bool> softDelete(String id) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));

    final result = await galleryRepository.softDeleteGalleryItem(id);
    if (!ref.mounted) return false;

    final nextBusy = Set<String>.of(state.busyIds)..remove(id);
    return switch (result) {
      FirebaseSuccess() => () {
        state = state.copyWith(
          items: state.showDeleted
              ? state.items
              : List.unmodifiable(state.items.where((item) => item.id != id)),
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

  /// [id] kimlikli silinmiş galeri kaydını geri alır.
  Future<bool> restore(String id) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));

    final result = await galleryRepository.restoreGalleryItem(id);
    if (!ref.mounted) return false;

    final nextBusy = Set<String>.of(state.busyIds)..remove(id);
    return switch (result) {
      FirebaseSuccess() => () {
        state = state.copyWith(
          items: state.showDeleted
              ? List.unmodifiable(state.items.where((item) => item.id != id))
              : state.items,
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
