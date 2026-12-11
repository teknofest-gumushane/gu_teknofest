import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/models/gallery_item_model.dart';

/// Galeri görselleri (`gallery` verisi). Silme soft delete'tir (D-10).
abstract interface class GalleryRepository {
  /// Silinmemiş galeri kayıtları, sıra numarasına göre.
  Future<FirestoreResult<List<GalleryItemModel>>> fetchGallery();

  /// Silinmiş galeri kayıtları, en son silinen önce.
  Future<FirestoreResult<List<GalleryItemModel>>> fetchDeletedGalleryItems();

  /// Kimliği boşsa oluşturur, doluysa günceller; kaydedileni döner.
  /// Güncellenecek kayıt yoksa `FirestoreError.notFound`.
  Future<FirestoreResult<GalleryItemModel>> saveGalleryItem(
    GalleryItemModel item,
  );

  /// Yeni galeri kaydı için belge kimliği ayırır; hiçbir şey yazılmaz. Görsel
  /// kayıt oluşturulmadan önce bu kimliğin klasörüne yüklenir (D-46).
  String newGalleryItemId();

  /// [item]'ı kendi kimliğiyle oluşturur (kimlik [newGalleryItemId]'den
  /// gelir). Boş ya da geçersiz kimlik → `FirestoreError.invalidArgument`.
  Future<FirestoreResult<GalleryItemModel>> createGalleryItem(
    GalleryItemModel item,
  );

  /// Kaydı silinmiş olarak işaretler.
  Future<FirestoreResult<void>> softDeleteGalleryItem(String id);

  /// Silinmiş kaydı geri alır.
  Future<FirestoreResult<void>> restoreGalleryItem(String id);
}
