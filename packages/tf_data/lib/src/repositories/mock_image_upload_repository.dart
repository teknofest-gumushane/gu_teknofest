import 'dart:math';
import 'dart:typed_data';

import 'package:tf_data/src/core/app_clock.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/core/image_owner.dart';
import 'package:tf_data/src/repositories/image_upload_repository.dart';

/// [ImageUploadRepository]'nin sahte veri uygulaması (D-46).
///
/// Firebase uygulamasıyla aynı denetimi ve aynı yol üretimini yapar ama
/// dosya yüklemez (ağ yok). Üretilen yol `MockImageUrlRepository` ile
/// `null`'a çözülür, yani renkli kutu gösterilir (D-28).
final class MockImageUploadRepository implements ImageUploadRepository {
  /// Sahte yükleyici. `latency` "yükleme" süresidir; [random] verilmezse
  /// `Random.secure()`.
  MockImageUploadRepository({
    this._clock = const SystemAppClock(),
    Random? random,
    this._latency = Duration.zero,
  }) : _random = random ?? Random.secure();

  final AppClock _clock;
  final Random _random;
  final Duration _latency;
  final List<String> _uploadedPaths = [];

  /// Başarıyla "yüklenen" yollar, sırayla.
  List<String> get uploadedPaths => List.unmodifiable(_uploadedPaths);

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
        onProgress?.call(0);
        await Future<void>.delayed(_latency);
        onProgress?.call(1);
        _uploadedPaths.add(data.path);
        return FirebaseSuccess(data.path);
    }
  }
}
