import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';

/// [FormFieldError] değerlerini yerelleştirilmiş hata metinlerine çevirir.
extension FormFieldErrorX on FormFieldError {
  /// Bu doğrulama hatasının [l10n] karşılığını döner.
  String message(AppLocalizations l10n) => switch (this) {
    FormFieldError.required => l10n.formErrorRequired,
    FormFieldError.tooShort => l10n.formErrorTooShort,
    FormFieldError.tooLong => l10n.formErrorTooLong,
    FormFieldError.invalidFormat => l10n.formErrorInvalidFormat,
    FormFieldError.invalidEmail => l10n.formErrorInvalidEmail,
    FormFieldError.limitExceeded => l10n.formErrorLimitExceeded,
  };
}
