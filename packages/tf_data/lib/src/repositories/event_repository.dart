import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/models/event_model.dart';

/// Etkinlikler (`event` verisi). Silme soft delete'tir (D-10).
abstract interface class EventRepository {
  /// Silinmemiş etkinlikler, en yeni önce.
  Future<FirestoreResult<List<EventModel>>> fetchEvents();

  /// Silinmiş etkinlikler, en son silinen önce.
  Future<FirestoreResult<List<EventModel>>> fetchDeletedEvents();

  /// Kimliği boşsa oluşturur, doluysa günceller; kaydedileni döner.
  /// Güncellenecek kayıt yoksa `FirestoreError.notFound`.
  Future<FirestoreResult<EventModel>> saveEvent(EventModel item);

  /// Yeni etkinlik için belge kimliği ayırır; hiçbir şey yazılmaz. Görseller
  /// kayıt oluşturulmadan önce bu kimliğin klasörüne yüklenir (D-46).
  String newEventId();

  /// [item]'ı kendi kimliğiyle oluşturur (kimlik [newEventId]'den gelir).
  /// Boş ya da geçersiz kimlik → `FirestoreError.invalidArgument`.
  Future<FirestoreResult<EventModel>> createEvent(EventModel item);

  /// Kaydı silinmiş olarak işaretler.
  Future<FirestoreResult<void>> softDeleteEvent(String id);

  /// Silinmiş kaydı geri alır.
  Future<FirestoreResult<void>> restoreEvent(String id);
}
