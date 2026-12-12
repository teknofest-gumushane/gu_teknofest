import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/widget/social_account.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:tf_data/tf_data.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('SocialAccount', () {
    test('sabit sırayı korur', () {
      expect(SocialAccount.values, const [
        SocialAccount.instagram,
        SocialAccount.whatsapp,
        SocialAccount.youtube,
        SocialAccount.linkedin,
        SocialAccount.nsosyal,
      ]);
    });

    test('her hesabın icon, label ve urlIn değerleri eşleşir', () async {
      final l10n = await loadL10n();
      const info = ClubInfoModel(
        instagramUrl: 'https://example.com/instagram',
        whatsappUrl: 'https://example.com/whatsapp',
        youtubeUrl: 'https://example.com/youtube',
        linkedinUrl: 'https://example.com/linkedin',
        nsosyalUrl: 'https://example.com/nsosyal',
      );

      expect(SocialAccount.instagram.icon, TfIcons.instagram);
      expect(SocialAccount.instagram.urlIn(info), info.instagramUrl);
      expect(SocialAccount.instagram.label(l10n), l10n.socialsOpenInstagram);

      expect(SocialAccount.whatsapp.icon, TfIcons.whatsapp);
      expect(SocialAccount.whatsapp.urlIn(info), info.whatsappUrl);
      expect(SocialAccount.whatsapp.label(l10n), l10n.socialsOpenWhatsapp);

      expect(SocialAccount.youtube.icon, TfIcons.youtube);
      expect(SocialAccount.youtube.urlIn(info), info.youtubeUrl);
      expect(SocialAccount.youtube.label(l10n), l10n.socialsOpenYoutube);

      expect(SocialAccount.linkedin.icon, TfIcons.linkedin);
      expect(SocialAccount.linkedin.urlIn(info), info.linkedinUrl);
      expect(SocialAccount.linkedin.label(l10n), l10n.socialsOpenLinkedin);

      expect(SocialAccount.nsosyal.icon, TfIcons.nsosyal);
      expect(SocialAccount.nsosyal.urlIn(info), info.nsosyalUrl);
      expect(SocialAccount.nsosyal.label(l10n), l10n.socialsOpenNsosyal);
    });

    test('urlIn kulüp bilgisinde alan null ise null döner', () {
      const empty = ClubInfoModel();

      for (final account in SocialAccount.values) {
        expect(account.urlIn(empty), isNull, reason: account.name);
      }
    });
  });
}
