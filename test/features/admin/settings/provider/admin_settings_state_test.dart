import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/settings/provider/admin_settings_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  group('AdminSettingsField', () {
    test(
      'allowedHosts sosyal medya alanları için izin verilen hostları döner',
      () {
        expect(
          AdminSettingsField.instagramUrl.allowedHosts,
          const {'instagram.com'},
        );
        expect(
          AdminSettingsField.whatsappUrl.allowedHosts,
          const {'wa.me', 'whatsapp.com'},
        );
        expect(
          AdminSettingsField.youtubeUrl.allowedHosts,
          const {'youtube.com', 'youtu.be'},
        );
        expect(
          AdminSettingsField.linkedinUrl.allowedHosts,
          const {'linkedin.com'},
        );
        expect(
          AdminSettingsField.nsosyalUrl.allowedHosts,
          const {'nsosyal.com'},
        );
        expect(AdminSettingsField.memberCount.allowedHosts, isEmpty);
        expect(AdminSettingsField.activeMemberCount.allowedHosts, isEmpty);
        expect(AdminSettingsField.projectCount.allowedHosts, isEmpty);
        expect(AdminSettingsField.contactEmail.allowedHosts, isEmpty);
      },
    );
  });

  group('AdminSettingsState', () {
    const sampleInfo = ClubInfoModel(
      memberCount: 48,
      activeMemberCount: 21,
      projectCount: 3,
      isApplicationOpen: true,
    );

    test('varsayılan değerler boş ve beklemede değildir', () {
      const state = AdminSettingsState();

      expect(state.info, isNull);
      expect(state.errors, isEmpty);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(state.isSaving, isFalse);
      expect(state.isSaveError, isFalse);
    });

    test('copyWith her alanı ayrı ayrı günceller ve diğerlerini korur', () {
      const initial = AdminSettingsState();
      const errors = {
        AdminSettingsField.activeMemberCount: FormFieldError.limitExceeded,
      };

      final withInfo = initial.copyWith(info: sampleInfo);
      expect(withInfo.info, sampleInfo);
      expect(withInfo.errors, isEmpty);
      expect(withInfo.isFetching, isFalse);

      final withErrors = withInfo.copyWith(errors: errors);
      expect(withErrors.info, sampleInfo);
      expect(withErrors.errors, errors);

      final fetching = withErrors.copyWith(isFetching: true);
      expect(fetching.isFetching, isTrue);
      expect(fetching.info, sampleInfo);

      final error = fetching.copyWith(isFetching: false, isError: true);
      expect(error.isFetching, isFalse);
      expect(error.isError, isTrue);

      final saving = error.copyWith(isError: false, isSaving: true);
      expect(saving.isSaving, isTrue);
      expect(saving.isSaveError, isFalse);

      final saveError = saving.copyWith(isSaving: false, isSaveError: true);
      expect(saveError.isSaving, isFalse);
      expect(saveError.isSaveError, isTrue);
      expect(saveError.info, sampleInfo);
    });

    test('eşitlik tüm altı alanı karşılaştırır', () {
      const a = AdminSettingsState(
        info: sampleInfo,
        errors: {AdminSettingsField.memberCount: FormFieldError.required},
        isFetching: true,
        isError: true,
        isSaving: true,
        isSaveError: true,
      );
      const b = AdminSettingsState(
        info: sampleInfo,
        errors: {AdminSettingsField.memberCount: FormFieldError.required},
        isFetching: true,
        isError: true,
        isSaving: true,
        isSaveError: true,
      );

      expect(a, equals(b));
      expect(
        a,
        isNot(equals(a.copyWith(info: const ClubInfoModel(memberCount: 1)))),
      );
      expect(a, isNot(equals(a.copyWith(errors: const {}))));
      expect(a, isNot(equals(a.copyWith(isFetching: false))));
      expect(a, isNot(equals(a.copyWith(isError: false))));
      expect(a, isNot(equals(a.copyWith(isSaving: false))));
      expect(a, isNot(equals(a.copyWith(isSaveError: false))));
    });

    test('copyWith logoPath verir, korur ve clearLogoPath ile null yapar; '
        'eşitlik logoPath karşılaştırır', () {
      const initial = AdminSettingsState(info: sampleInfo);
      expect(initial.logoPath, isNull);

      final withLogo = initial.copyWith(logoPath: 'club/main/logo.png');
      expect(withLogo.logoPath, 'club/main/logo.png');
      expect(withLogo.info, sampleInfo);
      expect(withLogo, isNot(equals(initial)));

      final kept = withLogo.copyWith(isSaving: true);
      expect(kept.logoPath, 'club/main/logo.png');

      final cleared = kept.copyWith(clearLogoPath: true);
      expect(cleared.logoPath, isNull);
      expect(cleared.isSaving, isTrue);

      final clearWins = withLogo.copyWith(
        logoPath: 'club/main/yeni.png',
        clearLogoPath: true,
      );
      expect(clearWins.logoPath, isNull);
    });
  });
}
