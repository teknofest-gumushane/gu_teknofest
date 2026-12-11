import 'dart:async';

import 'package:tf_data/tf_data.dart';

/// [EventRepository] için el yazımı test fake'i.
final class FakeEventRepository implements EventRepository {
  /// [result] döndürecek fake oluşturur.
  FakeEventRepository(this.result);

  /// Bir sonraki [fetchEvents] çağrısının döneceği sonuç.
  FirestoreResult<List<EventModel>> result;

  /// Verilirse bir sonraki [fetchEvents] çağrısı bu tamamlayıcıyı bekler ve
  /// ardından temizlenir (okuma sürerkenki durumu denemek için).
  Completer<FirestoreResult<List<EventModel>>>? pending;

  /// [fetchEvents] çağrı sayısı.
  int fetchCount = 0;

  /// Bir sonraki [fetchDeletedEvents] çağrısının döneceği sonuç.
  FirestoreResult<List<EventModel>> deletedResult = const FirebaseSuccess([]);

  /// [fetchDeletedEvents] çağrı sayısı.
  int fetchDeletedCount = 0;

  FirestoreResult<EventModel>? saveResult;
  final List<EventModel> savedItems = [];

  /// [newEventId] çağrılarının döneceği kimlik.
  String nextId = 'etkinlik-taslak';

  /// [newEventId] çağrı sayısı.
  int newIdCount = 0;

  /// Bir sonraki [createEvent] çağrısının döneceği sonuç; `null` ise gelen
  /// öğeyi başarıyla döner.
  FirestoreResult<EventModel>? createResult;

  /// [createEvent] ile gönderilen tüm kayıtlar.
  final List<EventModel> createdItems = [];
  FirestoreResult<void> softDeleteResult = const FirebaseSuccess(null);
  FirestoreResult<void> restoreResult = const FirebaseSuccess(null);
  final List<String> softDeletedIds = [];
  final List<String> restoredIds = [];

  @override
  Future<FirestoreResult<List<EventModel>>> fetchEvents() async {
    fetchCount++;
    final completer = pending;
    if (completer != null) {
      pending = null;
      return completer.future;
    }
    return result;
  }

  @override
  Future<FirestoreResult<List<EventModel>>> fetchDeletedEvents() async {
    fetchDeletedCount++;
    return deletedResult;
  }

  @override
  Future<FirestoreResult<EventModel>> saveEvent(EventModel item) async {
    savedItems.add(item);
    return saveResult ??
        FirebaseSuccess(
          item.id.isEmpty ? item.copyWith(id: 'etkinlik-test') : item,
        );
  }

  @override
  String newEventId() {
    newIdCount++;
    return nextId;
  }

  @override
  Future<FirestoreResult<EventModel>> createEvent(EventModel item) async {
    createdItems.add(item);
    return createResult ?? FirebaseSuccess(item);
  }

  @override
  Future<FirestoreResult<void>> softDeleteEvent(String id) async {
    softDeletedIds.add(id);
    return softDeleteResult;
  }

  @override
  Future<FirestoreResult<void>> restoreEvent(String id) async {
    restoredIds.add(id);
    return restoreResult;
  }
}
