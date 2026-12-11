import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_form_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  const original = GalleryItemModel(
    id: 'g1',
    imagePath: 'gallery/g1/1.jpg',
    title: 'Örnek Görsel',
  );
  const saved = GalleryItemModel(
    id: 'g1',
    imagePath: 'gallery/g1/1.jpg',
    title: 'Güncel Görsel',
  );

  group('AdminGalleryFormState', () {
    test('varsayılan değerler boştur', () {
      const state = AdminGalleryFormState();

      expect(state.original, isNull);
      expect(state.isLoading, isFalse);
      expect(state.isLoadError, isFalse);
      expect(state.isNotFound, isFalse);
      expect(state.errors, isEmpty);
      expect(state.isSaving, isFalse);
      expect(state.isError, isFalse);
      expect(state.saved, isNull);
      expect(state.imagePath, isNull);
    });

    test('copyWith dokuz alanın her birini günceller', () {
      const initial = AdminGalleryFormState();

      final s1 = initial.copyWith(original: original);
      expect(s1.original, original);

      final s2 = s1.copyWith(isLoading: true);
      expect(s2.isLoading, isTrue);
      expect(s2.original, original);

      final s3 = s2.copyWith(isLoadError: true);
      expect(s3.isLoadError, isTrue);

      final s4 = s3.copyWith(isNotFound: true);
      expect(s4.isNotFound, isTrue);

      final s5 = s4.copyWith(
        errors: const {AdminGalleryField.title: FormFieldError.tooLong},
      );
      expect(s5.errors, const {
        AdminGalleryField.title: FormFieldError.tooLong,
      });

      final s6 = s5.copyWith(isSaving: true);
      expect(s6.isSaving, isTrue);

      final s7 = s6.copyWith(isError: true);
      expect(s7.isError, isTrue);

      final s8 = s7.copyWith(saved: saved);
      expect(s8.saved, saved);

      final s9 = s8.copyWith(imagePath: 'gallery/g1/2.png');
      expect(s9.imagePath, 'gallery/g1/2.png');
      expect(s9.saved, saved);
    });

    test('eşitlik dokuz alanın tamamını karşılaştırır', () {
      const a = AdminGalleryFormState(
        original: original,
        isLoading: true,
        isLoadError: true,
        isNotFound: true,
        errors: {AdminGalleryField.title: FormFieldError.tooLong},
        isSaving: true,
        isError: true,
        saved: saved,
        imagePath: 'gallery/g1/1.jpg',
      );
      const b = AdminGalleryFormState(
        original: original,
        isLoading: true,
        isLoadError: true,
        isNotFound: true,
        errors: {AdminGalleryField.title: FormFieldError.tooLong},
        isSaving: true,
        isError: true,
        saved: saved,
        imagePath: 'gallery/g1/1.jpg',
      );

      expect(a, equals(b));
      expect(
        a,
        isNot(
          equals(
            a.copyWith(
              original: const GalleryItemModel(
                id: 'g2',
                imagePath: 'gallery/g2/2.jpg',
              ),
            ),
          ),
        ),
      );
      expect(a, isNot(equals(a.copyWith(isLoading: false))));
      expect(a, isNot(equals(a.copyWith(isLoadError: false))));
      expect(a, isNot(equals(a.copyWith(isNotFound: false))));
      expect(a, isNot(equals(a.copyWith(errors: const {}))));
      expect(a, isNot(equals(a.copyWith(isSaving: false))));
      expect(a, isNot(equals(a.copyWith(isError: false))));
      expect(a, isNot(equals(a.copyWith(imagePath: 'gallery/g1/2.png'))));
      expect(
        a,
        isNot(
          equals(
            a.copyWith(
              saved: const GalleryItemModel(
                id: 'g2',
                imagePath: 'gallery/g2/2.jpg',
              ),
            ),
          ),
        ),
      );
    });
  });
}
