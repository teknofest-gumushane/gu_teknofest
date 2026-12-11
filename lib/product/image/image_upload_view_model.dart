import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:gu_teknofest/product/image/image_upload_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'image_upload_view_model.g.dart';

/// Tek görseli seçtirip [ImageOwner] klasörüne yükleyen view model (D-46).
///
/// Sağlayıcı sahibe göre parametrelidir (`family`). Yükleme kaydı
/// değiştirmez; yeni yol çağırana döner ve kayda formun "Kaydet"i yazar.
@riverpod
final class ImageUploadViewModel extends _$ImageUploadViewModel
    with ProjectDependencyMixin {
  @override
  ImageUploadState build(ImageOwner owner) => const ImageUploadState();

  /// Tek görsel seçtirir ve [owner] klasörüne yükler; başarıda yeni yol,
  /// aksi halde null.
  ///
  /// Meşgulken ya da kullanıcı vazgeçince `null` döner; iptal hata sayılmaz.
  Future<String?> pickAndUpload() async {
    if (state.isBusy) return null;
    state = state.copyWith(isPicking: true, clearError: true);
    final picked = await imageFilePicker.pickImage();
    if (!ref.mounted) return null;
    if (picked == null) {
      state = state.copyWith(isPicking: false);
      return null;
    }

    state = state.copyWith(isPicking: false, isUploading: true, progress: 0);
    final result = await imageUploadRepository.uploadImage(
      owner: owner,
      bytes: picked.bytes,
      onProgress: (fraction) {
        if (!ref.mounted) return;
        state = state.copyWith(progress: fraction);
      },
    );
    if (!ref.mounted) return null;

    switch (result) {
      case FirebaseSuccess(:final data):
        state = state.copyWith(isUploading: false, progress: 1);
        return data;
      case FirebaseFailure(:final error):
        final uploadError = ImageUploadError.fromStorageError(error);
        state = state.copyWith(
          isUploading: false,
          progress: 0,
          error: uploadError,
          clearError: uploadError == null,
        );
        return null;
    }
  }

  /// Gösterilen hatayı temizler.
  void clearError() => state = state.copyWith(clearError: true);
}
