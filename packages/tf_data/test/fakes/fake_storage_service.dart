import 'dart:typed_data';

import 'package:tf_data/tf_data.dart';

/// Bir `upload` çağrısının kaydı.
typedef FakeUploadCall = ({
  String path,
  Uint8List bytes,
  String contentType,
  Map<String, String> customMetadata,
});

/// El yazımı [StorageService] (mock kütüphanesi yok).
///
/// Sonuçlar alanlardan okunur, çağrılar sırayla kaydedilir; ağ yoktur.
final class FakeStorageService implements StorageService {
  /// `upload` sonucu; `null` ise başarı + verilen yol.
  StorageResult<String>? uploadResult;

  /// `downloadUrl` sonuçları, yola göre. Listede olmayan yol
  /// [StorageError.notFound] döner.
  final Map<String, StorageResult<String>> downloadUrlResults = {};

  /// `upload` sırasında `onProgress`'e sırayla verilen oranlar.
  List<double> progressSteps = const [];

  /// `upload` çağrıları, sırayla.
  final List<FakeUploadCall> uploads = [];

  /// `downloadUrl` çağrılarının yolları, sırayla.
  final List<String> downloadUrlCalls = [];

  @override
  Future<StorageResult<String>> upload({
    required String path,
    required Uint8List bytes,
    required String contentType,
    Map<String, String> customMetadata = const {},
    void Function(double fraction)? onProgress,
  }) async {
    uploads.add((
      path: path,
      bytes: bytes,
      contentType: contentType,
      customMetadata: customMetadata,
    ));
    if (onProgress != null) progressSteps.forEach(onProgress);
    return uploadResult ?? FirebaseSuccess(path);
  }

  @override
  Future<StorageResult<String>> downloadUrl(String path) async {
    downloadUrlCalls.add(path);
    return downloadUrlResults[path] ??
        const FirebaseFailure(StorageError.notFound);
  }

  @override
  Future<StorageResult<StorageFileInfo>> metadata(String path) async =>
      const FirebaseFailure(StorageError.notFound);
}
