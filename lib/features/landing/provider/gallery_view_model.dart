import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/landing/provider/gallery_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'gallery_view_model.g.dart';

/// Galeri bölümünün view model'i.
///
/// Galeri kayıtlarını [GalleryRepository] üzerinden bir kez okur; hatadan sonra
/// tekrar çağrıldığında yeniden dener.
@riverpod
final class GalleryViewModel extends _$GalleryViewModel
    with ProjectDependencyMixin {
  bool _hasLoaded = false;

  @override
  GalleryState build() => const GalleryState();

  /// Galeri kayıtlarını okur. Okuma sürüyorsa ya da veri zaten başarıyla
  /// okunduysa yeniden istek atmaz.
  Future<void> fetch() async {
    if (state.isFetching || _hasLoaded) return;
    state = state.copyWith(isFetching: true, isError: false);
    final result = await galleryRepository.fetchGallery();
    if (!ref.mounted) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => _onSuccess(data),
      FirebaseFailure() => state.copyWith(isFetching: false, isError: true),
    };
  }

  GalleryState _onSuccess(List<GalleryItemModel> data) {
    _hasLoaded = true;
    return state.copyWith(
      items: List.unmodifiable(data),
      isFetching: false,
    );
  }
}
