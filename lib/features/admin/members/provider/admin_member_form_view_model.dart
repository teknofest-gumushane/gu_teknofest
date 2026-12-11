import 'dart:math' as math;

import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_member_form_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/mixin/form_validation_mixin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_member_form_view_model.g.dart';

@riverpod
final class AdminMemberFormViewModel extends _$AdminMemberFormViewModel
    with ProjectDependencyMixin, FormValidationMixin<AdminMemberField> {
  @override
  AdminMemberFormState build() => const AdminMemberFormState();

  Future<void> load({String? id}) async {
    if (state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
      isLoadError: false,
      isNotFound: false,
    );
    final result = await memberRepository.fetchMembers(includeInactive: true);
    if (!ref.mounted) return;
    switch (result) {
      case FirebaseFailure():
        state = state.copyWith(isLoading: false, isLoadError: true);
      case FirebaseSuccess(:final data):
        if (id == null) {
          final order = data.isEmpty
              ? 0
              : math.max(
                  0,
                  data.map((m) => m.displayOrder).reduce(math.max) + 1,
                );
          state = state.copyWith(isLoading: false, suggestedOrder: order);
          return;
        }
        final match = data.where((m) => m.id == id && !m.isDeleted).firstOrNull;
        if (match == null) {
          state = state.copyWith(isLoading: false, isNotFound: true);
          return;
        }
        state = state.copyWith(isLoading: false, original: match);
    }
  }

  Future<void> save({
    required String name,
    required String title,
    required String description,
    required String displayOrder,
    required bool isActive,
  }) async {
    if (state.isSaving) return;
    final errors = validateFields({
      AdminMemberField.name: () => lengthError(
        name,
        min: Limits.nameMinLength,
        max: Limits.shortTextMaxLength,
      ),
      AdminMemberField.title: () => lengthError(
        title,
        min: 0,
        max: Limits.shortTextMaxLength,
      ),
      AdminMemberField.description: () => lengthError(
        description,
        min: 0,
        max: Limits.longTextMaxLength,
      ),
      AdminMemberField.displayOrder: () => intError(
        displayOrder,
        min: 0,
        max: Limits.displayOrderMax,
      ),
    });
    if (errors.isNotEmpty) {
      state = state.copyWith(errors: Map.unmodifiable(errors), isError: false);
      return;
    }
    final parsedOrder = parseInt(displayOrder);
    if (parsedOrder == null) {
      state = state.copyWith(
        errors: const {
          AdminMemberField.displayOrder: FormFieldError.invalidFormat,
        },
        isError: false,
      );
      return;
    }
    state = state.copyWith(errors: const {}, isSaving: true, isError: false);
    final trimmedDescription = description.trim();
    final original = state.original;
    final item = original == null
        ? MemberModel(
            name: name.trim(),
            title: title.trim(),
            description: trimmedDescription.isEmpty ? null : trimmedDescription,
            displayOrder: parsedOrder,
            isActive: isActive,
          )
        : original.copyWith(
            name: name.trim(),
            title: title.trim(),
            description: trimmedDescription,
            clearDescription: trimmedDescription.isEmpty,
            displayOrder: parsedOrder,
            isActive: isActive,
          );
    final result = await memberRepository.saveMember(item);
    if (!ref.mounted) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        isSaving: false,
        isError: false,
        saved: data,
      ),
      FirebaseFailure() => state.copyWith(isSaving: false, isError: true),
    };
  }

  void clearError(AdminMemberField field) {
    if (!state.errors.containsKey(field)) return;
    final errors = Map<AdminMemberField, FormFieldError>.of(state.errors)
      ..remove(field);
    state = state.copyWith(errors: Map.unmodifiable(errors));
  }
}
