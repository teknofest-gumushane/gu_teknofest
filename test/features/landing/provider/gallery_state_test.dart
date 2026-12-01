import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/provider/gallery_state.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  const sampleItems = [
    GalleryItemModel(
      id: 'g01',
      imagePath: 'gallery/g01/1.jpg',
      title: 'Görsel 1',
      displayOrder: 1,
    ),
  ];

  group('GalleryState', () {
    test('varsayılan değerler boş ve beklemede değildir', () {
      const state = GalleryState();

      expect(state.items, isEmpty);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
    });

    test('copyWith her alanı ayrı ayrı günceller', () {
      const initial = GalleryState();

      final fetching = initial.copyWith(isFetching: true);
      expect(fetching.isFetching, isTrue);
      expect(fetching.items, isEmpty);
      expect(fetching.isError, isFalse);

      final loaded = fetching.copyWith(items: sampleItems, isFetching: false);
      expect(loaded.items, sampleItems);
      expect(loaded.isFetching, isFalse);
      expect(loaded.isError, isFalse);

      final errored = loaded.copyWith(isError: true);
      expect(errored.isError, isTrue);
      expect(errored.items, sampleItems);
    });

    test('eşitlik tüm alanları karşılaştırır', () {
      const base = GalleryState(items: sampleItems);

      expect(base, const GalleryState(items: sampleItems));
      expect(base, isNot(base.copyWith(items: const [])));
      expect(base, isNot(base.copyWith(isFetching: true)));
      expect(base, isNot(base.copyWith(isError: true)));
    });
  });
}
