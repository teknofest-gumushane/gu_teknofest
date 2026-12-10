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
  Future<FirestoreResult<EventModel>> saveEvent(EventModel item) =>
      throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> softDeleteEvent(String id) =>
      throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> restoreEvent(String id) =>
      throw UnimplementedError();
}
