import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:tf_data/tf_data.dart';

/// [ImageUploadError] değerlerini yerelleştirilmiş hata metinlerine çevirir.
extension ImageUploadErrorX on ImageUploadError {
  /// Bu yükleme hatasının [l10n] karşılığını döner.
  String message(AppLocalizations l10n) => switch (this) {
    ImageUploadError.tooLarge => l10n.imageUploadErrorTooLarge(
      Limits.imageMaxMegabytes,
    ),
    ImageUploadError.invalidType => l10n.imageUploadErrorInvalidType,
    ImageUploadError.unreadable => l10n.imageUploadErrorUnreadable,
    ImageUploadError.unauthorized => l10n.imageUploadErrorUnauthorized,
    ImageUploadError.failed => l10n.imageUploadErrorFailed,
  };
}
