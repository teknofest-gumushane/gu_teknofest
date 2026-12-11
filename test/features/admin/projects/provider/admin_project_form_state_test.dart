import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_project_form_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  const original = ProjectModel(id: 'p1', name: 'Örnek Proje');
  const saved = ProjectModel(id: 'p1', name: 'Güncel Proje');

  group('AdminProjectFormState', () {
    test('varsayılan değerler boştur ve durum active başlar', () {
      const state = AdminProjectFormState();

      expect(state.original, isNull);
      expect(state.suggestedOrder, 0);
      expect(state.isLoading, isFalse);
      expect(state.isLoadError, isFalse);
      expect(state.isNotFound, isFalse);
      expect(state.tags, isEmpty);
      expect(state.status, ProjectStatus.active);
      expect(state.errors, isEmpty);
      expect(state.isSaving, isFalse);
      expect(state.isError, isFalse);
      expect(state.saved, isNull);
      expect(state.draftId, isEmpty);
      expect(state.imagePath, isNull);
    });

    test('copyWith on üç alanın her birini günceller', () {
      const initial = AdminProjectFormState();

      final s1 = initial.copyWith(original: original);
      expect(s1.original, original);

      final s2 = s1.copyWith(suggestedOrder: 5);
      expect(s2.suggestedOrder, 5);
      expect(s2.original, original);

      final s3 = s2.copyWith(isLoading: true);
      expect(s3.isLoading, isTrue);

      final s4 = s3.copyWith(isLoadError: true);
      expect(s4.isLoadError, isTrue);

      final s5 = s4.copyWith(isNotFound: true);
      expect(s5.isNotFound, isTrue);

      final s6 = s5.copyWith(tags: const ['Robotik']);
      expect(s6.tags, const ['Robotik']);

      final s7 = s6.copyWith(status: ProjectStatus.completed);
      expect(s7.status, ProjectStatus.completed);

      final s8 = s7.copyWith(
        errors: const {AdminProjectField.name: FormFieldError.required},
      );
      expect(s8.errors, const {
        AdminProjectField.name: FormFieldError.required,
      });

      final s9 = s8.copyWith(isSaving: true);
      expect(s9.isSaving, isTrue);

      final s10 = s9.copyWith(isError: true);
      expect(s10.isError, isTrue);

      final s11 = s10.copyWith(saved: saved);
      expect(s11.saved, saved);

      final s12 = s11.copyWith(draftId: 'proje-taslak');
      expect(s12.draftId, 'proje-taslak');

      final s13 = s12.copyWith(imagePath: 'projects/p1/kapak.png');
      expect(s13.imagePath, 'projects/p1/kapak.png');
      expect(s13.draftId, 'proje-taslak');
    });

    test('clearImagePath imagePath alanını null yapar', () {
      const state = AdminProjectFormState(
        draftId: 'p1',
        imagePath: 'projects/p1/kapak.png',
      );

      expect(state.copyWith().imagePath, 'projects/p1/kapak.png');
      final cleared = state.copyWith(clearImagePath: true);
      expect(cleared.imagePath, isNull);
      expect(cleared.draftId, 'p1');
    });

    test('eşitlik on üç alanın tamamını karşılaştırır', () {
      const a = AdminProjectFormState(
        original: original,
        suggestedOrder: 3,
        isLoading: true,
        isLoadError: true,
        isNotFound: true,
        tags: ['Robotik'],
        status: ProjectStatus.completed,
        errors: {AdminProjectField.name: FormFieldError.required},
        isSaving: true,
        isError: true,
        saved: saved,
        draftId: 'p1',
        imagePath: 'projects/p1/kapak.png',
      );
      const b = AdminProjectFormState(
        original: original,
        suggestedOrder: 3,
        isLoading: true,
        isLoadError: true,
        isNotFound: true,
        tags: ['Robotik'],
        status: ProjectStatus.completed,
        errors: {AdminProjectField.name: FormFieldError.required},
        isSaving: true,
        isError: true,
        saved: saved,
        draftId: 'p1',
        imagePath: 'projects/p1/kapak.png',
      );

      expect(a, equals(b));
      expect(
        a,
        isNot(equals(a.copyWith(original: const ProjectModel(name: 'Başka')))),
      );
      expect(a, isNot(equals(a.copyWith(suggestedOrder: 4))));
      expect(a, isNot(equals(a.copyWith(isLoading: false))));
      expect(a, isNot(equals(a.copyWith(isLoadError: false))));
      expect(a, isNot(equals(a.copyWith(isNotFound: false))));
      expect(a, isNot(equals(a.copyWith(tags: const []))));
      expect(a, isNot(equals(a.copyWith(status: ProjectStatus.active))));
      expect(a, isNot(equals(a.copyWith(errors: const {}))));
      expect(a, isNot(equals(a.copyWith(isSaving: false))));
      expect(a, isNot(equals(a.copyWith(isError: false))));
      expect(
        a,
        isNot(equals(a.copyWith(saved: const ProjectModel(name: 'Diğer')))),
      );
      expect(a, isNot(equals(a.copyWith(draftId: 'p2'))));
      expect(a, isNot(equals(a.copyWith(imagePath: 'projects/p1/yeni.png'))));
      expect(a, isNot(equals(a.copyWith(clearImagePath: true))));
    });
  });
}
