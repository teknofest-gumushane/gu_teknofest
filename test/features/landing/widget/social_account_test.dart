import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/core/constants/app_constants.dart';
import 'package:gu_teknofest/features/landing/view/widget/social_account.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('SocialAccount', () {
    test('sabit sırayı korur', () {
      expect(SocialAccount.values, const [
        SocialAccount.instagram,
        SocialAccount.whatsapp,
        SocialAccount.youtube,
        SocialAccount.linkedin,
      ]);
    });

    test('her hesabın icon, defaultUrl ve label değerleri eşleşir', () async {
      final l10n = await loadL10n();

      expect(SocialAccount.instagram.icon, TfIcons.instagram);
      expect(SocialAccount.instagram.defaultUrl, AppConstants.instagramUrl);
      expect(SocialAccount.instagram.label(l10n), l10n.socialsOpenInstagram);

      expect(SocialAccount.whatsapp.icon, TfIcons.whatsapp);
      expect(SocialAccount.whatsapp.defaultUrl, AppConstants.whatsappUrl);
      expect(SocialAccount.whatsapp.label(l10n), l10n.socialsOpenWhatsapp);

      expect(SocialAccount.youtube.icon, TfIcons.youtube);
      expect(SocialAccount.youtube.defaultUrl, AppConstants.youtubeUrl);
      expect(SocialAccount.youtube.label(l10n), l10n.socialsOpenYoutube);

      expect(SocialAccount.linkedin.icon, TfIcons.linkedin);
      expect(SocialAccount.linkedin.defaultUrl, AppConstants.linkedinUrl);
      expect(SocialAccount.linkedin.label(l10n), l10n.socialsOpenLinkedin);
    });
  });
}
