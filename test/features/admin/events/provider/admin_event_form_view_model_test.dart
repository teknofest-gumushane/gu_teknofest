// Test fixture constructors intentionally spell defaults for contract clarity.
// ignore_for_file: avoid_redundant_argument_values

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_state.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_view_model.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_event_repository.dart';
import '../../../../fakes/fake_image_file_picker.dart';
import '../../../../fakes/fake_image_upload_repository.dart';

final _deleted = EventModel(
  id: 'e9',
  name: 'Silinmiş etkinlik',
  eventTime: DateTime.utc(2026, 1, 1, 15),
  isDeleted: true,
);

final _original = EventModel(
  id: 'e1',
  name: 'Eski etkinlik',
  eventTime: DateTime.utc(2026, 12, 1, 15),
  images: const [
    EventImageModel(path: 'events/e1/a.jpg', title: 'Sahne'),
    EventImageModel(path: 'events/e1/b.jpg', description: 'Ödül töreni'),
  ],
  createdAt: DateTime.utc(2026, 1, 1),
  createdBy: 'admin',
);

/// [condition] sağlanana kadar olay kuyruğunu boşaltır.
Future<void> _until(bool Function() condition) async {
  for (var i = 0; i < 100 && !condition(); i++) {
    await Future<void>.delayed(Duration.zero);
  }
  expect(condition(), isTrue);
}

