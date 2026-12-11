import 'package:tf_data/src/constants/firestore_collections.dart';
import 'package:tf_data/src/constants/firestore_fields.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/core/firestore_error.dart';
import 'package:tf_data/src/models/project_model.dart';
import 'package:tf_data/src/repositories/firestore_payloads.dart';
import 'package:tf_data/src/repositories/mock_project_repository.dart';
import 'package:tf_data/src/repositories/project_repository.dart';
import 'package:tf_data/src/repositories/query_x.dart';
import 'package:tf_data/src/repositories/repository_helpers.dart';
import 'package:tf_data/src/services/auth_service.dart';
import 'package:tf_data/src/services/firestore_service.dart';

/// [ProjectRepository]'nin Firestore uygulaması (`projects`).
final class FirebaseProjectRepository implements ProjectRepository {
  /// Verilen [FirestoreService] ve [AuthService] ile repository oluşturur.
  FirebaseProjectRepository(this._firestore, this._auth);

  static const Set<String> _clearableFields = {FirestoreFields.imagePath};

  final FirestoreService _firestore;
  final AuthService _auth;

  @override
  Future<FirestoreResult<List<ProjectModel>>> fetchProjects() async {
    final query = _firestore
        .collection(FirestoreCollections.projects)
        .notDeleted();
    final parsed = RepositoryHelpers.parseAll(
      await _firestore.getList(query),
      (doc) => ProjectModel.fromJson(doc.data, id: doc.id),
    );
    return switch (parsed) {
      FirebaseSuccess(:final data) => FirebaseSuccess(
        data..sort(MockProjectRepository.compare),
      ),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }

  @override
  Future<FirestoreResult<List<ProjectModel>>> fetchDeletedProjects() async {
    final query = _firestore
        .collection(FirestoreCollections.projects)
        .where(FirestoreFields.isDeleted, isEqualTo: true);
    final parsed = RepositoryHelpers.parseAll(
      await _firestore.getList(query),
      (doc) => ProjectModel.fromJson(doc.data, id: doc.id),
    );
    return switch (parsed) {
      FirebaseSuccess(:final data) => FirebaseSuccess(
        data..sort(RepositoryHelpers.compareDeletedAtDesc),
      ),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }

  @override
  Future<FirestoreResult<ProjectModel>> saveProject(ProjectModel item) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (item.id.isEmpty) {
      final id = _firestore.newId(FirestoreCollections.projects);
      final ref = _firestore.doc(FirestoreCollections.projects, id);
      final result = await _firestore.set(
        ref,
        FirestorePayloads.create(item.toJson(), createdBy: uid),
      );
      return switch (result) {
        FirebaseSuccess() => FirebaseSuccess(
          item.copyWith(id: id, createdBy: uid),
        ),
        FirebaseFailure(:final error, :final message, :final detail) =>
          FirebaseFailure(error, message: message, detail: detail),
      };
    }
    if (RepositoryHelpers.rejectInvalidIds<ProjectModel>({'id': item.id})
        case final rejected?) {
      return rejected;
    }
    final ref = _firestore.doc(FirestoreCollections.projects, item.id);
    final result = await _firestore.update(
      ref,
      FirestorePayloads.update(item.toJson(), clearable: _clearableFields),
    );
    return switch (result) {
      FirebaseSuccess() => FirebaseSuccess(item),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }

  @override
  String newProjectId() => _firestore.newId(FirestoreCollections.projects);

  @override
  Future<FirestoreResult<ProjectModel>> createProject(ProjectModel item) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<ProjectModel>({'id': item.id})
        case final rejected?) {
      return rejected;
    }
    final ref = _firestore.doc(FirestoreCollections.projects, item.id);
    final result = await _firestore.set(
      ref,
      FirestorePayloads.create(item.toJson(), createdBy: uid),
    );
    return switch (result) {
      FirebaseSuccess() => FirebaseSuccess(item.copyWith(createdBy: uid)),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }

  @override
  Future<FirestoreResult<void>> softDeleteProject(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<void>({'id': id})
        case final rejected?) {
      return rejected;
    }
    return _firestore.softDelete(
      _firestore.doc(FirestoreCollections.projects, id),
      actorId: uid,
    );
  }

  @override
  Future<FirestoreResult<void>> restoreProject(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<void>({'id': id})
        case final rejected?) {
      return rejected;
    }
    return _firestore.restore(
      _firestore.doc(FirestoreCollections.projects, id),
    );
  }
}
