// Test fixture constructors intentionally spell defaults for contract clarity.
// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_state.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_view_model.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_event_repository.dart';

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
  images: const [EventImageModel(path: 'events/e1.jpg')],
  createdAt: DateTime.utc(2026, 1, 1),
  createdBy: 'admin',
);

void main() {
  late FakeEventRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeEventRepository(FirebaseSuccess([_original]));
    GetIt.I.registerSingleton<EventRepository>(fake);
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
      expect(state.isLoading, isFalse);
      expect(state.isNotFound, isFalse);
      expect(state.isLoadError, isFalse);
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
    await container
        .read(adminEventFormViewModelProvider.notifier)
        .save(
          name: '  Yeni etkinlik  ',
          description: ' Açıklama ',
          date: DateTime(2026, 12, 1),
          hour: 18,
          minute: 30,
          location: ' Gümüşhane ',
          place: ' Salon ',
        );
    final sent = fake.savedItems.single;
    expect(sent.id, isEmpty);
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
    fake.saveResult = const FirebaseFailure(FirestoreError.unavailable);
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
    expect(fake.savedItems, hasLength(1));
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
}
