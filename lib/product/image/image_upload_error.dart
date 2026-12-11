import 'package:tf_data/tf_data.dart';

/// Görsel yükleme alanının kullanıcıya gösterdiği hata türleri (D-46).
enum ImageUploadError {
  /// Dosya `Limits.imageMaxMegabytes` sınırında ya da üstünde.
  tooLarge,

  /// Dosya JPEG, PNG ya da WebP değil.
  invalidType,

  /// Seçilen dosya okunamadı (boş bayt).
  unreadable,

  /// Storage kuralları yüklemeyi reddetti.
  unauthorized,

  /// Diğer her hata (ağ, kota, zaman aşımı, bilinmeyen).
  failed;

  /// [StorageError]'ı alan hatasına çevirir.
  ///
  /// sizeLimit → [tooLarge], invalidType → [invalidType], noFile →
  /// [unreadable], unauthorized → [unauthorized], canceled → `null` (sessiz),
  /// diğerleri → [failed].
  static ImageUploadError? fromStorageError(StorageError error) =>
      switch (error) {
        StorageError.sizeLimit => tooLarge,
        StorageError.invalidType => invalidType,
        StorageError.noFile => unreadable,
        StorageError.unauthorized => unauthorized,
        StorageError.canceled => null,
        StorageError.notFound ||
        StorageError.quotaExceeded ||
        StorageError.retryLimitExceeded ||
        StorageError.unknown ||
        StorageError.timeout => failed,
      };
}
