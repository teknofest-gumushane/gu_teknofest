import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/core/env/app_environment.dart';
import 'package:gu_teknofest/product/image/image_file_picker.dart';
import 'package:tf_data/tf_data.dart';

import '../../fakes/fake_firebase_services.dart';

final class _Consumer with ProjectDependencyMixin {}

void main() {
  setUp(ProjectDependency.reset);
  tearDown(ProjectDependency.reset);

  Future<String> loader(String name) async => switch (name) {
    MockClubInfoRepository.asset => '{"memberCount": 7}',
    MockAuthRepository.defaultAsset => '[{"uid":"a1","email":"yonetici@ornek.test","password":"test-only","isAdmin":true}]',
    _ => '[]',
  };

  test(
    "setup tüm repository arayüzlerini ve oturum araçlarını kaydeder; mock'ta görsel sahte",
    () async {
      await ProjectDependency.setup(mockAssetLoader: loader);

      expect(GetIt.I.isRegistered<AppClock>(), isTrue);
      expect(GetIt.I.isRegistered<LoginThrottle>(), isTrue);
      expect(GetIt.I.isRegistered<AuthRepository>(), isTrue);
      expect(GetIt.I.isRegistered<ClubInfoRepository>(), isTrue);
      expect(GetIt.I.isRegistered<ProjectRepository>(), isTrue);
      expect(GetIt.I.isRegistered<EventRepository>(), isTrue);
      expect(GetIt.I.isRegistered<MemberRepository>(), isTrue);
      expect(GetIt.I.isRegistered<GalleryRepository>(), isTrue);
      expect(GetIt.I.isRegistered<JoinApplicationRepository>(), isTrue);
      expect(GetIt.I.isRegistered<ImageUrlRepository>(), isTrue);
      expect(GetIt.I.isRegistered<ImageUploadRepository>(), isTrue);
      expect(GetIt.I<ImageUrlRepository>(), isA<MockImageUrlRepository>());
      expect(
        GetIt.I<ImageUploadRepository>(),
        isA<MockImageUploadRepository>(),
      );
      expect(GetIt.I.isRegistered<ImageFilePicker>(), isTrue);
      expect(GetIt.I<ImageFilePicker>(), isA<ImagePickerFilePicker>());
    },
  );

  test('mixin kayıtlı repository ve kilit üzerinden çalışır', () async {
    await ProjectDependency.setup(mockAssetLoader: loader);

    final consumer = _Consumer();
    final info = await consumer.clubInfoRepository.fetchClubInfo();
    final imageUrl = await consumer.imageUrlRepository.resolveUrl('a/b.jpg');
    final signIn = await consumer.authRepository.signIn(
      email: 'yonetici@ornek.test',
      password: 'test-only',
    );

    expect(info.dataOrNull!.memberCount, 7);
    expect(imageUrl, isA<FirebaseSuccess<String?, StorageError>>());
    expect(imageUrl.dataOrNull, isNull);
    expect(consumer.imageUploadRepository, isA<MockImageUploadRepository>());
    expect(signIn, isA<FirebaseSuccess<AdminSession, AuthError>>());
    expect(consumer.loginThrottle.check('yonetici@ornek.test'), isNull);
  });

  test(
    'ENV=prod backend ile içerik, oturum, başvuru ve görsel Firebase',
    () async {
      final backend = FirebaseBackend(
        firestore: FakeFirestoreService(),
        auth: FakeAuthService(),
        storage: FakeStorageService(),
      );

      await ProjectDependency.setup(
        env: AppEnv.production,
        mockAssetLoader: loader,
        backend: backend,
      );

      expect(GetIt.I<ClubInfoRepository>(), isA<FirebaseClubInfoRepository>());
      expect(GetIt.I<ProjectRepository>(), isA<FirebaseProjectRepository>());
      expect(GetIt.I<EventRepository>(), isA<FirebaseEventRepository>());
      expect(GetIt.I<MemberRepository>(), isA<FirebaseMemberRepository>());
      expect(GetIt.I<GalleryRepository>(), isA<FirebaseGalleryRepository>());
      expect(GetIt.I<AuthRepository>(), isA<FirebaseAuthRepository>());
      expect(
        GetIt.I<JoinApplicationRepository>(),
        isA<FirebaseJoinApplicationRepository>(),
      );
      expect(GetIt.I<ImageUrlRepository>(), isA<FirebaseImageUrlRepository>());
      expect(
        GetIt.I<ImageUploadRepository>(),
        isA<FirebaseImageUploadRepository>(),
      );
      expect(GetIt.I<ImageFilePicker>(), isA<ImagePickerFilePicker>());
    },
  );

  test('ENV=prod backend verilmezse StateError fırlatır', () async {
    await expectLater(
      () => ProjectDependency.setup(
        env: AppEnv.production,
        mockAssetLoader: loader,
      ),
      throwsStateError,
    );
  });

  test(
    'ENV=emulator backend ile içerik, oturum, başvuru ve görsel Firebase',
    () async {
      final backend = FirebaseBackend(
        firestore: FakeFirestoreService(),
        auth: FakeAuthService(),
        storage: FakeStorageService(),
      );

      await ProjectDependency.setup(
        env: AppEnv.emulator,
        mockAssetLoader: loader,
        backend: backend,
      );

      expect(GetIt.I<ClubInfoRepository>(), isA<FirebaseClubInfoRepository>());
      expect(GetIt.I<ProjectRepository>(), isA<FirebaseProjectRepository>());
      expect(GetIt.I<EventRepository>(), isA<FirebaseEventRepository>());
      expect(GetIt.I<MemberRepository>(), isA<FirebaseMemberRepository>());
      expect(GetIt.I<GalleryRepository>(), isA<FirebaseGalleryRepository>());
      expect(GetIt.I<AuthRepository>(), isA<FirebaseAuthRepository>());
      expect(
        GetIt.I<JoinApplicationRepository>(),
        isA<FirebaseJoinApplicationRepository>(),
      );
      expect(GetIt.I<ImageUrlRepository>(), isA<FirebaseImageUrlRepository>());
      expect(
        GetIt.I<ImageUploadRepository>(),
        isA<FirebaseImageUploadRepository>(),
      );
    },
  );

  test('ENV=emulator backend verilmezse StateError fırlatır', () async {
    await expectLater(
      () => ProjectDependency.setup(
        env: AppEnv.emulator,
        mockAssetLoader: loader,
      ),
      throwsStateError,
    );
  });

  test('reset kayıtları siler', () async {
    await ProjectDependency.setup(mockAssetLoader: loader);
    await ProjectDependency.reset();

    expect(GetIt.I.isRegistered<ProjectRepository>(), isFalse);
    expect(GetIt.I.isRegistered<AuthRepository>(), isFalse);
    expect(GetIt.I.isRegistered<LoginThrottle>(), isFalse);
  });
}
