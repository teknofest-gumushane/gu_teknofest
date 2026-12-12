import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/settings/provider/admin_settings_state.dart';
import 'package:gu_teknofest/features/admin/settings/provider/admin_settings_view_model.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_app_clock.dart';
import '../../../../fakes/fake_club_info_repository.dart';

const _initialInfo = ClubInfoModel(
  logoPath: 'club/logo.png',
  memberCount: 48,
  activeMemberCount: 21,
  projectCount: 3,
  isApplicationOpen: true,
  contactEmail: 'iletisim@ornek.edu.tr',
  instagramUrl: 'https://instagram.com/ornek',
  whatsappUrl: 'https://wa.me/905550000000',
  youtubeUrl: 'https://youtube.com/@ornek',
  linkedinUrl: 'https://linkedin.com/company/ornek',
  nsosyalUrl: 'https://nsosyal.com/ornek',
);

void main() {
  late FakeClubInfoRepository fake;
  late FakeAppClock clock;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    clock = FakeAppClock();
    fake = FakeClubInfoRepository(const FirebaseSuccess(_initialInfo));
    GetIt.I
      ..registerSingleton<AppClock>(clock)
      ..registerSingleton<ClubInfoRepository>(fake);
    container = ProviderContainer()
      ..listen(adminSettingsViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  Future<void> saveForm({
    String memberCount = '48',
    String activeMemberCount = '21',
    String projectCount = '3',
    bool isApplicationOpen = true,
    String contactEmail = '',
    String instagramUrl = '',
    String whatsappUrl = '',
    String youtubeUrl = '',
    String linkedinUrl = '',
    String nsosyalUrl = '',
  }) => container
      .read(adminSettingsViewModelProvider.notifier)
      .save(
        memberCount: memberCount,
        activeMemberCount: activeMemberCount,
        projectCount: projectCount,
        isApplicationOpen: isApplicationOpen,
        contactEmail: contactEmail,
        instagramUrl: instagramUrl,
        whatsappUrl: whatsappUrl,
        youtubeUrl: youtubeUrl,
        linkedinUrl: linkedinUrl,
        nsosyalUrl: nsosyalUrl,
      );

  group('AdminSettingsViewModel · fetch', () {
    test('başarılı okumada info dolar ve hata temizlenir', () async {
      await container.read(adminSettingsViewModelProvider.notifier).fetch();

      final state = container.read(adminSettingsViewModelProvider);
      expect(state.info, _initialInfo);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(fake.fetchCount, 1);
    });

    test('okuma hatasında isError true olur', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);

      await container.read(adminSettingsViewModelProvider.notifier).fetch();

      final state = container.read(adminSettingsViewModelProvider);
      expect(state.info, isNull);
      expect(state.isFetching, isFalse);
      expect(state.isError, isTrue);
    });

    test('okuma sürerken ikinci fetch çağrısı yok sayılır', () async {
      final completer = Completer<FirestoreResult<ClubInfoModel>>();
      fake.pending = completer;

      final notifier = container.read(adminSettingsViewModelProvider.notifier);
      final first = notifier.fetch();
      expect(container.read(adminSettingsViewModelProvider).isFetching, isTrue);

      final second = notifier.fetch();
      expect(fake.fetchCount, 1);

      completer.complete(const FirebaseSuccess(_initialInfo));
      await Future.wait([first, second]);

      expect(fake.fetchCount, 1);
      expect(
        container.read(adminSettingsViewModelProvider).info,
        _initialInfo,
      );
    });
  });

  group('AdminSettingsViewModel · doğrulama', () {
    test('boş, sayısal olmayan ve sınır dışı sayı alanlarında hata verir ve '
        'repository çağrılmaz', () async {
      await saveForm(memberCount: '', activeMemberCount: ' ', projectCount: '');
      expect(container.read(adminSettingsViewModelProvider).errors, const {
        AdminSettingsField.memberCount: FormFieldError.required,
        AdminSettingsField.activeMemberCount: FormFieldError.required,
        AdminSettingsField.projectCount: FormFieldError.required,
      });

      await saveForm(
        memberCount: 'abc',
        activeMemberCount: '-1',
        projectCount: '${Limits.statMaxValue + 1}',
      );
      expect(container.read(adminSettingsViewModelProvider).errors, const {
        AdminSettingsField.memberCount: FormFieldError.invalidFormat,
        AdminSettingsField.activeMemberCount: FormFieldError.limitExceeded,
        AdminSettingsField.projectCount: FormFieldError.limitExceeded,
      });

      await saveForm(memberCount: '20', activeMemberCount: '30');
      expect(container.read(adminSettingsViewModelProvider).errors, const {
        AdminSettingsField.activeMemberCount: FormFieldError.limitExceeded,
      });
      expect(fake.savedInfos, isEmpty);
    });

    test(
      'iletişim e-postası ve sosyal medya adres kurallarını uygular',
      () async {
        await saveForm(
          contactEmail: 'gecersiz@',
          instagramUrl: 'http://instagram.com/x',
          whatsappUrl: 'https://ornek.test/w',
          youtubeUrl: 'https://ornek.test/y',
          linkedinUrl: 'https://ornek.test/l',
          nsosyalUrl: 'https://ornek.test/n',
        );
        expect(container.read(adminSettingsViewModelProvider).errors, const {
          AdminSettingsField.contactEmail: FormFieldError.invalidEmail,
          AdminSettingsField.instagramUrl: FormFieldError.invalidFormat,
          AdminSettingsField.whatsappUrl: FormFieldError.invalidFormat,
          AdminSettingsField.youtubeUrl: FormFieldError.invalidFormat,
          AdminSettingsField.linkedinUrl: FormFieldError.invalidFormat,
          AdminSettingsField.nsosyalUrl: FormFieldError.invalidFormat,
        });

        await saveForm(instagramUrl: 'https://ornek.test/x');
        expect(container.read(adminSettingsViewModelProvider).errors, const {
          AdminSettingsField.instagramUrl: FormFieldError.invalidFormat,
        });
        expect(fake.savedInfos, isEmpty);

        // Geçerli alt alan adları ve kısa alan adları kabul edilir.
        await saveForm(
          contactEmail: 'iletisim@ornek.edu.tr',
          instagramUrl: 'https://www.instagram.com/ornek',
          whatsappUrl: 'https://chat.whatsapp.com/x',
          youtubeUrl: 'https://youtu.be/x',
          linkedinUrl: 'https://www.linkedin.com/company/ornek',
          nsosyalUrl: 'https://nsosyal.com/ornek',
        );
        expect(container.read(adminSettingsViewModelProvider).errors, isEmpty);
        expect(fake.savedInfos, hasLength(1));

        // wa.me de geçerlidir.
        await saveForm(whatsappUrl: 'https://wa.me/905550000000');
        expect(container.read(adminSettingsViewModelProvider).errors, isEmpty);
        expect(fake.savedInfos, hasLength(2));
      },
    );
  });

  group('AdminSettingsViewModel · kaydetme ve hata yönetimi', () {
    test('geçerli save kırpılmış değerleri kaydeder, boş adresleri null yapar, '
        'logoPath korur ve info alanını günceller', () async {
      await container.read(adminSettingsViewModelProvider.notifier).fetch();

      final savedFromRepo = _initialInfo.copyWith(
        memberCount: 60,
        activeMemberCount: 30,
        projectCount: 5,
        isApplicationOpen: false,
        updatedAt: clock.nowUtc(),
        contactEmail: 'yeni@ornek.edu.tr',
        clearInstagramUrl: true,
        whatsappUrl: 'https://wa.me/905550000000',
        clearYoutubeUrl: true,
        clearLinkedinUrl: true,
        clearNsosyalUrl: true,
      );
      fake.saveResult = FirebaseSuccess(savedFromRepo);

      await saveForm(
        memberCount: ' 60 ',
        activeMemberCount: ' 30 ',
        projectCount: ' 5 ',
        isApplicationOpen: false,
        contactEmail: '  yeni@ornek.edu.tr  ',
        instagramUrl: '   ',
        whatsappUrl: '  https://wa.me/905550000000  ',
      );

      expect(fake.savedInfos, hasLength(1));
      final sent = fake.savedInfos.single;
      expect(sent.logoPath, 'club/logo.png');
      expect(sent.memberCount, 60);
      expect(sent.activeMemberCount, 30);
      expect(sent.projectCount, 5);
      expect(sent.isApplicationOpen, isFalse);
      expect(sent.contactEmail, 'yeni@ornek.edu.tr');
      expect(sent.instagramUrl, isNull);
      expect(sent.whatsappUrl, 'https://wa.me/905550000000');
      expect(sent.youtubeUrl, isNull);
      expect(sent.linkedinUrl, isNull);
      expect(sent.nsosyalUrl, isNull);

      final state = container.read(adminSettingsViewModelProvider);
      expect(state.info, savedFromRepo);
      expect(state.isSaving, isFalse);
      expect(state.isSaveError, isFalse);
    });

    test('fetch logoPath alanını kayıttan doldurur', () async {
      await container.read(adminSettingsViewModelProvider.notifier).fetch();

      expect(
        container.read(adminSettingsViewModelProvider).logoPath,
        'club/logo.png',
      );
    });

    test(
      'setLogoPath + save yeni yolu yazar, diğer alanlar değişmez',
      () async {
        await container.read(adminSettingsViewModelProvider.notifier).fetch();
        container
            .read(adminSettingsViewModelProvider.notifier)
            .setLogoPath('club/main/yeni.png');
        expect(
          container.read(adminSettingsViewModelProvider).logoPath,
          'club/main/yeni.png',
        );

        await saveForm(
          contactEmail: _initialInfo.contactEmail!,
          instagramUrl: _initialInfo.instagramUrl!,
          whatsappUrl: _initialInfo.whatsappUrl!,
          youtubeUrl: _initialInfo.youtubeUrl!,
          linkedinUrl: _initialInfo.linkedinUrl!,
          nsosyalUrl: _initialInfo.nsosyalUrl!,
        );

        expect(
          fake.savedInfos.single,
          _initialInfo.copyWith(logoPath: 'club/main/yeni.png'),
        );
      },
    );

    test('setLogoPath(null) + save kayıtta logoPath alanını null yapar, '
        'diğer alanlar değişmez', () async {
      await container.read(adminSettingsViewModelProvider.notifier).fetch();
      container.read(adminSettingsViewModelProvider.notifier).setLogoPath(null);
      expect(container.read(adminSettingsViewModelProvider).logoPath, isNull);

      await saveForm(
        contactEmail: _initialInfo.contactEmail!,
        instagramUrl: _initialInfo.instagramUrl!,
        whatsappUrl: _initialInfo.whatsappUrl!,
        youtubeUrl: _initialInfo.youtubeUrl!,
        linkedinUrl: _initialInfo.linkedinUrl!,
        nsosyalUrl: _initialInfo.nsosyalUrl!,
      );

      final sent = fake.savedInfos.single;
      expect(sent.logoPath, isNull);
      expect(sent, _initialInfo.copyWith(clearLogoPath: true));
    });

    test('kaydetme hatasında isSaveError true olur ve info değişmez', () async {
      await container.read(adminSettingsViewModelProvider.notifier).fetch();
      fake.saveResult = const FirebaseFailure(FirestoreError.unavailable);

      await saveForm(memberCount: '100', activeMemberCount: '50');

      final state = container.read(adminSettingsViewModelProvider);
      expect(state.isSaveError, isTrue);
      expect(state.isSaving, isFalse);
      expect(state.info, _initialInfo);
    });

    test('kayıt sürerken ikinci save çağrısı yok sayılır', () async {
      final completer = Completer<FirestoreResult<ClubInfoModel>>();
      fake.savePending = completer;

      final first = saveForm();
      expect(container.read(adminSettingsViewModelProvider).isSaving, isTrue);

      final second = saveForm();
      expect(fake.savedInfos, hasLength(1));

      completer.complete(FirebaseSuccess(fake.savedInfos.single));
      await Future.wait([first, second]);

      expect(fake.savedInfos, hasLength(1));
      expect(container.read(adminSettingsViewModelProvider).isSaving, isFalse);
    });

    test(
      'clearError ve clearAllErrors yalnızca beklenen hataları siler',
      () async {
        await saveForm(memberCount: '', projectCount: '');
        final notifier = container.read(adminSettingsViewModelProvider.notifier)
          ..clearError(AdminSettingsField.memberCount);
        expect(container.read(adminSettingsViewModelProvider).errors, const {
          AdminSettingsField.projectCount: FormFieldError.required,
        });

        // Hatasız alan için no-op.
        notifier.clearError(AdminSettingsField.contactEmail);
        expect(container.read(adminSettingsViewModelProvider).errors, const {
          AdminSettingsField.projectCount: FormFieldError.required,
        });

        notifier.clearAllErrors();
        expect(container.read(adminSettingsViewModelProvider).errors, isEmpty);
        expect(
          container.read(adminSettingsViewModelProvider).isSaveError,
          isFalse,
        );
      },
    );
  });
}
