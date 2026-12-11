import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_member_form_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  const original = MemberModel(id: 'm1', name: 'Örnek Üye');
  const saved = MemberModel(id: 'm1', name: 'Güncel Üye');
  const errors = {AdminMemberField.name: FormFieldError.required};
  const photoPath = 'members/uye-taslak/foto.png';

  group('AdminMemberFormState', () {
    test('varsayılan değerler boştur', () {
      const state = AdminMemberFormState();

      expect(state.original, isNull);
      expect(state.suggestedOrder, 0);
      expect(state.isLoading, isFalse);
      expect(state.isLoadError, isFalse);
      expect(state.isNotFound, isFalse);
      expect(state.errors, isEmpty);
      expect(state.isSaving, isFalse);
      expect(state.isError, isFalse);
      expect(state.saved, isNull);
      expect(state.draftId, isEmpty);
      expect(state.imagePath, isNull);
      expect(state.photoConsent, isFalse);
    });

    test('copyWith on iki alanın her birini günceller', () {
      final state = const AdminMemberFormState().copyWith(
        original: original,
        suggestedOrder: 4,
        isLoading: true,
        isLoadError: true,
        isNotFound: true,
        errors: errors,
        isSaving: true,
        isError: true,
        saved: saved,
        draftId: 'uye-taslak',
        imagePath: photoPath,
        photoConsent: true,
      );

      expect(state.original, original);
      expect(state.suggestedOrder, 4);
      expect(state.isLoading, isTrue);
      expect(state.isLoadError, isTrue);
      expect(state.isNotFound, isTrue);
      expect(state.errors, errors);
      expect(state.isSaving, isTrue);
      expect(state.isError, isTrue);
      expect(state.saved, saved);
      expect(state.draftId, 'uye-taslak');
      expect(state.imagePath, photoPath);
      expect(state.photoConsent, isTrue);

      // Verilmeyen alanlar korunur.
      expect(state.copyWith(), state);
    });

    test("copyWith clearImagePath imagePath'i null yapar", () {
      const state = AdminMemberFormState(imagePath: photoPath);

      expect(state.copyWith(clearImagePath: true).imagePath, isNull);
      expect(
        state
            .copyWith(imagePath: 'members/m1/b.png', clearImagePath: true)
            .imagePath,
        isNull,
      );
      expect(state.copyWith().imagePath, photoPath);
    });

    test('eşitlik on iki alanın tamamını karşılaştırır', () {
      const a = AdminMemberFormState(
        original: original,
        suggestedOrder: 4,
        isLoading: true,
        isLoadError: true,
        isNotFound: true,
        errors: errors,
        isSaving: true,
        isError: true,
        saved: saved,
        draftId: 'uye-taslak',
        imagePath: photoPath,
        photoConsent: true,
      );
      const b = AdminMemberFormState(
        original: original,
        suggestedOrder: 4,
        isLoading: true,
        isLoadError: true,
        isNotFound: true,
        errors: errors,
        isSaving: true,
        isError: true,
        saved: saved,
        draftId: 'uye-taslak',
        imagePath: photoPath,
        photoConsent: true,
      );
      const other = MemberModel(id: 'm2', name: 'Başka Üye');

      expect(a, equals(b));
      expect(a, isNot(equals(a.copyWith(original: other))));
      expect(a, isNot(equals(a.copyWith(suggestedOrder: 5))));
      expect(a, isNot(equals(a.copyWith(isLoading: false))));
      expect(a, isNot(equals(a.copyWith(isLoadError: false))));
      expect(a, isNot(equals(a.copyWith(isNotFound: false))));
      expect(a, isNot(equals(a.copyWith(errors: const {}))));
      expect(a, isNot(equals(a.copyWith(isSaving: false))));
      expect(a, isNot(equals(a.copyWith(isError: false))));
      expect(a, isNot(equals(a.copyWith(saved: other))));
      expect(a, isNot(equals(a.copyWith(draftId: 'm2'))));
      expect(a, isNot(equals(a.copyWith(imagePath: 'members/m1/b.png'))));
      expect(a, isNot(equals(a.copyWith(clearImagePath: true))));
      expect(a, isNot(equals(a.copyWith(photoConsent: false))));
    });
  });
}
