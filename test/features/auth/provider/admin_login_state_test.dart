import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/auth/provider/admin_login_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';

void main() {
  test('varsayılan değerler ve Equatable eşitliği', () {
    const a = AdminLoginState();
    const b = AdminLoginState();

    expect(a, equals(b));
    expect(a.errors, isEmpty);
    expect(a.isSubmitting, isFalse);
    expect(a.error, isNull);
    expect(a.lockedFor, isNull);
  });

  test('copyWith dört alanı günceller ve clearError ikisini de temizler', () {
    const initial = AdminLoginState(
      errors: {AdminLoginField.email: FormFieldError.required},
      isSubmitting: true,
      error: AdminLoginError.lockedOut,
      lockedFor: Duration(seconds: 25),
    );

    final updated = initial.copyWith(
      errors: const {},
      isSubmitting: false,
      error: AdminLoginError.network,
      lockedFor: const Duration(seconds: 10),
    );
    expect(updated.errors, isEmpty);
    expect(updated.isSubmitting, isFalse);
    expect(updated.error, AdminLoginError.network);
    expect(updated.lockedFor, const Duration(seconds: 10));
    expect(updated, isNot(equals(initial)));

    final cleared = initial.copyWith(clearError: true);
    expect(cleared.error, isNull);
    expect(cleared.lockedFor, isNull);
    expect(cleared.errors, initial.errors);
    expect(cleared.isSubmitting, isTrue);
  });
}
