import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:tf_data/tf_data.dart';

/// Sosyal medya bölümünde sabit sırada gösterilen kulüp hesapları.
enum SocialAccount {
  /// Instagram hesabı.
  instagram,

  /// WhatsApp bağlantısı.
  whatsapp,

  /// YouTube kanalı.
  youtube,

  /// LinkedIn sayfası.
  linkedin,

  /// NSosyal hesabı.
  nsosyal;

  /// Hesabın kayıtlı marka ikonu.
  TfIconData get icon => switch (this) {
    SocialAccount.instagram => TfIcons.instagram,
    SocialAccount.whatsapp => TfIcons.whatsapp,
    SocialAccount.youtube => TfIcons.youtube,
    SocialAccount.linkedin => TfIcons.linkedin,
    SocialAccount.nsosyal => TfIcons.nsosyal,
  };

  /// [info] içindeki bu hesaba karşılık gelen adres; tanımlı değilse `null`.
  String? urlIn(ClubInfoModel info) => switch (this) {
    SocialAccount.instagram => info.instagramUrl,
    SocialAccount.whatsapp => info.whatsappUrl,
    SocialAccount.youtube => info.youtubeUrl,
    SocialAccount.linkedin => info.linkedinUrl,
    SocialAccount.nsosyal => info.nsosyalUrl,
  };

  /// İpucu ve ekran okuyucu etiketi (yeni sekme bilgisiyle).
  String label(AppLocalizations l10n) => switch (this) {
    SocialAccount.instagram => l10n.socialsOpenInstagram,
    SocialAccount.whatsapp => l10n.socialsOpenWhatsapp,
    SocialAccount.youtube => l10n.socialsOpenYoutube,
    SocialAccount.linkedin => l10n.socialsOpenLinkedin,
    SocialAccount.nsosyal => l10n.socialsOpenNsosyal,
  };
}
