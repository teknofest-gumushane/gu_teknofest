import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/provider/join_form_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';

void main() {
  group('JoinFormField', () {
    test('kvkkConsent metin alanı değildir, diğer alanlar metin alanıdır', () {
      expect(JoinFormField.kvkkConsent.isText, isFalse);
      for (final field in JoinFormField.values) {
        if (field != JoinFormField.kvkkConsent) {
          expect(field.isText, isTrue, reason: field.name);
        }
      }
    });
  });

  group('JoinFormState', () {
    test('varsayılan değerler boş ve beklemede değildir', () {
      const state = JoinFormState();

      expect(state.errors, isEmpty);
      expect(state.isSubmitting, isFalse);
      expect(state.isSubmitted, isFalse);
      expect(state.isError, isFalse);
    });

    test('copyWith her alanı ayrı ayrı günceller ve diğerlerini korur', () {
      const initial = JoinFormState();
      const errors = {JoinFormField.email: FormFieldError.invalidEmail};

      final withErrors = initial.copyWith(errors: errors);
      expect(withErrors.errors, errors);
      expect(withErrors.isSubmitting, isFalse);
      expect(withErrors.isSubmitted, isFalse);
      expect(withErrors.isError, isFalse);

      final submitting = withErrors.copyWith(isSubmitting: true);
      expect(submitting.errors, errors);
      expect(submitting.isSubmitting, isTrue);
      expect(submitting.isSubmitted, isFalse);
      expect(submitting.isError, isFalse);

      final submitted = submitting.copyWith(
        isSubmitting: false,
        isSubmitted: true,
      );
      expect(submitted.isSubmitting, isFalse);
      expect(submitted.isSubmitted, isTrue);
      expect(submitted.isError, isFalse);

      final failed = initial.copyWith(isError: true);
      expect(failed.isError, isTrue);
      expect(failed.isSubmitted, isFalse);
    });

    test('eşitlik tüm alanları karşılaştırır', () {
      const a = JoinFormState(
        errors: {JoinFormField.firstName: FormFieldError.required},
        isSubmitting: true,
        isSubmitted: true,
        isError: true,
      );
      const b = JoinFormState(
        errors: {JoinFormField.firstName: FormFieldError.required},
        isSubmitting: true,
        isSubmitted: true,
        isError: true,
      );

      expect(a, equals(b));
      expect(a, isNot(equals(a.copyWith(errors: const {}))));
      expect(a, isNot(equals(a.copyWith(isSubmitting: false))));
      expect(a, isNot(equals(a.copyWith(isSubmitted: false))));
      expect(a, isNot(equals(a.copyWith(isError: false))));
    });
  });
}
