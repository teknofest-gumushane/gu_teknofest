import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/constants/kvkk_constants.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/provider/join_form_state.dart';
import 'package:gu_teknofest/features/landing/provider/join_form_view_model.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_join_application_repository.dart';

void main() {
  late FakeJoinApplicationRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeJoinApplicationRepository();
    GetIt.I.registerSingleton<JoinApplicationRepository>(fake);
    container = ProviderContainer()
      ..listen(joinFormViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  Future<void> submitForm({
    String firstName = 'Ayşe',
    String lastName = 'Yılmaz',
    String classYear = '2. sınıf',
    String department = 'Bilgisayar Mühendisliği',
    String email = 'ayse@example.com',
    String phone = '0 (555) 000-00 00',
    String about = '',
    bool kvkkAccepted = true,
  }) => container
      .read(joinFormViewModelProvider.notifier)
      .submit(
        firstName: firstName,
        lastName: lastName,
        classYear: classYear,
        department: department,
        email: email,
        phone: phone,
        about: about,
        kvkkAccepted: kvkkAccepted,
      );

  group('JoinFormViewModel', () {
    test('başlangıç durumu boş ve hatasızdır', () {
      expect(
        container.read(joinFormViewModelProvider),
        const JoinFormState(),
      );
      expect(fake.submitCount, 0);
    });

    test('boş form yedi zorunlu alanda required verir, about hatasızdır ve '
        'repository çağrılmaz', () async {
      await submitForm(
        firstName: '',
        lastName: '  ',
        classYear: '',
        department: '',
        email: '',
        phone: '',
        kvkkAccepted: false,
      );

      final state = container.read(joinFormViewModelProvider);
      expect(state.errors, const {
        JoinFormField.firstName: FormFieldError.required,
        JoinFormField.lastName: FormFieldError.required,
        JoinFormField.classYear: FormFieldError.required,
        JoinFormField.department: FormFieldError.required,
        JoinFormField.email: FormFieldError.required,
        JoinFormField.phone: FormFieldError.required,
        JoinFormField.kvkkConsent: FormFieldError.required,
      });
      expect(state.errors.containsKey(JoinFormField.about), isFalse);
      expect(state.isSubmitted, isFalse);
      expect(state.isSubmitting, isFalse);
      expect(fake.submitCount, 0);
    });

    test('KVKK kutusu işaretsiz ama diğer alanlar geçerliyken yalnızca '
        'kvkkConsent hatası verir ve göndermez', () async {
      await submitForm(kvkkAccepted: false);

      final state = container.read(joinFormViewModelProvider);
      expect(state.errors, const {
        JoinFormField.kvkkConsent: FormFieldError.required,
      });
      expect(state.isSubmitted, isFalse);
      expect(fake.submitCount, 0);

      container
          .read(joinFormViewModelProvider.notifier)
          .clearError(JoinFormField.kvkkConsent);
      expect(container.read(joinFormViewModelProvider).errors, isEmpty);
    });

    test('alan bazlı uzunluk ve biçim kurallarını uygular', () async {
      await submitForm(
        firstName: 'A',
        lastName: 'B' * (Limits.nameMaxLength + 1),
        classYear: '2' * (Limits.classYearMaxLength + 1),
        department: 'M',
        email: 'ornek@',
        phone: '1234567',
        about: 'x' * (Limits.aboutMaxLength + 1),
      );

      final errors = container.read(joinFormViewModelProvider).errors;
      expect(errors[JoinFormField.firstName], FormFieldError.tooShort);
      expect(errors[JoinFormField.lastName], FormFieldError.tooLong);
      expect(errors[JoinFormField.classYear], FormFieldError.tooLong);
      expect(errors[JoinFormField.department], FormFieldError.tooShort);
      expect(errors[JoinFormField.email], FormFieldError.invalidEmail);
      expect(errors[JoinFormField.phone], FormFieldError.invalidFormat);
      expect(errors[JoinFormField.about], FormFieldError.tooLong);
      expect(fake.submitCount, 0);

      // 51 karakterlik ad ve 255 karakterlik e-posta için tooLong.
      final longEmail = '${'a' * (Limits.emailMaxLength - 5)}@b.com';
      await submitForm(
        firstName: 'A' * (Limits.nameMaxLength + 1),
        department: 'D' * (Limits.departmentMaxLength + 1),
        email: longEmail,
      );
      final longErrors = container.read(joinFormViewModelProvider).errors;
      expect(longErrors[JoinFormField.firstName], FormFieldError.tooLong);
      expect(longErrors[JoinFormField.department], FormFieldError.tooLong);
      expect(longErrors[JoinFormField.email], FormFieldError.tooLong);
      expect(fake.submitCount, 0);
    });

    test(
      'geçerli form değerleri kırpılmış, telefonu +90 biçiminde ve boş about '
      'null olacak şekilde kaydeder',
      () async {
        await submitForm(
          firstName: '  Ayşe  ',
          lastName: '  Yılmaz ',
          classYear: ' 2. sınıf ',
          department: ' Bilgisayar Mühendisliği ',
          email: ' ayse@example.com ',
          phone: ' 0 (555) 000-00 00 ',
          about: '   ',
        );

        final state = container.read(joinFormViewModelProvider);
        expect(state.isSubmitted, isTrue);
        expect(state.isSubmitting, isFalse);
        expect(state.isError, isFalse);
        expect(state.errors, isEmpty);
        expect(fake.submitCount, 1);

        final saved = fake.lastSubmitted!;
        expect(saved.firstName, 'Ayşe');
        expect(saved.lastName, 'Yılmaz');
        expect(saved.classYear, '2. sınıf');
        expect(saved.department, 'Bilgisayar Mühendisliği');
        expect(saved.email, 'ayse@example.com');
        expect(saved.phone, '+905550000000');
        expect(saved.about, isNull);
        expect(saved.kvkkAccepted, isTrue);
        expect(saved.kvkkVersion, KvkkConstants.noticeVersion);
      },
    );

    test('dolu about değeri kırpılarak kaydedilir', () async {
      await submitForm(about: '  Otonom araçlara ilgim var.  ');

      expect(fake.lastSubmitted?.about, 'Otonom araçlara ilgim var.');
    });

    test('repository hatası isError true yapar', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);

      await submitForm();

      final state = container.read(joinFormViewModelProvider);
      expect(state.isError, isTrue);
      expect(state.isSubmitted, isFalse);
      expect(state.isSubmitting, isFalse);
      expect(fake.submitCount, 1);
    });

    test('gönderim sürerken ikinci submit çağrısı yok sayılır', () async {
      final completer = Completer<FirestoreResult<JoinApplicationModel>>();
      fake.pending = completer;

      final first = submitForm();
      expect(container.read(joinFormViewModelProvider).isSubmitting, isTrue);

      final second = submitForm();
      expect(fake.submitCount, 1);

      completer.complete(FirebaseSuccess(fake.lastSubmitted!));
      await Future.wait([first, second]);

      expect(fake.submitCount, 1);
      expect(container.read(joinFormViewModelProvider).isSubmitted, isTrue);
      expect(container.read(joinFormViewModelProvider).isSubmitting, isFalse);
    });

    test('clearError yalnızca verilen alanın hatasını kaldırır', () async {
      await submitForm(firstName: '', lastName: '');

      final notifier = container.read(joinFormViewModelProvider.notifier);
      expect(
        container.read(joinFormViewModelProvider).errors.keys,
        unorderedEquals([JoinFormField.firstName, JoinFormField.lastName]),
      );

      notifier.clearError(JoinFormField.firstName);
      expect(
        container.read(joinFormViewModelProvider).errors,
        const {JoinFormField.lastName: FormFieldError.required},
      );

      // Hatası olmayan alanda no-op.
      notifier.clearError(JoinFormField.about);
      expect(
        container.read(joinFormViewModelProvider).errors,
        const {JoinFormField.lastName: FormFieldError.required},
      );
    });

    test('gönderim sürerken container kapanırsa hata fırlatmaz', () async {
      final completer = Completer<FirestoreResult<JoinApplicationModel>>();
      fake.pending = completer;

      final future = submitForm();
      container.dispose();
      completer.complete(FirebaseSuccess(fake.lastSubmitted!));

      await expectLater(future, completes);
    });
  });

  group('FakeJoinApplicationRepository', () {
    test('kullanılmayan metotlar UnimplementedError fırlatır', () {
      expect(fake.fetchApplications, throwsUnimplementedError);
      expect(() => fake.softDeleteApplication('1'), throwsUnimplementedError);
      expect(() => fake.restoreApplication('1'), throwsUnimplementedError);
    });
  });
}
