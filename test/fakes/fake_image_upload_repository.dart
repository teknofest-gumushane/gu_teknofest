import 'dart:async';
import 'dart:typed_data';

import 'package:tf_data/tf_data.dart';

/// [ImageUploadRepository] için el yazımı test fake'i.
final class FakeImageUploadRepository implements ImageUploadRepository {
  /// [result] verilmezse her yükleme sahibin klasöründe geçerli bir yol
  /// ([defaultFileName]) döner.
  FakeImageUploadRepository({this.result});

  /// Varsayılan sonucun dosya adı (`StoragePaths.newFileName` şemasında).
  static const String defaultFileName = '20261211T100000Z_0000000000000001.png';

  /// Bir sonraki [uploadImage] çağrısının döneceği sonuç; `null` ise
  /// `owner.pathFor(defaultFileName)` başarıyla döner.
  StorageResult<String>? result;

  /// Verilirse bir sonraki [uploadImage] çağrısı (ilerleme adımlarından
  /// sonra) bu tamamlayıcıyı bekler ve ardından temizlenir (yükleme
  /// sürerkenki durumu denemek için).
  Completer<StorageResult<String>>? pending;

  /// Her yüklemede `onProgress`'e sırayla verilen oranlar.
  List<double> progressSteps = const [];

  /// [uploadImage] çağrıları: sahip ve bayt uzunluğu, sırayla.
  final List<({ImageOwner owner, int length})> calls = [];

  @override
  Future<StorageResult<String>> uploadImage({
    required ImageOwner owner,
    required Uint8List bytes,
    void Function(double fraction)? onProgress,
  }) async {
    calls.add((owner: owner, length: bytes.length));
    if (onProgress != null) progressSteps.forEach(onProgress);
    final completer = pending;
    if (completer != null) {
      pending = null;
      return completer.future;
    }
    return result ?? FirebaseSuccess(owner.pathFor(defaultFileName));
  }
}
