import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_state.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_view_model.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_gallery_repository.dart';
import '../../../../fakes/fake_image_file_picker.dart';
import '../../../../fakes/fake_image_upload_repository.dart';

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

/// [condition] sağlanana kadar olay kuyruğunu boşaltır.
Future<void> _until(bool Function() condition) async {
  for (var i = 0; i < 100 && !condition(); i++) {
    await Future<void>.delayed(Duration.zero);
  }
  expect(condition(), isTrue);
}

void main() {
  late FakeGalleryRepository fake;
  late FakeImageFilePicker picker;
  late FakeImageUploadRepository upload;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeGalleryRepository(const FirebaseSuccess(_liveItems))
      ..deletedResult = const FirebaseSuccess(_deletedItems);
    GetIt.I.registerSingleton<GalleryRepository>(fake);
    picker = FakeImageFilePicker();
    await registerFakeImageFilePicker(picker);
    upload = FakeImageUploadRepository();
    GetIt.I.registerSingleton<ImageUploadRepository>(upload);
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

  group('AdminGalleryViewModel · addImages', () {
    const draftOwner = ImageOwner.gallery('gorsel-taslak');
    final draftPath = draftOwner.pathFor(
      FakeImageUploadRepository.defaultFileName,
    );

    AdminGalleryViewModel notifier() =>
        container.read(adminGalleryViewModelProvider.notifier);

    AdminGalleryState state() => container.read(adminGalleryViewModelProvider);

    test('seçim yoksa null döner, yükleme yapılmaz', () async {
      await notifier().fetch();

      final summary = await notifier().addImages();

      expect(summary, isNull);
      expect(picker.pickCount, 1);
      expect(upload.calls, isEmpty);
      expect(fake.newIdCount, 0);
      expect(fake.createdItems, isEmpty);
      expect(state().uploads, isEmpty);
      expect(state().isUploading, isFalse);
    });

    test(
      '3 dosya: 3 kayıt, kimlik yükleme sahibiyle aynı, sıra sonda, başlık '
      'boş; özet (3, 0) ve ardından fetch',
      () async {
        picker.images = [
          samplePng(name: 'a.png'),
          sampleJpeg(name: 'b.jpg'),
          samplePng(name: 'c.png'),
        ];
        await notifier().fetch();
        expect(fake.fetchCount, 1);

        final summary = await notifier().addImages();

        expect(summary, const ImageBatchSummary(done: 3, failed: 0));
        expect(fake.newIdCount, 3);
        expect(upload.calls, hasLength(3));
        expect(fake.createdItems, hasLength(3));
        for (var i = 0; i < 3; i++) {
          final created = fake.createdItems[i];
          expect(upload.calls[i].owner, ImageOwner.gallery(created.id));
          expect(created.id, 'gorsel-taslak');
          expect(created.imagePath, draftPath);
          expect(created.title, isEmpty);
          expect(created.displayOrder, 3 + i);
        }
        expect(state().uploads.map((entry) => entry.name), [
          'a.png',
          'b.jpg',
          'c.png',
        ]);
        expect(
          state().uploads.map((entry) => entry.status),
          everyElement(ImageBatchStatus.done),
        );
        expect(state().isUploading, isFalse);
        expect(fake.fetchCount, 2);
      },
    );

    test('ikinci dosyada yükleme hatası → özet (2, 1), satır failed', () async {
      picker.images = [
        samplePng(name: 'a.png'),
        samplePng(name: 'b.png'),
        samplePng(name: 'c.png'),
      ];
      await notifier().fetch();
      final first = Completer<StorageResult<String>>();
      upload.pending = first;

      final future = notifier().addImages();
      await _until(() => upload.calls.length == 1);
      expect(state().isUploading, isTrue);
      expect(state().uploads.map((entry) => entry.status), [
        ImageBatchStatus.uploading,
        ImageBatchStatus.pending,
        ImageBatchStatus.pending,
      ]);

      final second = Completer<StorageResult<String>>();
      upload.pending = second;
      first.complete(FirebaseSuccess(draftPath));
      await _until(() => upload.calls.length == 2);
      second.complete(const FirebaseFailure(StorageError.unauthorized));

      final summary = await future;

      expect(summary, const ImageBatchSummary(done: 2, failed: 1));
      final uploads = state().uploads;
      expect(uploads[0].status, ImageBatchStatus.done);
      expect(uploads[1].status, ImageBatchStatus.failed);
      expect(uploads[1].error, ImageUploadError.unauthorized);
      expect(uploads[2].status, ImageBatchStatus.done);
      expect(fake.createdItems.map((item) => item.displayOrder), [3, 4]);
    });

    test('kayıt oluşturulamazsa satır failed olur', () async {
      picker.images = [samplePng()];
      fake.createResult = const FirebaseFailure(FirestoreError.unavailable);
      await notifier().fetch();

      final summary = await notifier().addImages();

      expect(summary, const ImageBatchSummary(done: 0, failed: 1));
      expect(fake.createdItems, hasLength(1));
      final entry = state().uploads.single;
      expect(entry.status, ImageBatchStatus.failed);
      expect(entry.error, ImageUploadError.failed);
    });

    test('12 dosya → 10 yükleme ve truncated', () async {
      picker.images = [
        for (var i = 0; i < 12; i++) samplePng(name: 'g$i.png'),
      ];
      await notifier().fetch();

      final summary = await notifier().addImages();

      expect(
        summary,
        const ImageBatchSummary(
          done: Limits.imageBatchMaxCount,
          failed: 0,
          truncated: true,
        ),
      );
      expect(upload.calls, hasLength(Limits.imageBatchMaxCount));
      expect(fake.createdItems, hasLength(Limits.imageBatchMaxCount));
      expect(state().uploads, hasLength(Limits.imageBatchMaxCount));
    });

    test('silinenler görünümünde null döner', () async {
      picker.images = [samplePng()];
      await notifier().setShowDeleted(true);

      final summary = await notifier().addImages();

      expect(summary, isNull);
      expect(picker.pickCount, 0);
      expect(upload.calls, isEmpty);
    });

    test('yükleme sürerken ikinci çağrı yok sayılır', () async {
      picker.images = [samplePng()];
      await notifier().fetch();
      final completer = Completer<StorageResult<String>>();
      upload.pending = completer;

      final future = notifier().addImages();
      await _until(() => upload.calls.length == 1);

      expect(await notifier().addImages(), isNull);
      expect(picker.pickCount, 1);

      completer.complete(FirebaseSuccess(draftPath));
      expect(await future, const ImageBatchSummary(done: 1, failed: 0));
      expect(fake.createdItems, hasLength(1));
    });

    test(
      'clearUploads yükleme sürerken bir şey yapmaz, bitince listeyi '
      'temizler',
      () async {
        picker.images = [samplePng()];
        await notifier().fetch();
        final completer = Completer<StorageResult<String>>();
        upload.pending = completer;

        final future = notifier().addImages();
        await _until(() => upload.calls.length == 1);
        notifier().clearUploads();
        expect(state().uploads, hasLength(1));

        completer.complete(FirebaseSuccess(draftPath));
        await future;
        notifier().clearUploads();

        expect(state().uploads, isEmpty);
        expect(state().isUploading, isFalse);
      },
    );
  });
}
