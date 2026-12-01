import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/product/image/image_source_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'image_source_view_model.g.dart';

/// Bir depolama yolunu indirilebilir adrese çözen view model (`D-29`).
///
/// Sağlayıcı yola göre parametrelidir (`family`): aynı yol sayfada birden
/// çok kez gösterilse de bir kez çözülür.
@riverpod
final class ImageSourceViewModel extends _$ImageSourceViewModel
    with ProjectDependencyMixin {
  @override
  ImageSourceState build(String path) => const ImageSourceState();

  /// [path] için indirilebilir adresi çözer. Çözme sürüyorsa ya da zaten
  /// çözüldüyse yeniden istek atmaz.
  Future<void> resolve() async {
    if (state.isResolving || state.isResolved) return;
    state = state.copyWith(isResolving: true, isError: false);
    final result = await imageUrlRepository.resolveUrl(path);
    if (!ref.mounted) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        url: data,
        clearUrl: data == null,
        isResolving: false,
        isResolved: true,
        isError: false,
      ),
      FirebaseFailure() => state.copyWith(
        isResolving: false,
        isError: true,
      ),
    };
  }
}
