import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/product/image/image_source_state.dart';
import 'package:gu_teknofest/product/image/image_source_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../fakes/fake_image_url_repository.dart';

void main() {
  const samplePath = 'gallery/g01/20261001T100001Z_0000000000000001.jpg';

  group('ImageSourceViewModel', () {
    late FakeImageUrlRepository repository;
    late ProviderContainer container;

    setUp(() async {
      await ProjectDependency.reset();
      repository = FakeImageUrlRepository(const FirebaseSuccess(null));
      GetIt.I.registerSingleton<ImageUrlRepository>(repository);
      container = ProviderContainer();
    });

    tearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });

    test('başlangıç durumu const ImageSourceState() olur', () {
      final state = container.read(imageSourceViewModelProvider(samplePath));

      expect(state, const ImageSourceState());
      expect(repository.callCount, 0);
    });

    test('başarı ve dolu adres → url dolar, isResolved true olur', () async {
      const resolvedUrl = 'https://example.com/photo.jpg';
      repository.result = const FirebaseSuccess(resolvedUrl);

      await container
          .read(imageSourceViewModelProvider(samplePath).notifier)
          .resolve();

      final state = container.read(imageSourceViewModelProvider(samplePath));
      expect(state.url, resolvedUrl);
      expect(state.isResolved, isTrue);
      expect(state.isResolving, isFalse);
      expect(state.isError, isFalse);
      expect(repository.requestedPaths, [samplePath]);
    });

    test('başarı ve null adres → url null, isResolved true olur', () async {
      repository.result = const FirebaseSuccess(null);

      await container
          .read(imageSourceViewModelProvider(samplePath).notifier)
          .resolve();

      final state = container.read(imageSourceViewModelProvider(samplePath));
      expect(state.url, isNull);
      expect(state.isResolved, isTrue);
      expect(state.isResolving, isFalse);
      expect(state.isError, isFalse);
    });

    test('hata → isError true, isResolving false olur', () async {
      repository.result = const FirebaseFailure(StorageError.unknown);

      await container
          .read(imageSourceViewModelProvider(samplePath).notifier)
          .resolve();

      final state = container.read(imageSourceViewModelProvider(samplePath));
      expect(state.isError, isTrue);
      expect(state.isResolving, isFalse);
      expect(state.isResolved, isFalse);
      expect(state.url, isNull);
    });

    test('resolve iki kez çağrılınca repository bir kez çağrılır', () async {
      repository.result = const FirebaseSuccess('https://example.com/a.jpg');
      final sub = container.listen(
        imageSourceViewModelProvider(samplePath),
        (_, _) {},
      );
      addTearDown(sub.close);

      final notifier = container.read(
        imageSourceViewModelProvider(samplePath).notifier,
      );
      await notifier.resolve();
      await notifier.resolve();

      expect(repository.callCount, 1);
    });

    test('çözme sürerken ikinci resolve çağrısı yok sayılır', () async {
      final completer = Completer<StorageResult<String?>>();
      repository.pending = completer;
      final sub = container.listen(
        imageSourceViewModelProvider(samplePath),
        (_, _) {},
      );
      addTearDown(sub.close);

      final notifier = container.read(
        imageSourceViewModelProvider(samplePath).notifier,
      );
      final first = notifier.resolve();
      expect(
        container.read(imageSourceViewModelProvider(samplePath)).isResolving,
        isTrue,
      );

      await notifier.resolve();
      expect(repository.callCount, 1);

      completer.complete(const FirebaseSuccess('https://example.com/b.jpg'));
      await first;

      expect(
        container.read(imageSourceViewModelProvider(samplePath)).url,
        'https://example.com/b.jpg',
      );
      expect(repository.callCount, 1);
    });
  });
}
