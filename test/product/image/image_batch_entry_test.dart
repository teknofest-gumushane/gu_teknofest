import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';

void main() {
  group('ImageBatchEntry', () {
    const entry = ImageBatchEntry(name: 'a.png');

    test('varsayılan durum sırada, ilerleme 0', () {
      expect(entry.status, ImageBatchStatus.pending);
      expect(entry.progress, 0);
      expect(entry.error, isNull);
      expect(entry.path, isNull);
    });

    test('copyWith her alanı değiştirir, adı korur', () {
      final changed = entry.copyWith(
        status: ImageBatchStatus.failed,
        progress: 0.5,
        error: ImageUploadError.tooLarge,
        path: 'gallery/g1/x.png',
      );

      expect(changed.name, 'a.png');
      expect(changed.status, ImageBatchStatus.failed);
      expect(changed.progress, 0.5);
      expect(changed.error, ImageUploadError.tooLarge);
      expect(changed.path, 'gallery/g1/x.png');
      expect(changed.copyWith(), changed);
    });

    test('props beş alanı içerir', () {
      expect(entry.props, hasLength(5));
      expect(entry, isNot(const ImageBatchEntry(name: 'b.png')));
      expect(entry, isNot(entry.copyWith(status: ImageBatchStatus.done)));
      expect(entry, isNot(entry.copyWith(progress: 0.1)));
      expect(entry, isNot(entry.copyWith(error: ImageUploadError.failed)));
      expect(entry, isNot(entry.copyWith(path: 'gallery/g1/x.png')));
    });
  });

  group('ImageBatchSummary', () {
    test('truncated varsayılanı false', () {
      expect(const ImageBatchSummary(done: 1, failed: 0).truncated, isFalse);
    });

    test('props üç alanı içerir', () {
      const summary = ImageBatchSummary(done: 2, failed: 1);

      expect(summary.props, hasLength(3));
      expect(summary, const ImageBatchSummary(done: 2, failed: 1));
      expect(summary, isNot(const ImageBatchSummary(done: 3, failed: 1)));
      expect(summary, isNot(const ImageBatchSummary(done: 2, failed: 0)));
      expect(
        summary,
        isNot(const ImageBatchSummary(done: 2, failed: 1, truncated: true)),
      );
    });
  });
}
