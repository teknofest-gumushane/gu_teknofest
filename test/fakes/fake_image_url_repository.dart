import 'dart:async';

import 'package:tf_data/tf_data.dart';

/// [ImageUrlRepository] için el yazımı test fake'i.
final class FakeImageUrlRepository implements ImageUrlRepository {
  /// [result] döndürecek fake oluşturur.
  FakeImageUrlRepository(this.result);

  /// Bir sonraki [resolveUrl] çağrısının döneceği sonuç.
  StorageResult<String?> result;

  /// Verilirse bir sonraki [resolveUrl] çağrısı bu tamamlayıcıyı bekler ve
  /// ardından temizlenir (çözümleme sürerkenki durumu denemek için).
  Completer<StorageResult<String?>>? pending;

  /// [resolveUrl] çağrı sayısı.
  int callCount = 0;

  /// İstenen yolların sırayla kaydı.
  final List<String> requestedPaths = [];

  @override
  Future<StorageResult<String?>> resolveUrl(String path) async {
    callCount++;
    requestedPaths.add(path);
    final completer = pending;
    if (completer != null) {
      pending = null;
      return completer.future;
    }
    return result;
  }
}
