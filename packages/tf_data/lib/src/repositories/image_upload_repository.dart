import 'dart:math';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:tf_data/src/constants/limits.dart';
import 'package:tf_data/src/constants/storage_paths.dart';
import 'package:tf_data/src/core/app_clock.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/core/image_owner.dart';
import 'package:tf_data/src/core/storage_error.dart';
import 'package:tf_data/src/utils/image_content_type.dart';

/// İçerik görsellerini Storage'a yükler. Dosya silinmez, üzerine yazılmaz
/// (D-10).
// DI ve mock/Firebase ayrımı için arayüz sözleşmesi (D-46).
// ignore: one_member_abstracts
abstract interface class ImageUploadRepository {
  /// [bytes]'ı [owner] klasörüne yeni adla yükler; tam Storage yolunu döner.
  ///
  /// Tür baytların imzasından belirlenir; boş, tanınmayan tür ya da
  /// [Limits.imageMaxBytes] sınırında veya üstündeki dosya yüklemeden önce
  /// reddedilir ([ImageUploadPolicy.check]). [onProgress] `0.0–1.0` arası
  /// oranla çağrılır. İstisna fırlatmaz.
  Future<StorageResult<String>> uploadImage({
    required ImageOwner owner,
    required Uint8List bytes,
    void Function(double fraction)? onProgress,
  });
}

/// Yükleme öncesi istemci denetimi (iki uygulama ortak kullanır).
abstract final class ImageUploadPolicy {
  /// Başarıda içerik türü; değilse noFile / invalidType / sizeLimit.
  ///
  /// Sıra: boş → [StorageError.noFile]; imza tanınmıyor
  /// ([ImageContentType.detect] `null`) → [StorageError.invalidType];
  /// `bytes.length >= Limits.imageMaxBytes` → [StorageError.sizeLimit].
  static StorageResult<String> check(Uint8List bytes) {
    if (bytes.isEmpty) return const FirebaseFailure(StorageError.noFile);
    final contentType = ImageContentType.detect(bytes);
    if (contentType == null) {
      return const FirebaseFailure(StorageError.invalidType);
    }
    if (bytes.length >= Limits.imageMaxBytes) {
      return const FirebaseFailure(StorageError.sizeLimit);
    }
    return FirebaseSuccess(contentType);
  }

  /// [check] + yeni dosya adı + [owner] yolu; iki uygulamanın ortak adımı.
  ///
  /// Başarıda tam yol ve içerik türü döner. Geçersiz kimlik
  /// ([ImageOwner.pathFor] `ArgumentError`) [StorageError.unknown] olur;
  /// istisna dışarı çıkmaz.
  @internal
  static StorageResult<({String path, String contentType})> prepare({
    required ImageOwner owner,
    required Uint8List bytes,
    required AppClock clock,
    required Random random,
  }) {
    switch (check(bytes)) {
      case FirebaseFailure(:final error):
        return FirebaseFailure(error);
      case FirebaseSuccess(data: final contentType):
        final extension = StoragePaths.extensionByContentType[contentType];
        if (extension == null) {
          return const FirebaseFailure(StorageError.invalidType);
        }
        // `pathFor` geçersiz kimlikte ArgumentError fırlatır; dışarı çıkmaz.
        try {
          final fileName = StoragePaths.newFileName(clock, random, extension);
          return FirebaseSuccess((
            path: owner.pathFor(fileName),
            contentType: contentType,
          ));
        } on Object catch (error) {
          return FirebaseFailure(
            StorageError.unknown,
            message: error.toString(),
          );
        }
    }
  }
}
