import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/repositories/image_url_repository.dart';

/// [ImageUrlRepository]'nin sahte veri uygulaması (`D-28`, `D-29`).
///
/// Arayüz fazında depolama yollarının arkasında gerçek dosya yoktur; her yol
/// için başarıyla `null` döner.
final class MockImageUrlRepository implements ImageUrlRepository {
  /// Sahte görsel adresi çözücüsü oluşturur.
  const MockImageUrlRepository();

  @override
  Future<StorageResult<String?>> resolveUrl(String path) async =>
      const FirebaseSuccess(null);
}
