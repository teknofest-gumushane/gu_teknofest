import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/form/form_field_error_x.dart';

import '../../helpers/pump_app.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  test(
    'her FormFieldError değeri boş olmayan beklenen ARB metnine eşlenir',
    () {
      final expected = <FormFieldError, String>{
        FormFieldError.required: l10n.formErrorRequired,
        FormFieldError.tooShort: l10n.formErrorTooShort,
        FormFieldError.tooLong: l10n.formErrorTooLong,
        FormFieldError.invalidFormat: l10n.formErrorInvalidFormat,
        FormFieldError.invalidEmail: l10n.formErrorInvalidEmail,
        FormFieldError.limitExceeded: l10n.formErrorLimitExceeded,
      };

      expect(expected.keys, containsAll(FormFieldError.values));
      for (final error in FormFieldError.values) {
        final text = error.message(l10n);
        expect(text, isNotEmpty);
        expect(text, expected[error]);
      }
    },
  );
}
