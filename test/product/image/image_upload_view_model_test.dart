import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:gu_teknofest/product/image/image_upload_state.dart';
import 'package:gu_teknofest/product/image/image_upload_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../fakes/fake_image_file_picker.dart';
import '../../fakes/fake_image_upload_repository.dart';

void main() {
  const owner = ImageOwner.project('proje-1');

  group('ImageUploadViewModel', () {
    late FakeImageFilePicker picker;
    late FakeImageUploadRepository repository;
    late ProviderContainer container;
    late List<ImageUploadState> states;

    setUp(() async {
      await ProjectDependency.reset();
      picker = FakeImageFilePicker(image: samplePng());
      repository = FakeImageUploadRepository();
      await registerFakeImageFilePicker(picker);
      GetIt.I.registerSingleton<ImageUploadRepository>(repository);
      container = ProviderContainer();
      states = [];
      final sub = container.listen(
        imageUploadViewModelProvider(owner),
        (_, next) => states.add(next),
      );
      addTearDown(sub.close);
    });

    tearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });

    ImageUploadViewModel notifier() =>
        container.read(imageUploadViewModelProvider(owner).notifier);

    ImageUploadState state() =>
        container.read(imageUploadViewModelProvider(owner));

    test('vazgeçme → null, yükleme çağrısı yok', () async {
      picker.image = null;

      final path = await notifier().pickAndUpload();

      expect(path, isNull);
      expect(picker.pickCount, 1);
      expect(repository.calls, isEmpty);
      expect(state(), const ImageUploadState());
    });

    test('başarı → yol, ilerleme sırası, sonunda progress 1', () async {
      repository.progressSteps = const [0.25, 0.5, 1];

      final path = await notifier().pickAndUpload();

      expect(path, isNotNull);
      expect(owner.owns(path!), isTrue);
      expect(repository.calls, hasLength(1));
      expect(repository.calls.single.owner, owner);
      expect(repository.calls.single.length, samplePng().bytes.length);
      expect(states.first.isPicking, isTrue);
      expect(
        states.where((s) => s.isUploading).map((s) => s.progress).toList(),
        [0, 0.25, 0.5, 1],
      );
      expect(state(), const ImageUploadState(progress: 1));
    });

    test('sizeLimit → tooLarge hatası, null döner', () async {
      repository.result = const FirebaseFailure(StorageError.sizeLimit);

      final path = await notifier().pickAndUpload();

      expect(path, isNull);
      expect(state().error, ImageUploadError.tooLarge);
      expect(state().isBusy, isFalse);
    });

    test('canceled → hata yok, null döner', () async {
      repository.result = const FirebaseFailure(StorageError.canceled);

      final path = await notifier().pickAndUpload();

      expect(path, isNull);
      expect(state().error, isNull);
      expect(state().isBusy, isFalse);
    });

    test('meşgulken ikinci çağrı yok sayılır', () async {
      final gate = Completer<void>();
      picker.pending = gate;

      final first = notifier().pickAndUpload();
      expect(state().isPicking, isTrue);

      final second = await notifier().pickAndUpload();
      expect(second, isNull);
      expect(picker.pickCount, 1);

      gate.complete();
      expect(await first, isNotNull);
      expect(repository.calls, hasLength(1));
    });

    test('clearError hatayı temizler', () async {
      repository.result = const FirebaseFailure(StorageError.unauthorized);
      await notifier().pickAndUpload();
      expect(state().error, ImageUploadError.unauthorized);

      notifier().clearError();

      expect(state().error, isNull);
    });
  });
}
