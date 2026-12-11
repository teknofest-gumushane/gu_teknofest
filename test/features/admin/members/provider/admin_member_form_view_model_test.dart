import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_member_form_state.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_member_form_view_model.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_member_repository.dart';

final _createdAt = DateTime.utc(2026, 9, 1, 9);

final _members = [
  const MemberModel(id: 'm1', name: 'Birinci Üye'),
  MemberModel(
    id: 'm2',
    name: 'İkinci Üye',
    title: 'Kulüp Başkanı',
    description: 'Açıklama',
    imagePath: 'members/m2/foto.jpg',
    displayOrder: 3,
    createdAt: _createdAt,
    createdBy: 'admin-1',
  ),
  const MemberModel(
    id: 'm3',
    name: 'Pasif Üye',
    displayOrder: 1,
    isActive: false,
  ),
];

void main() {
  late FakeMemberRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeMemberRepository(FirebaseSuccess(_members));
    GetIt.I.registerSingleton<MemberRepository>(fake);
    container = ProviderContainer()
      ..listen(adminMemberFormViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  AdminMemberFormViewModel notifier() =>
      container.read(adminMemberFormViewModelProvider.notifier);
  AdminMemberFormState read() =>
      container.read(adminMemberFormViewModelProvider);

  Future<void> save({
    String name = 'Geçerli Ad',
    String title = '',
    String description = '',
    String displayOrder = '0',
    bool isActive = true,
  }) => notifier().save(
    name: name,
    title: title,
    description: description,
    displayOrder: displayOrder,
    isActive: isActive,
  );

  group('AdminMemberFormViewModel · load', () {
    test('eklemede suggestedOrder boş listede 0, [0, 3, 1] için 4', () async {
      await notifier().load();
      expect(read().suggestedOrder, 4);
      expect(read().original, isNull);
      expect(read().isLoading, isFalse);
      expect(fake.includeInactiveCalls, [true]);

      fake.result = const FirebaseSuccess([]);
      await notifier().load();
      expect(read().suggestedOrder, 0);
    });

    test('düzenlemede kaydı kimlikle bulur', () async {
      await notifier().load(id: 'm2');
      expect(read().original, _members[1]);
      expect(read().isNotFound, isFalse);
      expect(fake.includeInactiveCalls, [true]);
    });

    test('bilinmeyen kimlikte isNotFound true olur', () async {
      await notifier().load(id: 'yok');
      expect(read().isNotFound, isTrue);
      expect(read().original, isNull);
      expect(read().isLoading, isFalse);
    });

    test('okuma hatasında isLoadError true olur', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);
      await notifier().load(id: 'm1');
      expect(read().isLoadError, isTrue);
      expect(read().isLoading, isFalse);
    });
  });

  group('AdminMemberFormViewModel · doğrulama', () {
    test('boş ad required, tek harf tooShort; repository çağrılmaz', () async {
      await save(name: '  ');
      expect(read().errors[AdminMemberField.name], FormFieldError.required);

      await save(name: 'A');
      expect(read().errors[AdminMemberField.name], FormFieldError.tooShort);
      expect(fake.savedItems, isEmpty);
    });

    test('121 karakter ünvan tooLong', () async {
      await save(title: 'a' * (Limits.shortTextMaxLength + 1));
      expect(read().errors, const {
        AdminMemberField.title: FormFieldError.tooLong,
      });
      expect(fake.savedItems, isEmpty);
    });

    test(
      'sıra: abc invalidFormat, -1 / 10000 limitExceeded, boş required',
      () async {
        await save(displayOrder: 'abc');
        expect(
          read().errors[AdminMemberField.displayOrder],
          FormFieldError.invalidFormat,
        );

        await save(displayOrder: '-1');
        expect(
          read().errors[AdminMemberField.displayOrder],
          FormFieldError.limitExceeded,
        );

        await save(displayOrder: '10000');
        expect(
          read().errors[AdminMemberField.displayOrder],
          FormFieldError.limitExceeded,
        );

        await save(displayOrder: '');
        expect(
          read().errors[AdminMemberField.displayOrder],
          FormFieldError.required,
        );
        expect(fake.savedItems, isEmpty);
      },
    );

    test('clearError yalnızca verilen alanın hatasını kaldırır', () async {
      await save(name: '', displayOrder: 'abc');
      notifier().clearError(AdminMemberField.name);
      expect(read().errors, const {
        AdminMemberField.displayOrder: FormFieldError.invalidFormat,
      });
    });
  });

  group('AdminMemberFormViewModel · save', () {
    test(
      'yeni kayıt: kimlik boş, değerler kırpılmış, boş açıklama null',
      () async {
        await notifier().load();
        await save(
          name: '  Yeni Üye  ',
          title: '  Lider  ',
          description: '   ',
          displayOrder: ' 5 ',
          isActive: false,
        );

        final sent = fake.savedItems.single;
        expect(sent.id, isEmpty);
        expect(sent.name, 'Yeni Üye');
        expect(sent.title, 'Lider');
        expect(sent.description, isNull);
        expect(sent.displayOrder, 5);
        expect(sent.isActive, isFalse);
        expect(read().saved?.id, 'uye-test');
        expect(read().isSaving, isFalse);
        expect(read().isError, isFalse);
      },
    );

    test('düzenleme: id, imagePath, createdAt korunur; pasife alma yalnızca '
        'isActive yazar', () async {
      await notifier().load(id: 'm2');
      await save(
        name: 'İkinci Üye',
        displayOrder: '3',
        isActive: false,
      );

      final sent = fake.savedItems.single;
      expect(sent.id, 'm2');
      expect(sent.imagePath, 'members/m2/foto.jpg');
      expect(sent.createdAt, _createdAt);
      expect(sent.createdBy, 'admin-1');
      expect(sent.title, isEmpty);
      expect(sent.description, isNull);
      expect(sent.isActive, isFalse);
      expect(sent.isDeleted, isFalse);
      expect(read().saved, sent);
    });

    test('kayıt hatasında isError true olur ve saved null kalır', () async {
      fake.saveResult = const FirebaseFailure(FirestoreError.unavailable);
      await save();
      expect(read().isError, isTrue);
      expect(read().isSaving, isFalse);
      expect(read().saved, isNull);
    });

    test('kaydetme sürerken ikinci save çağrısı yok sayılır', () async {
      final first = save();
      expect(read().isSaving, isTrue);
      final second = save();
      await Future.wait([first, second]);
      expect(fake.savedItems, hasLength(1));
    });
  });
}
