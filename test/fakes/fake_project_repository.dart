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

  /// [fetchDeletedProjects] çağrı sayısı.
  int fetchDeletedCount = 0;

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
    return deletedResult;
  }

  @override
  Future<FirestoreResult<ProjectModel>> saveProject(ProjectModel item) =>
      throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> softDeleteProject(String id) =>
      throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> restoreProject(String id) =>
      throw UnimplementedError();
}
