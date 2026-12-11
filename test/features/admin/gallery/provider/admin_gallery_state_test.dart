import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_state.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  const sample = GalleryItemModel(
    id: 'g1',
    imagePath: 'gallery/g1/foto.jpg',
    title: 'Örnek Görsel',
  );
  const entry = ImageBatchEntry(name: 'foto.png');

  group('AdminGalleryState', () {
    test('varsayılan değerler boştur', () {
      const state = AdminGalleryState();

      expect(state.items, isEmpty);
      expect(state.showDeleted, isFalse);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(state.hasFetched, isFalse);
      expect(state.busyIds, isEmpty);
      expect(state.uploads, isEmpty);
      expect(state.isUploading, isFalse);
    });

    test('copyWith her alanı ayrı ayrı günceller ve diğerlerini korur', () {
      const initial = AdminGalleryState();

      final withItems = initial.copyWith(items: const [sample]);
      expect(withItems.items, const [sample]);
      expect(withItems.showDeleted, isFalse);

      final withDeleted = withItems.copyWith(showDeleted: true);
      expect(withDeleted.items, const [sample]);
      expect(withDeleted.showDeleted, isTrue);

      final fetching = withDeleted.copyWith(isFetching: true);
      expect(fetching.isFetching, isTrue);
      expect(fetching.isError, isFalse);

      final errored = fetching.copyWith(isError: true);
      expect(errored.isError, isTrue);
      expect(errored.hasFetched, isFalse);

      final fetched = errored.copyWith(hasFetched: true);
      expect(fetched.hasFetched, isTrue);
      expect(fetched.busyIds, isEmpty);

      final busy = fetched.copyWith(busyIds: const {'g1'});
      expect(busy.busyIds, const {'g1'});
      expect(busy.items, const [sample]);
      expect(busy.uploads, isEmpty);

      final withUploads = busy.copyWith(uploads: const [entry]);
      expect(withUploads.uploads, const [entry]);
      expect(withUploads.isUploading, isFalse);
      expect(withUploads.busyIds, const {'g1'});

      final uploading = withUploads.copyWith(isUploading: true);
      expect(uploading.isUploading, isTrue);
      expect(uploading.uploads, const [entry]);
    });

    test('eşitlik sekiz alanın tamamını karşılaştırır', () {
      const a = AdminGalleryState(
        items: [sample],
        showDeleted: true,
        isFetching: true,
        isError: true,
        hasFetched: true,
        busyIds: {'g1'},
        uploads: [entry],
        isUploading: true,
      );
      const b = AdminGalleryState(
        items: [sample],
        showDeleted: true,
        isFetching: true,
        isError: true,
        hasFetched: true,
        busyIds: {'g1'},
        uploads: [entry],
        isUploading: true,
      );

      expect(a, equals(b));
      expect(a, isNot(equals(a.copyWith(items: const []))));
      expect(a, isNot(equals(a.copyWith(showDeleted: false))));
      expect(a, isNot(equals(a.copyWith(isFetching: false))));
      expect(a, isNot(equals(a.copyWith(isError: false))));
      expect(a, isNot(equals(a.copyWith(hasFetched: false))));
      expect(a, isNot(equals(a.copyWith(busyIds: const {}))));
      expect(a, isNot(equals(a.copyWith(uploads: const []))));
      expect(a, isNot(equals(a.copyWith(isUploading: false))));
    });
  });
}
