import 'dart:async';

import 'package:tf_data/tf_data.dart';

/// [GalleryRepository] için el yazımı test fake'i.
final class FakeGalleryRepository implements GalleryRepository {
  /// [result] döndürecek fake oluşturur.
  FakeGalleryRepository(this.result);

  /// Bir sonraki [fetchGallery] çağrısının döneceği sonuç.
  FirestoreResult<List<GalleryItemModel>> result;

  /// Verilirse bir sonraki [fetchGallery] çağrısı bu tamamlayıcıyı bekler ve
  /// ardından temizlenir (okuma sürerkenki durumu denemek için).
  Completer<FirestoreResult<List<GalleryItemModel>>>? pending;

  /// [fetchGallery] çağrı sayısı.
  int fetchCount = 0;

  /// Bir sonraki [fetchDeletedGalleryItems] çağrısının döneceği sonuç.
  FirestoreResult<List<GalleryItemModel>> deletedResult = const FirebaseSuccess(
    [],
  );

  /// [fetchDeletedGalleryItems] çağrı sayısı.
  int fetchDeletedCount = 0;

  @override
  Future<FirestoreResult<List<GalleryItemModel>>> fetchGallery() async {
    fetchCount++;
    final completer = pending;
    if (completer != null) {
      pending = null;
      return completer.future;
    }
    return result;
  }

  @override
  Future<FirestoreResult<List<GalleryItemModel>>>
  fetchDeletedGalleryItems() async {
    fetchDeletedCount++;
    return deletedResult;
  }

  @override
  Future<FirestoreResult<GalleryItemModel>> saveGalleryItem(
    GalleryItemModel item,
  ) => throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> softDeleteGalleryItem(String id) =>
      throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> restoreGalleryItem(String id) =>
      throw UnimplementedError();
}
