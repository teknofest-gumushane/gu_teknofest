import 'dart:math';
import 'dart:typed_data';

import 'package:tf_data/src/core/app_clock.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/core/image_owner.dart';
import 'package:tf_data/src/repositories/image_upload_repository.dart';
import 'package:tf_data/src/services/storage_service.dart';

/// [ImageUploadRepository]'nin Firebase Storage uygulaması (D-46).
///
/// Her yükleme `StoragePaths.newFileName` ile yeni ad alır; aynı yola ikinci
/// kez yazılmaz ve dosya silinmez (D-10).
final class FirebaseImageUploadRepository implements ImageUploadRepository {
  /// [storage] üzerinden yükler. Ad damgası `clock`'tan, rastgele kısım
  /// [random]'dan gelir; verilmezse `Random.secure()`.
  FirebaseImageUploadRepository(
    StorageService storage, {
    this._clock = const SystemAppClock(),
    Random? random,
  }) : _storage = storage,
       _random = random ?? Random.secure();

  final StorageService _storage;
  final AppClock _clock;
  final Random _random;

  @override
  Future<StorageResult<String>> uploadImage({
    required ImageOwner owner,
    required Uint8List bytes,
    void Function(double fraction)? onProgress,
  }) async {
    final prepared = ImageUploadPolicy.prepare(
      owner: owner,
      bytes: bytes,
      clock: _clock,
      random: _random,
    );
    switch (prepared) {
      case FirebaseFailure(:final error, :final message):
        return FirebaseFailure(error, message: message);
      case FirebaseSuccess(:final data):
        return _storage.upload(
          path: data.path,
          bytes: bytes,
          contentType: data.contentType,
          onProgress: onProgress,
        );
    }
  }
}
