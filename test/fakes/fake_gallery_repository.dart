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

  /// Verilirse bir sonraki [fetchDeletedGalleryItems] çağrısı bu tamamlayıcıyı
  /// bekler ve ardından temizlenir.
  Completer<FirestoreResult<List<GalleryItemModel>>>? deletedPending;

  /// [fetchDeletedGalleryItems] çağrı sayısı.
  int fetchDeletedCount = 0;

  /// Bir sonraki [saveGalleryItem] çağrısının döneceği sonuç; `null` ise
  /// kaydedilen öğeyi başarıyla döner.
  FirestoreResult<GalleryItemModel>? saveResult;

  /// Verilirse bir sonraki [saveGalleryItem] çağrısı bu tamamlayıcıyı bekler
  /// ve ardından temizlenir.
  Completer<FirestoreResult<GalleryItemModel>>? savePending;

  /// [saveGalleryItem] ile gönderilen tüm galeri kayıtları.
  final List<GalleryItemModel> savedItems = [];

  /// [newGalleryItemId] çağrılarının döneceği kimlik.
  String nextId = 'gorsel-taslak';

  /// [newGalleryItemId] çağrı sayısı.
  int newIdCount = 0;

  /// Bir sonraki [createGalleryItem] çağrısının döneceği sonuç; `null` ise gelen öğeyi
  /// başarıyla döner.
  FirestoreResult<GalleryItemModel>? createResult;

  /// Verilirse bir sonraki [createGalleryItem] çağrısı bu tamamlayıcıyı bekler ve
  /// ardından temizlenir.
  Completer<FirestoreResult<GalleryItemModel>>? createPending;

  /// [createGalleryItem] ile gönderilen tüm kayıtlar.
  final List<GalleryItemModel> createdItems = [];

  /// Bir sonraki [softDeleteGalleryItem] çağrısının döneceği sonuç.
  FirestoreResult<void> softDeleteResult = const FirebaseSuccess(null);

  /// Verilirse bir sonraki [softDeleteGalleryItem] çağrısı bu tamamlayıcıyı
  /// bekler ve ardından temizlenir.
  Completer<FirestoreResult<void>>? softDeletePending;

  /// Bir sonraki [restoreGalleryItem] çağrısının döneceği sonuç.
  FirestoreResult<void> restoreResult = const FirebaseSuccess(null);

  /// Verilirse bir sonraki [restoreGalleryItem] çağrısı bu tamamlayıcıyı
  /// bekler ve ardından temizlenir.
  Completer<FirestoreResult<void>>? restorePending;

  /// [softDeleteGalleryItem] ile silinen kimlikler.
  final List<String> softDeletedIds = [];

  /// [restoreGalleryItem] ile geri alınan kimlikler.
  final List<String> restoredIds = [];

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
    final completer = deletedPending;
    if (completer != null) {
      deletedPending = null;
      return completer.future;
    }
    return deletedResult;
  }

  @override
  Future<FirestoreResult<GalleryItemModel>> saveGalleryItem(
    GalleryItemModel item,
  ) async {
    savedItems.add(item);
    final completer = savePending;
    if (completer != null) {
      savePending = null;
      return completer.future;
    }
    final custom = saveResult;
    if (custom != null) return custom;
    return FirebaseSuccess(item);
  }

  @override
  String newGalleryItemId() {
    newIdCount++;
    return nextId;
  }

  @override
  Future<FirestoreResult<GalleryItemModel>> createGalleryItem(
    GalleryItemModel item,
  ) async {
    createdItems.add(item);
    final completer = createPending;
    if (completer != null) {
      createPending = null;
      return completer.future;
    }
    final custom = createResult;
    if (custom != null) return custom;
    return FirebaseSuccess(item);
  }

  @override
  Future<FirestoreResult<void>> softDeleteGalleryItem(String id) async {
    softDeletedIds.add(id);
    final completer = softDeletePending;
    if (completer != null) {
      softDeletePending = null;
      return completer.future;
    }
    return softDeleteResult;
  }

  @override
  Future<FirestoreResult<void>> restoreGalleryItem(String id) async {
    restoredIds.add(id);
    final completer = restorePending;
    if (completer != null) {
      restorePending = null;
      return completer.future;
    }
    return restoreResult;
  }
}
