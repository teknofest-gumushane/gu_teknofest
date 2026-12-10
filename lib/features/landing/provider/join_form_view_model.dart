import 'package:gu_teknofest/core/constants/kvkk_constants.dart';
import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/landing/provider/join_form_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/mixin/form_validation_mixin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'join_form_view_model.g.dart';

/// Takıma Katıl başvuru formunu doğrulayan ve kaydeden view model.
@riverpod
final class JoinFormViewModel extends _$JoinFormViewModel
    with ProjectDependencyMixin, FormValidationMixin<JoinFormField> {
  @override
  JoinFormState build() => const JoinFormState();

  /// Doğrular; hata yoksa kaydeder. Gönderim sürüyorsa hiçbir şey yapmaz.
  Future<void> submit({
    required String firstName,
    required String lastName,
    required String classYear,
    required String department,
    required String email,
    required String phone,
    required String about,
    required bool kvkkAccepted,
  }) async {
    if (state.isSubmitting) return;

    final errors = validateFields({
      JoinFormField.firstName: () => lengthError(
        firstName,
        min: Limits.nameMinLength,
        max: Limits.nameMaxLength,
      ),
      JoinFormField.lastName: () => lengthError(
        lastName,
        min: Limits.nameMinLength,
        max: Limits.nameMaxLength,
      ),
      JoinFormField.classYear: () =>
          lengthError(classYear, min: 1, max: Limits.classYearMaxLength),
      JoinFormField.department: () => lengthError(
        department,
        min: Limits.departmentMinLength,
        max: Limits.departmentMaxLength,
      ),
      JoinFormField.email: () =>
          emailError(email) ??
          lengthError(email, min: 1, max: Limits.emailMaxLength),
      JoinFormField.phone: () => phoneError(phone),
      JoinFormField.about: () =>
          lengthError(about, min: 0, max: Limits.aboutMaxLength),
      JoinFormField.kvkkConsent: () =>
          kvkkAccepted ? null : FormFieldError.required,
    });

    if (errors.isNotEmpty) {
      state = state.copyWith(
        errors: Map.unmodifiable(errors),
        isError: false,
      );
      return;
    }

    final normalizedPhone = normalizePhone(phone);
    if (normalizedPhone == null) {
      state = state.copyWith(
        errors: const {JoinFormField.phone: FormFieldError.invalidFormat},
        isError: false,
      );
      return;
    }

    state = state.copyWith(
      errors: const {},
      isSubmitting: true,
      isError: false,
    );

    final trimmedAbout = about.trim();
    final application = JoinApplicationModel(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      classYear: classYear.trim(),
      department: department.trim(),
      email: email.trim(),
      phone: normalizedPhone,
      about: trimmedAbout.isEmpty ? null : trimmedAbout,
      kvkkAccepted: true,
      kvkkVersion: KvkkConstants.noticeVersion,
    );

    final result = await joinApplicationRepository.submitApplication(
      application,
    );
    if (!ref.mounted) return;

    state = switch (result) {
      FirebaseSuccess() => state.copyWith(
        isSubmitting: false,
        isSubmitted: true,
        isError: false,
      ),
      FirebaseFailure() => state.copyWith(
        isSubmitting: false,
        isError: true,
      ),
    };
  }

  /// Kullanıcı alanı düzeltmeye başladı: o alanın hatasını kaldırır.
  void clearError(JoinFormField field) {
    if (!state.errors.containsKey(field)) return;
    final next = Map<JoinFormField, FormFieldError>.of(state.errors)
      ..remove(field);
    state = state.copyWith(errors: Map.unmodifiable(next));
  }
}
