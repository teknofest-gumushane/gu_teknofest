import 'dart:async';

import 'package:tf_data/tf_data.dart';

/// [ProjectRepository] için el yazımı test fake'i.
final class FakeProjectRepository implements ProjectRepository {
  /// [result] döndürecek fake oluşturur.
  FakeProjectRepository(this.result);

  /// Bir sonraki [fetchProjects] çağrısının döneceği sonuç.
  FirestoreResult<List<ProjectModel>> result;

  /// Verilirse bir sonraki [fetchProjects] çağrısı bu tamamlayıcıyı bekler ve
  /// ardından temizlenir (okuma sürerkenki durumu denemek için).
  Completer<FirestoreResult<List<ProjectModel>>>? pending;

  /// [fetchProjects] çağrı sayısı.
  int fetchCount = 0;

  /// Bir sonraki [fetchDeletedProjects] çağrısının döneceği sonuç.
  FirestoreResult<List<ProjectModel>> deletedResult = const FirebaseSuccess([]);

  /// Verilirse bir sonraki [fetchDeletedProjects] çağrısı bu tamamlayıcıyı
  /// bekler ve ardından temizlenir.
  Completer<FirestoreResult<List<ProjectModel>>>? deletedPending;

  /// [fetchDeletedProjects] çağrı sayısı.
  int fetchDeletedCount = 0;

  /// Bir sonraki [saveProject] çağrısının döneceği sonuç; `null` ise kaydedilen
  /// öğeyi (boş kimliğe `'proje-test'` vererek) başarıyla döner.
  FirestoreResult<ProjectModel>? saveResult;

  /// Verilirse bir sonraki [saveProject] çağrısı bu tamamlayıcıyı bekler ve
  /// ardından temizlenir.
  Completer<FirestoreResult<ProjectModel>>? savePending;

  /// [saveProject] ile gönderilen tüm projeler.
  final List<ProjectModel> savedItems = [];

  /// Bir sonraki [softDeleteProject] çağrısının döneceği sonuç.
  FirestoreResult<void> softDeleteResult = const FirebaseSuccess(null);

  /// Verilirse bir sonraki [softDeleteProject] çağrısı bu tamamlayıcıyı bekler
  /// ve ardından temizlenir.
  Completer<FirestoreResult<void>>? softDeletePending;

  /// Bir sonraki [restoreProject] çağrısının döneceği sonuç.
  FirestoreResult<void> restoreResult = const FirebaseSuccess(null);

  /// Verilirse bir sonraki [restoreProject] çağrısı bu tamamlayıcıyı bekler ve
  /// ardından temizlenir.
  Completer<FirestoreResult<void>>? restorePending;

  /// [softDeleteProject] ile silinen kimlikler.
  final List<String> softDeletedIds = [];

  /// [restoreProject] ile geri alınan kimlikler.
  final List<String> restoredIds = [];

  @override
  Future<FirestoreResult<List<ProjectModel>>> fetchProjects() async {
    fetchCount++;
    final completer = pending;
    if (completer != null) {
      pending = null;
      return completer.future;
    }
    return result;
  }

  @override
  Future<FirestoreResult<List<ProjectModel>>> fetchDeletedProjects() async {
    fetchDeletedCount++;
    final completer = deletedPending;
    if (completer != null) {
      deletedPending = null;
      return completer.future;
    }
    return deletedResult;
  }

  @override
  Future<FirestoreResult<ProjectModel>> saveProject(ProjectModel item) async {
    savedItems.add(item);
    final completer = savePending;
    if (completer != null) {
      savePending = null;
      return completer.future;
    }
    final custom = saveResult;
    if (custom != null) return custom;
    final stored = item.id.isEmpty ? item.copyWith(id: 'proje-test') : item;
    return FirebaseSuccess(stored);
  }

  @override
  Future<FirestoreResult<void>> softDeleteProject(String id) async {
    softDeletedIds.add(id);
    final completer = softDeletePending;
    if (completer != null) {
      softDeletePending = null;
      return completer.future;
    }
    return softDeleteResult;
  }

  @override
  Future<FirestoreResult<void>> restoreProject(String id) async {
    restoredIds.add(id);
    final completer = restorePending;
    if (completer != null) {
      restorePending = null;
      return completer.future;
    }
    return restoreResult;
  }
}
