import 'package:tf_data/src/constants/firestore_collections.dart';
import 'package:tf_data/src/constants/firestore_fields.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/core/firestore_error.dart';
import 'package:tf_data/src/models/join_application_model.dart';
import 'package:tf_data/src/repositories/firestore_payloads.dart';
import 'package:tf_data/src/repositories/join_application_repository.dart';
import 'package:tf_data/src/repositories/mock_join_application_repository.dart';
import 'package:tf_data/src/repositories/query_x.dart';
import 'package:tf_data/src/repositories/repository_helpers.dart';
import 'package:tf_data/src/services/auth_service.dart';
import 'package:tf_data/src/services/firestore_service.dart';

/// [JoinApplicationRepository]'nin Firestore uygulaması (`applications`, D-14).
///
/// Başvuru gönderimi oturumsuz ziyaretçiye açıktır; okuma, soft delete ve geri
/// alma yöneticilere aittir (D-10, D-39).
final class FirebaseJoinApplicationRepository
    implements JoinApplicationRepository {
  /// Verilen [FirestoreService] ve [AuthService] ile repository oluşturur.
  FirebaseJoinApplicationRepository(this._firestore, this._auth);

  final FirestoreService _firestore;
  final AuthService _auth;

  @override
  Future<FirestoreResult<JoinApplicationModel>> submitApplication(
    JoinApplicationModel application,
  ) async {
    final result = await _firestore.add(
      FirestoreCollections.applications,
      FirestorePayloads.create(application.toJson()),
    );
    return switch (result) {
      FirebaseSuccess(:final data) => FirebaseSuccess(
        application.copyWith(id: data),
      ),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }

  @override
  Future<FirestoreResult<List<JoinApplicationModel>>>
  fetchApplications() async {
    final query = _firestore
        .collection(FirestoreCollections.applications)
        .notDeleted();
    final parsed = RepositoryHelpers.parseAll(
      await _firestore.getList(query),
      (doc) => JoinApplicationModel.fromJson(doc.data, id: doc.id),
    );
    return switch (parsed) {
      FirebaseSuccess(:final data) => FirebaseSuccess(
        data..sort(MockJoinApplicationRepository.compare),
      ),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }

  @override
  Future<FirestoreResult<List<JoinApplicationModel>>>
  fetchDeletedApplications() async {
    final query = _firestore
        .collection(FirestoreCollections.applications)
        .where(FirestoreFields.isDeleted, isEqualTo: true);
    final parsed = RepositoryHelpers.parseAll(
      await _firestore.getList(query),
      (doc) => JoinApplicationModel.fromJson(doc.data, id: doc.id),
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
  Future<FirestoreResult<void>> softDeleteApplication(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<void>({'id': id})
        case final rejected?) {
      return rejected;
    }
    return _firestore.softDelete(
      _firestore.doc(FirestoreCollections.applications, id),
      actorId: uid,
    );
  }

  @override
  Future<FirestoreResult<void>> restoreApplication(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<void>({'id': id})
        case final rejected?) {
      return rejected;
    }
    return _firestore.restore(
      _firestore.doc(FirestoreCollections.applications, id),
    );
  }
}
