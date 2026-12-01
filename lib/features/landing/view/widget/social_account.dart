import 'package:gu_teknofest/core/constants/app_constants.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';

/// Sosyal medya bölümünde sabit sırada gösterilen kulüp hesapları.
enum SocialAccount {
  /// Instagram hesabı.
  instagram,

  /// WhatsApp bağlantısı.
  whatsapp,

  /// YouTube kanalı.
  youtube,

  /// LinkedIn sayfası.
  linkedin;

  /// Hesabın kayıtlı marka ikonu.
  TfIconData get icon => switch (this) {
    SocialAccount.instagram => TfIcons.instagram,
    SocialAccount.whatsapp => TfIcons.whatsapp,
    SocialAccount.youtube => TfIcons.youtube,
    SocialAccount.linkedin => TfIcons.linkedin,
  };

  /// `AppConstants` içindeki varsayılan adres.
  String get defaultUrl => switch (this) {
    SocialAccount.instagram => AppConstants.instagramUrl,
    SocialAccount.whatsapp => AppConstants.whatsappUrl,
    SocialAccount.youtube => AppConstants.youtubeUrl,
    SocialAccount.linkedin => AppConstants.linkedinUrl,
  };

  /// İpucu ve ekran okuyucu etiketi (yeni sekme bilgisiyle).
  String label(AppLocalizations l10n) => switch (this) {
    SocialAccount.instagram => l10n.socialsOpenInstagram,
    SocialAccount.whatsapp => l10n.socialsOpenWhatsapp,
    SocialAccount.youtube => l10n.socialsOpenYoutube,
    SocialAccount.linkedin => l10n.socialsOpenLinkedin,
  };
}
