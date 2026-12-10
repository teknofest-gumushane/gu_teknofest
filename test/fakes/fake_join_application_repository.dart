import 'dart:async';

import 'package:tf_data/tf_data.dart';

/// [JoinApplicationRepository] için el yazımı test fake'i.
final class FakeJoinApplicationRepository implements JoinApplicationRepository {
  /// [result] döndürecek fake oluşturur. `null` verilirse gönderilen modeli
  /// `FirebaseSuccess` içinde geri döner.
  FakeJoinApplicationRepository([this.result]);

  /// Bir sonraki [submitApplication] çağrısının döneceği sonuç.
  FirestoreResult<JoinApplicationModel>? result;

  /// Verilirse bir sonraki [submitApplication] çağrısı bu tamamlayıcıyı bekler
  /// ve ardından temizlenir (gönderim sürerkenki durumu denemek için).
  Completer<FirestoreResult<JoinApplicationModel>>? pending;

  /// [submitApplication] çağrı sayısı.
  int submitCount = 0;

  /// Gönderilen son başvuru modeli.
  JoinApplicationModel? lastSubmitted;

  /// Bir sonraki [fetchDeletedApplications] çağrısının döneceği sonuç.
  FirestoreResult<List<JoinApplicationModel>> deletedResult =
      const FirebaseSuccess([]);

  /// [fetchDeletedApplications] çağrı sayısı.
  int fetchDeletedCount = 0;

  @override
  Future<FirestoreResult<JoinApplicationModel>> submitApplication(
    JoinApplicationModel application,
  ) async {
    submitCount++;
    lastSubmitted = application;
    final completer = pending;
    if (completer != null) {
      pending = null;
      return completer.future;
    }
    return result ?? FirebaseSuccess(application);
  }

  @override
  Future<FirestoreResult<List<JoinApplicationModel>>> fetchApplications() =>
      throw UnimplementedError();

  @override
  Future<FirestoreResult<List<JoinApplicationModel>>>
  fetchDeletedApplications() async {
    fetchDeletedCount++;
    return deletedResult;
  }

  @override
  Future<FirestoreResult<void>> softDeleteApplication(String id) =>
      throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> restoreApplication(String id) =>
      throw UnimplementedError();
}
