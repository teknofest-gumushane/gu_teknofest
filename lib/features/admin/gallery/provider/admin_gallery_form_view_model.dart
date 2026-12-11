import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_form_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/mixin/form_validation_mixin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_gallery_form_view_model.g.dart';

/// Admin galeri öğesi düzenleme formunu yöneten view model.
@riverpod
final class AdminGalleryFormViewModel extends _$AdminGalleryFormViewModel
    with ProjectDependencyMixin, FormValidationMixin<AdminGalleryField> {
  @override
  AdminGalleryFormState build() => const AdminGalleryFormState();

  /// `fetchGallery()` içinde [id] ile kaydı bulur; yoksa `isNotFound` olur.
  Future<void> load(String id) async {
    if (state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
      isLoadError: false,
      isNotFound: false,
    );

    final result = await galleryRepository.fetchGallery();
    if (!ref.mounted) return;

    switch (result) {
      case FirebaseFailure():
        state = state.copyWith(isLoading: false, isLoadError: true);
      case FirebaseSuccess(:final data):
        GalleryItemModel? match;
        for (final item in data) {
          if (item.id == id) {
            match = item;
            break;
          }
        }
        if (match == null) {
          state = state.copyWith(isLoading: false, isNotFound: true);
          return;
        }
        state = state.copyWith(
          isLoading: false,
          original: match,
          imagePath: match.imagePath,
        );
    }
  }

  /// Formdaki görseli [path] ile değiştirir; `null` yok sayılır (galeri
  /// görseli zorunludur, kaldırılamaz).
  void setImagePath(String? path) {
    if (path == null) return;
    state = state.copyWith(imagePath: path);
  }

  /// Yalnızca düzenleme; `state.original` üzerinden kopyalayarak `id`,
  /// `createdAt` ve `createdBy` alanlarını korur, görsel yolunu
  /// `state.imagePath`'ten yazar (`original` `null` ise hiçbir şey yapmaz).
  Future<void> save({
    required String title,
    required String description,
    required String displayOrder,
  }) async {
    final original = state.original;
    if (state.isSaving || original == null) return;

    final errors = validateFields({
      AdminGalleryField.title: () =>
          lengthError(title, min: 0, max: Limits.shortTextMaxLength),
      AdminGalleryField.description: () =>
          lengthError(description, min: 0, max: Limits.longTextMaxLength),
      AdminGalleryField.displayOrder: () =>
          intError(displayOrder, min: 0, max: Limits.displayOrderMax),
    });

    if (errors.isNotEmpty) {
      state = state.copyWith(
        errors: Map.unmodifiable(errors),
        isError: false,
      );
      return;
    }

    final parsedOrder = parseInt(displayOrder);
    if (parsedOrder == null) {
      state = state.copyWith(
        errors: const {
          AdminGalleryField.displayOrder: FormFieldError.invalidFormat,
        },
        isError: false,
      );
      return;
    }

    state = state.copyWith(
      errors: const {},
      isSaving: true,
      isError: false,
    );

    final trimmedTitle = title.trim();
    final trimmedDescription = description.trim();
    final updated = original.copyWith(
      imagePath: state.imagePath ?? original.imagePath,
      title: trimmedTitle,
      description: trimmedDescription.isEmpty ? null : trimmedDescription,
      clearDescription: trimmedDescription.isEmpty,
      displayOrder: parsedOrder,
    );

    final result = await galleryRepository.saveGalleryItem(updated);
    if (!ref.mounted) return;

    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        isSaving: false,
        isError: false,
        saved: data,
      ),
      FirebaseFailure() => state.copyWith(
        isSaving: false,
        isError: true,
      ),
    };
  }

  /// Kullanıcı [field] alanını düzenlediğinde o alanın hatasını kaldırır.
  void clearError(AdminGalleryField field) {
    if (!state.errors.containsKey(field)) return;
    final next = Map<AdminGalleryField, FormFieldError>.of(state.errors)
      ..remove(field);
    state = state.copyWith(errors: Map.unmodifiable(next));
  }
}
