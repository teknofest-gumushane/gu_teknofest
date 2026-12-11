import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/constants/app_constants.dart';
import 'package:gu_teknofest/core/constants/app_durations.dart';
import 'package:gu_teknofest/core/env/app_environment.dart';
import 'package:gu_teknofest/product/image/image_file_picker.dart';
import 'package:tf_data/tf_data.dart';

/// Servis ve repository kayıtları (GetIt). Hangi uygulamanın kaydedileceğine
/// burada karar verilir; ekran ve view model kodu bunu bilmez.
abstract final class ProjectDependency {
  /// Kayıtları kurar. [mockAssetLoader] testlerde sahte veri dosyalarını
  /// vermek içindir; verilmezse `assets/mock` okunur. [backend],
  /// `AppEnvironment.hasBackend` `true` olan ortamlarda zorunludur.
  static Future<void> setup({
    AppEnv? env,
    MockAssetLoader? mockAssetLoader,
    AppClock clock = const SystemAppClock(),
    FirebaseBackend? backend,
  }) async {
    final resolved = env ?? AppEnvironment.current;
    final useFirebase = AppEnvironment.hasBackend(resolved);
    if (useFirebase && backend == null) {
      throw StateError(
        'ENV=${resolved.define} için FirebaseBackend zorunludur; '
        'FirebaseBootstrap.initialize sonucu setup(backend:) ile verilmeli.',
      );
    }
    final source = MockDataSource(
      mockAssetLoader ?? _loadMockAsset,
      latency: mockAssetLoader == null
          ? AppDurations.mockLatency
          : Duration.zero,
    );
    GetIt.I
      ..registerSingleton<AppClock>(clock)
      ..registerSingleton<LoginThrottle>(LoginThrottle(clock))
      ..registerSingleton<ImageFilePicker>(ImagePickerFilePicker());

    if (useFirebase && backend != null) {
      GetIt.I
        ..registerSingleton<ImageUrlRepository>(
          FirebaseImageUrlRepository(backend.storage),
        )
        ..registerSingleton<ImageUploadRepository>(
          FirebaseImageUploadRepository(backend.storage, clock: clock),
        )
        ..registerSingleton<ClubInfoRepository>(
          FirebaseClubInfoRepository(backend.firestore),
        )
        ..registerSingleton<ProjectRepository>(
          FirebaseProjectRepository(backend.firestore, backend.auth),
        )
        ..registerSingleton<EventRepository>(
          FirebaseEventRepository(backend.firestore, backend.auth),
        )
        ..registerSingleton<MemberRepository>(
          FirebaseMemberRepository(backend.firestore, backend.auth),
        )
        ..registerSingleton<GalleryRepository>(
          FirebaseGalleryRepository(backend.firestore, backend.auth),
        )
        ..registerSingleton<JoinApplicationRepository>(
          FirebaseJoinApplicationRepository(backend.firestore, backend.auth),
        )
        ..registerSingleton<AuthRepository>(
          FirebaseAuthRepository(backend.auth, backend.firestore),
        );
    } else {
      GetIt.I
        ..registerSingleton<ImageUrlRepository>(const MockImageUrlRepository())
        ..registerSingleton<ImageUploadRepository>(
          MockImageUploadRepository(
            clock: clock,
            latency: mockAssetLoader == null
                ? AppDurations.mockLatency
                : Duration.zero,
          ),
        )
        ..registerSingleton<ClubInfoRepository>(
          MockClubInfoRepository(source, clock: clock),
        )
        ..registerSingleton<ProjectRepository>(
          MockProjectRepository(source, clock: clock),
        )
        ..registerSingleton<EventRepository>(
          MockEventRepository(source, clock: clock),
        )
        ..registerSingleton<MemberRepository>(
          MockMemberRepository(source, clock: clock),
        )
        ..registerSingleton<GalleryRepository>(
          MockGalleryRepository(source, clock: clock),
        )
        ..registerSingleton<JoinApplicationRepository>(
          MockJoinApplicationRepository(source, clock: clock),
        )
        ..registerSingleton<AuthRepository>(
          MockAuthRepository(
            source,
            asset: resolved == AppEnv.mock
                ? MockAuthRepository.defaultAsset
                : null,
          ),
        );
    }
  }

  /// Tüm kayıtları siler (testler arasında).
  static Future<void> reset() => GetIt.I.reset();

  static Future<String> _loadMockAsset(String name) => rootBundle.loadString(
    '${AppConstants.mockAssetDir}/$name${AppConstants.mockAssetExtension}',
  );
}
