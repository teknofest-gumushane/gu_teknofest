import 'dart:math' as math;

import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_project_form_state.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/mixin/form_validation_mixin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_project_form_view_model.g.dart';

/// Admin proje ekleme / düzenleme formunu yöneten view model.
@riverpod
final class AdminProjectFormViewModel extends _$AdminProjectFormViewModel
    with ProjectDependencyMixin, FormValidationMixin<AdminProjectField> {
  @override
  AdminProjectFormState build() => const AdminProjectFormState();

  /// `fetchProjects()` okur; [id] doluysa canlı listeden kaydı bulur (yoksa
  /// `isNotFound`) ve `tags` / `status` / `draftId` / `imagePath` alanlarını
  /// kayıttan kurar; boşsa `suggestedOrder` değerini hesaplar.
  ///
  /// Eklemede `draftId` boşsa okumadan önce `newProjectId()` ile ayrılır;
  /// yeniden denemede değişmez (D-46).
  Future<void> load({String? id}) async {
    if (state.isLoading) return;
    final allocateDraft = id == null && state.draftId.isEmpty;
    state = state.copyWith(
      isLoading: true,
      isLoadError: false,
      isNotFound: false,
      draftId: allocateDraft ? projectRepository.newProjectId() : null,
    );

    final result = await projectRepository.fetchProjects();
    if (!ref.mounted) return;

    switch (result) {
      case FirebaseFailure():
        state = state.copyWith(isLoading: false, isLoadError: true);
      case FirebaseSuccess(:final data):
        if (id == null) {
          final nextOrder = data.isEmpty
              ? 0
              : math.max(
                  0,
                  data.map((project) => project.displayOrder).reduce(math.max) +
                      1,
                );
          state = state.copyWith(
            isLoading: false,
            suggestedOrder: nextOrder,
            tags: const [],
            status: ProjectStatus.active,
          );
          return;
        }
        ProjectModel? match;
        for (final project in data) {
          if (project.id == id) {
            match = project;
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
          tags: List.unmodifiable(match.tags),
          status: match.status,
          draftId: match.id,
          imagePath: match.imagePath,
          clearImagePath: match.imagePath == null,
        );
    }
  }

  /// Kurala uyarsa etiketi ekler ve `true` döner (alan temizlensin diye);
  /// uymazsa `tags` hatası yazar ya da boş/yineleyen etiketi yok sayar.
  bool addTag(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.runes.length > Limits.tagMaxLength) {
      _setTagError(FormFieldError.tooLong);
      return false;
    }
    final normalized = trimmed.trLower();
    if (state.tags.any((tag) => tag.trLower() == normalized)) {
      clearError(AdminProjectField.tags);
      return false;
    }
    if (state.tags.length >= Limits.tagsMaxCount) {
      _setTagError(FormFieldError.limitExceeded);
      return false;
    }
    final nextErrors = Map<AdminProjectField, FormFieldError>.of(state.errors)
      ..remove(AdminProjectField.tags);
    state = state.copyWith(
      tags: List.unmodifiable([...state.tags, trimmed]),
      errors: Map.unmodifiable(nextErrors),
    );
    return true;
  }

  /// [tag] etiketini listeden kaldırır.
  void removeTag(String tag) {
    if (!state.tags.contains(tag)) return;
    final nextErrors = Map<AdminProjectField, FormFieldError>.of(state.errors)
      ..remove(AdminProjectField.tags);
    state = state.copyWith(
      tags: List.unmodifiable(state.tags.where((item) => item != tag)),
      errors: Map.unmodifiable(nextErrors),
    );
  }

  /// Formdaki kapak görselini değiştirir; null kaldırır (dosya silinmez).
  void setImagePath(String? path) {
    if (state.imagePath == path) return;
    state = state.copyWith(imagePath: path, clearImagePath: path == null);
  }

  /// Seçili proje durumunu değiştirir.
  void setStatus(ProjectStatus status) {
    if (state.status == status) return;
    state = state.copyWith(status: status);
  }

  /// Alanları doğrular; hata yoksa kaydeder. Eklemede kaydı `draftId`
  /// kimliğiyle `createProject` ile oluşturur; düzenlemede `state.original`
  /// üzerinden kopyalayarak `id`, `createdAt`, `createdBy` alanlarını korur.
  /// Her iki durumda da formdaki `imagePath` yazılır (`null` = kaldır).
  Future<void> save({
    required String name,
    required String description,
    required String displayOrder,
  }) async {
    if (state.isSaving) return;

    final errors = validateFields({
      AdminProjectField.name: () => lengthError(
        name,
        min: Limits.nameMinLength,
        max: Limits.shortTextMaxLength,
      ),
      AdminProjectField.description: () =>
          lengthError(description, min: 0, max: Limits.longTextMaxLength),
      AdminProjectField.displayOrder: () =>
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
          AdminProjectField.displayOrder: FormFieldError.invalidFormat,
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

    final trimmedName = name.trim();
    final trimmedDescription = description.trim();
    final original = state.original;
    final imagePath = state.imagePath;
    final result = original != null
        ? await projectRepository.saveProject(
            original.copyWith(
              name: trimmedName,
              description: trimmedDescription,
              imagePath: imagePath,
              clearImagePath: imagePath == null,
              tags: List.unmodifiable(state.tags),
              status: state.status,
              displayOrder: parsedOrder,
            ),
          )
        : await projectRepository.createProject(
            ProjectModel(
              id: state.draftId,
              name: trimmedName,
              description: trimmedDescription,
              imagePath: imagePath,
              tags: List.unmodifiable(state.tags),
              status: state.status,
              displayOrder: parsedOrder,
            ),
          );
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
  void clearError(AdminProjectField field) {
    if (!state.errors.containsKey(field)) return;
    final next = Map<AdminProjectField, FormFieldError>.of(state.errors)
      ..remove(field);
    state = state.copyWith(errors: Map.unmodifiable(next));
  }

  void _setTagError(FormFieldError error) {
    final next = Map<AdminProjectField, FormFieldError>.of(state.errors)
      ..[AdminProjectField.tags] = error;
    state = state.copyWith(errors: Map.unmodifiable(next));
  }
}
