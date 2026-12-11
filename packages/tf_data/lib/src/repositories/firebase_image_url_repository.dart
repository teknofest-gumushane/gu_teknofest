import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/core/storage_error.dart';
import 'package:tf_data/src/repositories/image_url_repository.dart';
import 'package:tf_data/src/services/storage_service.dart';

/// [ImageUrlRepository]'nin Firebase Storage uygulaması (D-46).
///
/// Yol `StorageService.downloadUrl` ile çözülür. Yollar değişmediği için
/// (D-10) çözülen adres bellekte tutulur; dosyası olmayan yol
/// ([StorageError.notFound]) başarı + `null` döner ve renkli kutu gösterilir
/// (D-28). `null` sonuç belleğe alınmaz.
final class FirebaseImageUrlRepository implements ImageUrlRepository {
  /// [storage] üzerinden çözer.
  FirebaseImageUrlRepository(StorageService storage) : _storage = storage;

  final StorageService _storage;
  final Map<String, String> _cache = {};

  @override
  Future<StorageResult<String?>> resolveUrl(String path) async {
    if (path.trim().isEmpty) return const FirebaseSuccess(null);
    final cached = _cache[path];
    if (cached != null) return FirebaseSuccess(cached);

    final result = await _storage.downloadUrl(path);
    switch (result) {
      case FirebaseSuccess(:final data):
        _cache[path] = data;
        return FirebaseSuccess(data);
      case FirebaseFailure(error: StorageError.notFound):
        return const FirebaseSuccess(null);
      case FirebaseFailure(:final error, :final message, :final detail):
        return FirebaseFailure(error, message: message, detail: detail);
    }
  }
}
