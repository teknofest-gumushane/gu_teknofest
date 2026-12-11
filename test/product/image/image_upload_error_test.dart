import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:gu_teknofest/product/image/image_upload_error_x.dart';
import 'package:tf_data/tf_data.dart';

import '../../helpers/pump_app.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  test('fromStorageError her StorageError değerini eşler; canceled → null', () {
    const expected = <StorageError, ImageUploadError?>{
      StorageError.sizeLimit: ImageUploadError.tooLarge,
      StorageError.invalidType: ImageUploadError.invalidType,
      StorageError.noFile: ImageUploadError.unreadable,
      StorageError.unauthorized: ImageUploadError.unauthorized,
      StorageError.canceled: null,
      StorageError.notFound: ImageUploadError.failed,
      StorageError.quotaExceeded: ImageUploadError.failed,
      StorageError.retryLimitExceeded: ImageUploadError.failed,
      StorageError.unknown: ImageUploadError.failed,
      StorageError.timeout: ImageUploadError.failed,
    };

    expect(expected.keys, containsAll(StorageError.values));
    for (final error in StorageError.values) {
      expect(
        ImageUploadError.fromStorageError(error),
        expected[error],
        reason: error.name,
      );
    }
  });

  test(
    'her ImageUploadError değeri boş olmayan beklenen ARB metnine eşlenir',
    () {
      final expected = <ImageUploadError, String>{
        ImageUploadError.tooLarge: l10n.imageUploadErrorTooLarge(
          Limits.imageMaxMegabytes,
        ),
        ImageUploadError.invalidType: l10n.imageUploadErrorInvalidType,
        ImageUploadError.unreadable: l10n.imageUploadErrorUnreadable,
        ImageUploadError.unauthorized: l10n.imageUploadErrorUnauthorized,
        ImageUploadError.failed: l10n.imageUploadErrorFailed,
      };

      expect(expected.keys, containsAll(ImageUploadError.values));
      for (final error in ImageUploadError.values) {
        final text = error.message(l10n);
        expect(text, isNotEmpty);
        expect(text, expected[error]);
      }
    },
  );
}