void main() {
  late FakeEventRepository fake;
  late FakeImageFilePicker picker;
  late FakeImageUploadRepository upload;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeEventRepository(FirebaseSuccess([_original]));
    GetIt.I.registerSingleton<EventRepository>(fake);
    picker = FakeImageFilePicker();
    await registerFakeImageFilePicker(picker);
    upload = FakeImageUploadRepository();
    GetIt.I.registerSingleton<ImageUploadRepository>(upload);
    container = ProviderContainer()
      ..listen(adminEventFormViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  Future<void> saveWith(
    AdminEventFormViewModel notifier, {
    String name = 'Etkinlik',
    String description = '',
  }) => notifier.save(
    name: name,
    description: description,
    date: DateTime(2026, 12, 1),
    hour: 18,
    minute: 30,
    location: '',
    place: '',
  );

  group('load', () {
    test('kayıt bulunur → original dolu', () async {
      await container.read(adminEventFormViewModelProvider.notifier).load('e1');
      final state = container.read(adminEventFormViewModelProvider);
      expect(state.original, _original);
      expect(state.draftId, 'e1');
      expect(state.images, _original.images);
      expect(state.isLoading, isFalse);
      expect(state.isNotFound, isFalse);
      expect(state.isLoadError, isFalse);
      expect(fake.newIdCount, 0);
    });

    test('bilinmeyen kimlik → isNotFound', () async {
      await container
          .read(adminEventFormViewModelProvider.notifier)
          .load('yok');
      final state = container.read(adminEventFormViewModelProvider);
      expect(state.isNotFound, isTrue);
      expect(state.original, isNull);
    });

    test('okuma hatası → isLoadError', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);
      await container.read(adminEventFormViewModelProvider.notifier).load('e1');
      final state = container.read(adminEventFormViewModelProvider);
      expect(state.isLoadError, isTrue);
      expect(state.isLoading, isFalse);
    });

    test('silinmiş kayıt (canlı listede yok) → isNotFound', () async {
      fake.deletedResult = FirebaseSuccess([_deleted]);
      await container.read(adminEventFormViewModelProvider.notifier).load('e9');
      final state = container.read(adminEventFormViewModelProvider);
      expect(state.isNotFound, isTrue);
      expect(state.original, isNull);
    });
  });

  test('boş formda ad, tarih ve saat doğrulanır', () async {
    await container
        .read(adminEventFormViewModelProvider.notifier)
        .save(
          name: '',
          description: '',
          date: null,
          hour: null,
          minute: null,
          location: '',
          place: '',
        );
    final errors = container.read(adminEventFormViewModelProvider).errors;
    expect(errors[AdminEventField.name], FormFieldError.required);
    expect(errors[AdminEventField.date], FormFieldError.required);
    expect(errors[AdminEventField.time], FormFieldError.required);
    expect(fake.savedItems, isEmpty);
    expect(fake.createdItems, isEmpty);
  });

  test('tek harfli ad tooShort, 121 karakter tooLong olur', () async {
    final notifier = container.read(adminEventFormViewModelProvider.notifier);
    await saveWith(notifier, name: 'A');
    expect(
      container
          .read(adminEventFormViewModelProvider)
          .errors[AdminEventField.name],
      FormFieldError.tooShort,
    );
    await saveWith(notifier, name: 'a' * (Limits.shortTextMaxLength + 1));
    expect(
      container
          .read(adminEventFormViewModelProvider)
          .errors[AdminEventField.name],
      FormFieldError.tooLong,
    );
    expect(fake.savedItems, isEmpty);
  });

  test('2001 karakterlik açıklama tooLong olur', () async {
    await saveWith(
      container.read(adminEventFormViewModelProvider.notifier),
      description: 'a' * (Limits.longTextMaxLength + 1),
    );
    expect(
      container
          .read(adminEventFormViewModelProvider)
          .errors[AdminEventField.description],
      FormFieldError.tooLong,
    );
    expect(fake.savedItems, isEmpty);
  });

  test('yeni etkinlikte İstanbul saati UTC olarak kaydedilir', () async {
    final notifier = container.read(adminEventFormViewModelProvider.notifier)
      ..startNew();
    await notifier.save(
      name: '  Yeni etkinlik  ',
      description: ' Açıklama ',
      date: DateTime(2026, 12, 1),
      hour: 18,
      minute: 30,
      location: ' Gümüşhane ',
      place: ' Salon ',
    );
    expect(fake.savedItems, isEmpty);
    final sent = fake.createdItems.single;
    expect(sent.id, 'etkinlik-taslak');
    expect(sent.name, 'Yeni etkinlik');
    expect(sent.description, 'Açıklama');
    expect(sent.location, 'Gümüşhane');
    expect(sent.place, 'Salon');
    expect(sent.eventTime, DateTime.utc(2026, 12, 1, 15, 30));
    expect(sent.eventTime, TfDateTimeX.istanbulToUtc(2026, 12, 1, 18, 30));
    expect(sent.eventTime.isUtc, isTrue);
    expect(container.read(adminEventFormViewModelProvider).saved, isNotNull);
  });

  test('düzenlemede metadata ve görseller korunur', () async {
    final notifier = container.read(adminEventFormViewModelProvider.notifier);
    await notifier.load('e1');
    await notifier.save(
      name: 'Güncel',
      description: '',
      date: DateTime(2026, 12, 2),
      hour: 10,
      minute: 0,
      location: '',
      place: '',
    );
    final sent = fake.savedItems.single;
    expect(sent.id, 'e1');
    expect(sent.images, _original.images);
    expect(sent.createdAt, _original.createdAt);
    expect(sent.createdBy, 'admin');
  });

  test('kayıt hatası → isError, saved null', () async {
    fake.createResult = const FirebaseFailure(FirestoreError.unavailable);
    await saveWith(container.read(adminEventFormViewModelProvider.notifier));
    final state = container.read(adminEventFormViewModelProvider);
    expect(state.isError, isTrue);
    expect(state.isSaving, isFalse);
    expect(state.saved, isNull);
  });

  test('kayıt sürerken ikinci save tek çağrı olur', () async {
    final notifier = container.read(adminEventFormViewModelProvider.notifier);
    final first = saveWith(notifier);
    expect(container.read(adminEventFormViewModelProvider).isSaving, isTrue);
    final second = saveWith(notifier);
    await Future.wait([first, second]);
    expect(fake.createdItems, hasLength(1));
  });

  test('clearError yalnızca verilen alanın hatasını kaldırır', () async {
    final notifier = container.read(adminEventFormViewModelProvider.notifier);
    await notifier.save(
      name: '',
      description: '',
      date: null,
      hour: null,
      minute: null,
      location: '',
      place: '',
    );
    notifier.clearError(AdminEventField.name);
    final errors = container.read(adminEventFormViewModelProvider).errors;
    expect(errors.containsKey(AdminEventField.name), isFalse);
    expect(errors[AdminEventField.date], FormFieldError.required);
    expect(errors[AdminEventField.time], FormFieldError.required);
  });

  group('görseller', () {
    const draftOwner = ImageOwner.event('etkinlik-taslak');
    final draftPath = draftOwner.pathFor(
      FakeImageUploadRepository.defaultFileName,
    );

    AdminEventFormViewModel notifier() =>
        container.read(adminEventFormViewModelProvider.notifier);

    AdminEventFormState state() =>
        container.read(adminEventFormViewModelProvider);

    test('startNew draftId ayırır, ikinci çağrı değiştirmez', () {
      notifier().startNew();
      expect(state().draftId, 'etkinlik-taslak');
      expect(fake.newIdCount, 1);

      fake.nextId = 'baska';
      notifier().startNew();
      expect(state().draftId, 'etkinlik-taslak');
      expect(fake.newIdCount, 1);
    });

    test(
      'addImages sahibi ImageOwner.event(draftId) ile yükler, images sonuna '
      'ekler ve kayıt yazmaz',
      () async {
        await notifier().load('e1');
        picker.images = [
          samplePng(name: 'a.png'),
          sampleJpeg(name: 'b.jpg'),
        ];

        final summary = await notifier().addImages();

        expect(summary, const ImageBatchSummary(done: 2, failed: 0));
        expect(upload.calls.map((call) => call.owner), [
          const ImageOwner.event('e1'),
          const ImageOwner.event('e1'),
        ]);
        final path = const ImageOwner.event(
          'e1',
        ).pathFor(FakeImageUploadRepository.defaultFileName);
        expect(state().images, [
          ..._original.images,
          EventImageModel(path: path),
          EventImageModel(path: path),
        ]);
        expect(
          state().uploads.map((entry) => entry.status),
          everyElement(ImageBatchStatus.done),
        );
        expect(state().isUploading, isFalse);
        expect(fake.savedItems, isEmpty);
        expect(fake.createdItems, isEmpty);
      },
    );

    test('ikinci dosyada yükleme hatası → özet (2, 1), satır failed', () async {
      notifier().startNew();
      picker.images = [
        samplePng(name: 'a.png'),
        samplePng(name: 'b.png'),
        samplePng(name: 'c.png'),
      ];
      final first = Completer<StorageResult<String>>();
      upload.pending = first;

      final future = notifier().addImages();
      await _until(() => upload.calls.length == 1);
      expect(state().isUploading, isTrue);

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
      expect(state().images, hasLength(2));
    });

    test('12 dosya → 10 yükleme ve truncated', () async {
      notifier().startNew();
      picker.images = [
        for (var i = 0; i < 12; i++) samplePng(name: 'g$i.png'),
      ];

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
      expect(state().images, hasLength(Limits.imageBatchMaxCount));
    });

    test('updateImage alanları yazar, boş metin null olur', () async {
      await notifier().load('e1');

      notifier().updateImage(0, title: '  Kapanış  ', description: '   ');

      expect(
        state().images.first,
        const EventImageModel(path: 'events/e1/a.jpg', title: 'Kapanış'),
      );
      expect(state().images[1], _original.images[1]);
    });

    test('removeImage görseli listeden çıkarır', () async {
      await notifier().load('e1');

      notifier().removeImage(0);

      expect(state().images, [_original.images[1]]);
    });

    test(
      'eklemede createdItems.single draftId ve images ile yazılır',
      () async {
        notifier().startNew();
        picker.images = [samplePng()];
        await notifier().addImages();
        notifier().updateImage(0, title: 'Sahne', description: '');

        await saveWith(notifier());

        expect(fake.savedItems, isEmpty);
        final sent = fake.createdItems.single;
        expect(sent.id, 'etkinlik-taslak');
        expect(sent.images, [EventImageModel(path: draftPath, title: 'Sahne')]);
        expect(state().saved, sent);
      },
    );

    test(
      'düzenlemede savedItems.single.images formdaki görsellerdir',
      () async {
        await notifier().load('e1');
        notifier()
          ..removeImage(0)
          ..updateImage(0, title: 'Tören', description: 'Ödül töreni');

        await saveWith(notifier());

        expect(fake.createdItems, isEmpty);
        expect(fake.savedItems.single.images, const [
          EventImageModel(
            path: 'events/e1/b.jpg',
            title: 'Tören',
            description: 'Ödül töreni',
          ),
        ]);
      },
    );
  });
}
