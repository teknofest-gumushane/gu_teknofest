import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_form_state.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_form_view_model.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_gallery_repository.dart';

final _createdAt = DateTime.utc(2026, 9, 1, 9);

final _existingItems = [
  GalleryItemModel(
    id: 'g1',
    imagePath: 'gallery/g1/hero.jpg',
    title: 'Atölye Günü',
    description: 'Takım hazırlık fotoğrafı.',
    displayOrder: 2,
    createdAt: _createdAt,
    createdBy: 'admin-1',
  ),
  const GalleryItemModel(
    id: 'g2',
    imagePath: 'gallery/g2/2.jpg',
    displayOrder: 5,
  ),
];

void main() {
  late FakeGalleryRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeGalleryRepository(FirebaseSuccess(_existingItems));
    GetIt.I.registerSingleton<GalleryRepository>(fake);
    container = ProviderContainer()
      ..listen(adminGalleryFormViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  group('AdminGalleryFormViewModel · load', () {
    test('bulunan kaydı original olarak doldurur', () async {
      await container
          .read(adminGalleryFormViewModelProvider.notifier)
          .load('g1');

      final state = container.read(adminGalleryFormViewModelProvider);
      expect(state.original, _existingItems.first);
      expect(state.imagePath, 'gallery/g1/hero.jpg');
      expect(state.isLoading, isFalse);
      expect(state.isLoadError, isFalse);
      expect(state.isNotFound, isFalse);
    });

    test('bilinmeyen veya silinmiş kimlikte isNotFound true olur', () async {
      await container
          .read(adminGalleryFormViewModelProvider.notifier)
          .load('silinmis-g9');

      final state = container.read(adminGalleryFormViewModelProvider);
      expect(state.isNotFound, isTrue);
      expect(state.original, isNull);
    });

    test('okuma hatasında isLoadError true olur', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);

      await container
          .read(adminGalleryFormViewModelProvider.notifier)
          .load('g1');

      final state = container.read(adminGalleryFormViewModelProvider);
      expect(state.isLoadError, isTrue);
      expect(state.isLoading, isFalse);
    });
  });

  group('AdminGalleryFormViewModel · görsel', () {
    test('setImagePath sonrası save yeni yolu yazar', () async {
      final notifier = container.read(
        adminGalleryFormViewModelProvider.notifier,
      );
      await notifier.load('g1');

      notifier.setImagePath('gallery/g1/yeni.png');
      expect(
        container.read(adminGalleryFormViewModelProvider).imagePath,
        'gallery/g1/yeni.png',
      );

      await notifier.save(
        title: 'Atölye Günü',
        description: '',
        displayOrder: '2',
      );

      final sent = fake.savedItems.single;
      expect(sent.id, 'g1');
      expect(sent.imagePath, 'gallery/g1/yeni.png');
      expect(sent.createdAt, _createdAt);
    });

    test('setImagePath(null) yok sayılır', () async {
      final notifier = container.read(
        adminGalleryFormViewModelProvider.notifier,
      );
      await notifier.load('g1');

      notifier.setImagePath(null);

      expect(
        container.read(adminGalleryFormViewModelProvider).imagePath,
        'gallery/g1/hero.jpg',
      );
    });
  });

  group('AdminGalleryFormViewModel · save ve doğrulama', () {
    test('original null iken save hiçbir şey yapmaz', () async {
      await container
          .read(adminGalleryFormViewModelProvider.notifier)
          .save(title: 'Başlık', description: '', displayOrder: '0');

      expect(fake.savedItems, isEmpty);
      expect(
        container.read(adminGalleryFormViewModelProvider),
        const AdminGalleryFormState(),
      );
    });

    test(
      '121 karakter başlık, uzun açıklama ve geçersiz sıra hata verir; '
      'clearError yalnızca ilgili alanı temizler',
      () async {
        final notifier = container.read(
          adminGalleryFormViewModelProvider.notifier,
        );
        await notifier.load('g1');

        await notifier.save(
          title: 'a' * (Limits.shortTextMaxLength + 1),
          description: 'x' * (Limits.longTextMaxLength + 1),
          displayOrder: 'abc',
        );

        var state = container.read(adminGalleryFormViewModelProvider);
        expect(state.errors, const {
          AdminGalleryField.title: FormFieldError.tooLong,
          AdminGalleryField.description: FormFieldError.tooLong,
          AdminGalleryField.displayOrder: FormFieldError.invalidFormat,
        });
        expect(fake.savedItems, isEmpty);

        notifier.clearError(AdminGalleryField.title);
        state = container.read(adminGalleryFormViewModelProvider);
        expect(state.errors.containsKey(AdminGalleryField.title), isFalse);
        expect(
          state.errors.containsKey(AdminGalleryField.displayOrder),
          isTrue,
        );

        // Sıra aralık dışı.
        await notifier.save(
          title: 'Geçerli',
          description: '',
          displayOrder: '${Limits.displayOrderMax + 1}',
        );
        state = container.read(adminGalleryFormViewModelProvider);
        expect(
          state.errors[AdminGalleryField.displayOrder],
          FormFieldError.limitExceeded,
        );
        expect(fake.savedItems, isEmpty);
      },
    );

    test(
      'başarıda imagePath, id, createdAt ve createdBy korunur; boş açıklama '
      'null ve boş başlık boş dizgi olur',
      () async {
        final notifier = container.read(
          adminGalleryFormViewModelProvider.notifier,
        );
        await notifier.load('g1');

        await notifier.save(
          title: '   ',
          description: '   ',
          displayOrder: ' 7 ',
        );

        final state = container.read(adminGalleryFormViewModelProvider);
        expect(state.isSaving, isFalse);
        expect(state.isError, isFalse);
        expect(state.saved, isNotNull);
        expect(fake.savedItems, hasLength(1));

        final sent = fake.savedItems.single;
        expect(sent.id, 'g1');
        expect(sent.imagePath, 'gallery/g1/hero.jpg');
        expect(sent.title, isEmpty);
        expect(sent.description, isNull);
        expect(sent.displayOrder, 7);
        expect(sent.createdAt, _createdAt);
        expect(sent.createdBy, 'admin-1');
      },
    );

    test(
      'repository hatasında isError true olur ve saved null kalır',
      () async {
        fake.saveResult = const FirebaseFailure(FirestoreError.unavailable);
        final notifier = container.read(
          adminGalleryFormViewModelProvider.notifier,
        );
        await notifier.load('g1');

        await notifier.save(
          title: 'Güncel Başlık',
          description: 'Güncel açıklama',
          displayOrder: '3',
        );

        final state = container.read(adminGalleryFormViewModelProvider);
        expect(state.isError, isTrue);
        expect(state.isSaving, isFalse);
        expect(state.saved, isNull);
      },
    );

    test('kaydetme sürerken ikinci save çağrısı yok sayılır', () async {
      final completer = Completer<FirestoreResult<GalleryItemModel>>();
      fake.savePending = completer;
      final notifier = container.read(
        adminGalleryFormViewModelProvider.notifier,
      );
      await notifier.load('g1');

      final first = notifier.save(
        title: 'Yeni',
        description: '',
        displayOrder: '1',
      );
      expect(
        container.read(adminGalleryFormViewModelProvider).isSaving,
        isTrue,
      );

      final second = notifier.save(
        title: 'Yeni',
        description: '',
        displayOrder: '1',
      );
      expect(fake.savedItems, hasLength(1));

      completer.complete(FirebaseSuccess(fake.savedItems.single));
      await Future.wait([first, second]);

      expect(fake.savedItems, hasLength(1));
      expect(
        container.read(adminGalleryFormViewModelProvider).saved,
        isNotNull,
      );
    });

    test('kaydetme sürerken container kapanırsa hata fırlatmaz', () async {
      final completer = Completer<FirestoreResult<GalleryItemModel>>();
      fake.savePending = completer;
      final notifier = container.read(
        adminGalleryFormViewModelProvider.notifier,
      );
      await notifier.load('g1');

      final future = notifier.save(
        title: 'Yeni',
        description: '',
        displayOrder: '1',
      );
      container.dispose();
      completer.complete(FirebaseSuccess(fake.savedItems.single));

      await expectLater(future, completes);
    });
  });
}
