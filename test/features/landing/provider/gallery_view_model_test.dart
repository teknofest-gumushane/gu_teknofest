import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/provider/gallery_state.dart';
import 'package:gu_teknofest/features/landing/provider/gallery_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_gallery_repository.dart';

void main() {
  const sampleItems = [
    GalleryItemModel(
      id: 'g01',
      imagePath: 'gallery/g01/1.jpg',
      title: 'Görsel 1',
      description: 'İlk açıklama',
      displayOrder: 1,
    ),
    GalleryItemModel(
      id: 'g02',
      imagePath: 'gallery/g02/2.jpg',
      title: 'Görsel 2',
      displayOrder: 2,
    ),
  ];

  group('GalleryViewModel', () {
    late FakeGalleryRepository repository;
    late ProviderContainer container;

    setUp(() async {
      await ProjectDependency.reset();
      repository = FakeGalleryRepository(const FirebaseSuccess(sampleItems));
      GetIt.I.registerSingleton<GalleryRepository>(repository);
      container = ProviderContainer();
    });

    tearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });

    test('başlangıç durumu const GalleryState() olur', () {
      expect(container.read(galleryViewModelProvider), const GalleryState());
      expect(repository.fetchCount, 0);
    });

    test('başarı → öğeler sırasıyla yüklenir ve isFetching kapanır', () async {
      await container.read(galleryViewModelProvider.notifier).fetch();

      final state = container.read(galleryViewModelProvider);
      expect(state.items, sampleItems);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(repository.fetchCount, 1);
    });

    test('hata → isError true olur ve sonraki fetch yeniden dener', () async {
      repository.result = const FirebaseFailure(FirestoreError.unavailable);

      await container.read(galleryViewModelProvider.notifier).fetch();

      var state = container.read(galleryViewModelProvider);
      expect(state.isError, isTrue);
      expect(state.isFetching, isFalse);
      expect(state.items, isEmpty);

      repository.result = const FirebaseSuccess(sampleItems);
      await container.read(galleryViewModelProvider.notifier).fetch();

      state = container.read(galleryViewModelProvider);
      expect(state.isError, isFalse);
      expect(state.items, sampleItems);
      expect(repository.fetchCount, 2);
    });

    test(
      'tek okuma: başarılı okumadan sonra ikinci fetch yok sayılır',
      () async {
        final sub = container.listen(galleryViewModelProvider, (_, _) {});
        addTearDown(sub.close);

        final notifier = container.read(galleryViewModelProvider.notifier);
        await notifier.fetch();
        await notifier.fetch();

        expect(repository.fetchCount, 1);
      },
    );

    test('okuma sürerken ikinci fetch çağrısı yok sayılır', () async {
      final completer = Completer<FirestoreResult<List<GalleryItemModel>>>();
      repository.pending = completer;
      final sub = container.listen(galleryViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      final notifier = container.read(galleryViewModelProvider.notifier);
      final first = notifier.fetch();
      expect(container.read(galleryViewModelProvider).isFetching, isTrue);

      await notifier.fetch();
      expect(repository.fetchCount, 1);

      completer.complete(const FirebaseSuccess(sampleItems));
      await first;

      expect(container.read(galleryViewModelProvider).items, sampleItems);
      expect(repository.fetchCount, 1);
    });
  });
}
