import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/image/image_source_state.dart';

void main() {
  group('ImageSourceState', () {
    test('varsayılan değerler boş ve çözülmemiş durumdadır', () {
      const state = ImageSourceState();

      expect(state.url, isNull);
      expect(state.isResolving, isFalse);
      expect(state.isResolved, isFalse);
      expect(state.isError, isFalse);
    });

    test('copyWith her alanı ayrı ayrı günceller', () {
      const initial = ImageSourceState();

      final resolving = initial.copyWith(isResolving: true);
      expect(resolving.isResolving, isTrue);
      expect(resolving.url, isNull);
      expect(resolving.isResolved, isFalse);
      expect(resolving.isError, isFalse);

      final resolved = resolving.copyWith(
        url: 'https://example.com/a.jpg',
        isResolving: false,
        isResolved: true,
      );
      expect(resolved.url, 'https://example.com/a.jpg');
      expect(resolved.isResolving, isFalse);
      expect(resolved.isResolved, isTrue);
      expect(resolved.isError, isFalse);

      final cleared = resolved.copyWith(clearUrl: true);
      expect(cleared.url, isNull);
      expect(cleared.isResolved, isTrue);

      final errored = cleared.copyWith(isError: true);
      expect(errored.isError, isTrue);
      expect(errored.url, isNull);
    });

    test('eşitlik tüm alanları karşılaştırır', () {
      const base = ImageSourceState(
        url: 'https://example.com/a.jpg',
        isResolved: true,
      );

      expect(
        base,
        const ImageSourceState(
          url: 'https://example.com/a.jpg',
          isResolved: true,
        ),
      );
      expect(base, isNot(base.copyWith(url: 'https://example.com/b.jpg')));
      expect(base, isNot(base.copyWith(clearUrl: true)));
      expect(base, isNot(base.copyWith(isResolving: true)));
      expect(base, isNot(base.copyWith(isResolved: false)));
      expect(base, isNot(base.copyWith(isError: true)));
    });
  });
}
