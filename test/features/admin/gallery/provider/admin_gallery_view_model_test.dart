import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_state.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_gallery_repository.dart';

const _liveItems = [
  GalleryItemModel(
    id: 'g1',
    imagePath: 'gallery/g1/1.jpg',
    title: 'Atölye Çalışması',
    description: 'Takım hazırlık günü.',
  ),
  GalleryItemModel(
    id: 'g2',
    imagePath: 'gallery/g2/2.jpg',
    displayOrder: 2,
  ),
];

const _deletedItems = [
  GalleryItemModel(
    id: 'g3',
    imagePath: 'gallery/g3/3.jpg',
    title: 'Silinmiş Görsel',
    displayOrder: 3,
    isDeleted: true,
  ),
];

void main() {
  late FakeGalleryRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeGalleryRepository(const FirebaseSuccess(_liveItems))
      ..deletedResult = const FirebaseSuccess(_deletedItems);
    GetIt.I.registerSingleton<GalleryRepository>(fake);
    container = ProviderContainer()
      ..listen(adminGalleryViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  group('AdminGalleryViewModel', () {
    test('başlangıç durumu boştur', () {
      expect(
        container.read(adminGalleryViewModelProvider),
        const AdminGalleryState(),
      );
      expect(fake.fetchCount, 0);
    });

    test('fetch başarıda canlı galeri kayıtlarını doldurur', () async {
      await container.read(adminGalleryViewModelProvider.notifier).fetch();

      final state = container.read(adminGalleryViewModelProvider);
      expect(state.items, _liveItems);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(state.hasFetched, isTrue);
      expect(fake.fetchCount, 1);
      expect(fake.fetchDeletedCount, 0);
    });

    test('fetch hatada isError true yapar', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);

      await container.read(adminGalleryViewModelProvider.notifier).fetch();

      final state = container.read(adminGalleryViewModelProvider);
      expect(state.isError, isTrue);
      expect(state.isFetching, isFalse);
      expect(state.hasFetched, isTrue);
      expect(state.items, isEmpty);
    });

    test('art arda iki fetch çağrısı tek istek yapar', () async {
      final completer = Completer<FirestoreResult<List<GalleryItemModel>>>();
      fake.pending = completer;
      final notifier = container.read(adminGalleryViewModelProvider.notifier);

      final first = notifier.fetch();
      final second = notifier.fetch();
      expect(fake.fetchCount, 1);

      completer.complete(const FirebaseSuccess(_liveItems));
      await Future.wait([first, second]);

      expect(fake.fetchCount, 1);
      expect(container.read(adminGalleryViewModelProvider).items, _liveItems);
    });

    test(
      'setShowDeleted true iken fetchDeletedGalleryItems, false iken '
      'fetchGallery çağırır',
      () async {
        final notifier = container.read(adminGalleryViewModelProvider.notifier);

        await notifier.setShowDeleted(true);
        var state = container.read(adminGalleryViewModelProvider);
        expect(state.showDeleted, isTrue);
        expect(state.items, _deletedItems);
        expect(fake.fetchDeletedCount, 1);
        expect(fake.fetchCount, 0);

        await notifier.setShowDeleted(true);
        expect(fake.fetchDeletedCount, 1);

        await notifier.setShowDeleted(false);
        state = container.read(adminGalleryViewModelProvider);
        expect(state.showDeleted, isFalse);
        expect(state.items, _liveItems);
        expect(fake.fetchCount, 1);
      },
    );

    test(
      'softDelete busyIds yönetir; başarıda kaydı listeden kaldırır',
      () async {
        final notifier = container.read(adminGalleryViewModelProvider.notifier);
        await notifier.fetch();

        final completer = Completer<FirestoreResult<void>>();
        fake.softDeletePending = completer;

        final first = notifier.softDelete('g1');
        expect(
          container.read(adminGalleryViewModelProvider).busyIds,
          const {'g1'},
        );

        final duplicate = await notifier.softDelete('g1');
        expect(duplicate, isFalse);
        expect(fake.softDeletedIds, const ['g1']);

        completer.complete(const FirebaseSuccess(null));
        expect(await first, isTrue);

        final state = container.read(adminGalleryViewModelProvider);
        expect(state.busyIds, isEmpty);
        expect(state.items.map((item) => item.id), const ['g2']);
      },
    );

    test('softDelete hatada false döner ve kaydı korur', () async {
      final notifier = container.read(adminGalleryViewModelProvider.notifier);
      await notifier.fetch();
      fake.softDeleteResult = const FirebaseFailure(FirestoreError.unavailable);

      final ok = await notifier.softDelete('g1');

      expect(ok, isFalse);
      final state = container.read(adminGalleryViewModelProvider);
      expect(state.busyIds, isEmpty);
      expect(state.items, _liveItems);
    });

    test(
      'restore busyIds yönetir; başarıda listeden kaldırır, hatada korur',
      () async {
        final notifier = container.read(adminGalleryViewModelProvider.notifier);
        await notifier.setShowDeleted(true);

        fake.restoreResult = const FirebaseFailure(FirestoreError.unavailable);
        expect(await notifier.restore('g3'), isFalse);
        expect(
          container.read(adminGalleryViewModelProvider).items,
          _deletedItems,
        );

        fake.restoreResult = const FirebaseSuccess(null);
        final completer = Completer<FirestoreResult<void>>();
        fake.restorePending = completer;

        final future = notifier.restore('g3');
        expect(
          container.read(adminGalleryViewModelProvider).busyIds,
          const {'g3'},
        );
        expect(await notifier.restore('g3'), isFalse);

        completer.complete(const FirebaseSuccess(null));
        expect(await future, isTrue);

        final state = container.read(adminGalleryViewModelProvider);
        expect(state.busyIds, isEmpty);
        expect(state.items, isEmpty);
        expect(fake.restoredIds, const ['g3', 'g3']);
      },
    );

    test('okuma sürerken container kapanırsa hata fırlatmaz', () async {
      final completer = Completer<FirestoreResult<List<GalleryItemModel>>>();
      fake.pending = completer;

      final future = container
          .read(adminGalleryViewModelProvider.notifier)
          .fetch();
      container.dispose();
      completer.complete(const FirebaseSuccess(_liveItems));

      await expectLater(future, completes);
    });
  });
}
