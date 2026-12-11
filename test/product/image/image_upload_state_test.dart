import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:gu_teknofest/product/image/image_upload_state.dart';

void main() {
  group('ImageUploadState', () {
    test('varsayılanlar boş ve meşgul değil', () {
      const state = ImageUploadState();

      expect(state.isPicking, isFalse);
      expect(state.isUploading, isFalse);
      expect(state.progress, 0);
      expect(state.error, isNull);
      expect(state.isBusy, isFalse);
    });

    test('copyWith her alanı değiştirir, verilmeyenleri korur', () {
      const state = ImageUploadState();

      expect(state.copyWith(isPicking: true).isPicking, isTrue);
      expect(state.copyWith(isUploading: true).isUploading, isTrue);
      expect(state.copyWith(progress: 0.5).progress, 0.5);
      expect(
        state.copyWith(error: ImageUploadError.failed).error,
        ImageUploadError.failed,
      );
      expect(state.copyWith(), state);

      const full = ImageUploadState(
        isPicking: true,
        isUploading: true,
        progress: 0.3,
        error: ImageUploadError.tooLarge,
      );
      expect(full.copyWith(), full);
    });

    test('clearError hatayı null yapar, diğer alanları korur', () {
      const state = ImageUploadState(
        isUploading: true,
        progress: 0.4,
        error: ImageUploadError.invalidType,
      );

      final cleared = state.copyWith(clearError: true);

      expect(cleared.error, isNull);
      expect(cleared.isUploading, isTrue);
      expect(cleared.progress, 0.4);
    });

    test('props dört alanı içerir', () {
      const base = ImageUploadState();

      expect(base.props, hasLength(4));
      expect(base, isNot(base.copyWith(isPicking: true)));
      expect(base, isNot(base.copyWith(isUploading: true)));
      expect(base, isNot(base.copyWith(progress: 0.1)));
      expect(base, isNot(base.copyWith(error: ImageUploadError.failed)));
    });

    test('isBusy seçim ya da yükleme sürerken true', () {
      const state = ImageUploadState();

      expect(state.copyWith(isPicking: true).isBusy, isTrue);
      expect(state.copyWith(isUploading: true).isBusy, isTrue);
      expect(state.copyWith(error: ImageUploadError.failed).isBusy, isFalse);
    });
  });
}
