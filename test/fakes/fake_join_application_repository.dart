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

  /// Bir sonraki [fetchApplications] çağrısının döneceği sonuç.
  FirestoreResult<List<JoinApplicationModel>> fetchResult =
      const FirebaseSuccess([]);

  /// Verilirse bir sonraki [fetchApplications] çağrısı bu tamamlayıcıyı bekler
  /// ve ardından temizlenir.
  Completer<FirestoreResult<List<JoinApplicationModel>>>? pendingFetch;

  /// [fetchApplications] çağrı sayısı.
  int fetchCount = 0;

  /// Bir sonraki [fetchDeletedApplications] çağrısının döneceği sonuç.
  FirestoreResult<List<JoinApplicationModel>> deletedResult =
      const FirebaseSuccess([]);

  /// [fetchDeletedApplications] çağrı sayısı.
  int fetchDeletedCount = 0;

  /// Bir sonraki [softDeleteApplication] çağrısının döneceği sonuç.
  FirestoreResult<void> softDeleteResult = const FirebaseSuccess(null);

  /// Verilirse bir sonraki [softDeleteApplication] çağrısı bu tamamlayıcıyı
  /// bekler ve ardından temizlenir.
  Completer<FirestoreResult<void>>? pendingSoftDelete;

  /// Bir sonraki [restoreApplication] çağrısının döneceği sonuç.
  FirestoreResult<void> restoreResult = const FirebaseSuccess(null);

  /// Verilirse bir sonraki [restoreApplication] çağrısı bu tamamlayıcıyı
  /// bekler ve ardından temizlenir.
  Completer<FirestoreResult<void>>? pendingRestore;

  /// [softDeleteApplication] ile silinen kimlikler.
  final List<String> softDeletedIds = [];

  /// [restoreApplication] ile geri alınan kimlikler.
  final List<String> restoredIds = [];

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
  Future<FirestoreResult<List<JoinApplicationModel>>>
  fetchApplications() async {
    fetchCount++;
    final completer = pendingFetch;
    if (completer != null) {
      pendingFetch = null;
      return completer.future;
    }
    return fetchResult;
  }

  @override
  Future<FirestoreResult<List<JoinApplicationModel>>>
  fetchDeletedApplications() async {
    fetchDeletedCount++;
    return deletedResult;
  }

  @override
  Future<FirestoreResult<void>> softDeleteApplication(String id) async {
    softDeletedIds.add(id);
    final completer = pendingSoftDelete;
    if (completer != null) {
      pendingSoftDelete = null;
      return completer.future;
    }
    return softDeleteResult;
  }

  @override
  Future<FirestoreResult<void>> restoreApplication(String id) async {
    restoredIds.add(id);
    final completer = pendingRestore;
    if (completer != null) {
      pendingRestore = null;
      return completer.future;
    }
    return restoreResult;
  }
}
