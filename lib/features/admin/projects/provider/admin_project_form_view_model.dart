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
  /// `isNotFound`) ve `tags` / `status` alanlarını kayıttan kurar; boşsa
  /// `suggestedOrder` değerini hesaplar.
  Future<void> load({String? id}) async {
    if (state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
      isLoadError: false,
      isNotFound: false,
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

  /// Seçili proje durumunu değiştirir.
  void setStatus(ProjectStatus status) {
    if (state.status == status) return;
    state = state.copyWith(status: status);
  }

  /// Alanları doğrular; hata yoksa kaydeder. Düzenlemede `state.original`
  /// üzerinden kopyalayarak `id`, `imagePath`, `createdAt`, `createdBy`
  /// alanlarını korur.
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
    final project = original != null
        ? original.copyWith(
            name: trimmedName,
            description: trimmedDescription,
            tags: List.unmodifiable(state.tags),
            status: state.status,
            displayOrder: parsedOrder,
          )
        : ProjectModel(
            name: trimmedName,
            description: trimmedDescription,
            tags: List.unmodifiable(state.tags),
            status: state.status,
            displayOrder: parsedOrder,
          );

    final result = await projectRepository.saveProject(project);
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
