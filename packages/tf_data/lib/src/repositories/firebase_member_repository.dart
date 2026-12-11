import 'package:tf_data/src/constants/firestore_collections.dart';
import 'package:tf_data/src/constants/firestore_fields.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/core/firestore_error.dart';
import 'package:tf_data/src/models/member_model.dart';
import 'package:tf_data/src/repositories/firestore_payloads.dart';
import 'package:tf_data/src/repositories/member_repository.dart';
import 'package:tf_data/src/repositories/mock_member_repository.dart';
import 'package:tf_data/src/repositories/query_x.dart';
import 'package:tf_data/src/repositories/repository_helpers.dart';
import 'package:tf_data/src/services/auth_service.dart';
import 'package:tf_data/src/services/firestore_service.dart';

/// [MemberRepository]'nin Firestore uygulaması (`members`).
final class FirebaseMemberRepository implements MemberRepository {
  /// Verilen [FirestoreService] ve [AuthService] ile repository oluşturur.
  FirebaseMemberRepository(this._firestore, this._auth);

  static const Set<String> _clearableFields = {
    FirestoreFields.imagePath,
    FirestoreFields.description,
  };

  final FirestoreService _firestore;
  final AuthService _auth;

  @override
  Future<FirestoreResult<List<MemberModel>>> fetchMembers({
    bool includeInactive = false,
  }) async {
    var query = _firestore
        .collection(FirestoreCollections.members)
        .notDeleted();
    if (!includeInactive) {
      query = query.where(FirestoreFields.isActive, isEqualTo: true);
    }
    final parsed = RepositoryHelpers.parseAll(
      await _firestore.getList(query),
      (doc) => MemberModel.fromJson(doc.data, id: doc.id),
    );
    return switch (parsed) {
      FirebaseSuccess(:final data) => FirebaseSuccess(
        data..sort(MockMemberRepository.compare),
      ),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }

  @override
  Future<FirestoreResult<List<MemberModel>>> fetchDeletedMembers() async {
    final query = _firestore
        .collection(FirestoreCollections.members)
        .where(FirestoreFields.isDeleted, isEqualTo: true);
    final parsed = RepositoryHelpers.parseAll(
      await _firestore.getList(query),
      (doc) => MemberModel.fromJson(doc.data, id: doc.id),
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
  Future<FirestoreResult<MemberModel>> saveMember(MemberModel item) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (item.id.isEmpty) {
      final id = _firestore.newId(FirestoreCollections.members);
      final ref = _firestore.doc(FirestoreCollections.members, id);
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
    if (RepositoryHelpers.rejectInvalidIds<MemberModel>({'id': item.id})
        case final rejected?) {
      return rejected;
    }
    final ref = _firestore.doc(FirestoreCollections.members, item.id);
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
  String newMemberId() => _firestore.newId(FirestoreCollections.members);

  @override
  Future<FirestoreResult<MemberModel>> createMember(MemberModel item) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<MemberModel>({'id': item.id})
        case final rejected?) {
      return rejected;
    }
    final ref = _firestore.doc(FirestoreCollections.members, item.id);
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
  Future<FirestoreResult<void>> softDeleteMember(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<void>({'id': id})
        case final rejected?) {
      return rejected;
    }
    return _firestore.softDelete(
      _firestore.doc(FirestoreCollections.members, id),
      actorId: uid,
    );
  }

  @override
  Future<FirestoreResult<void>> restoreMember(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<void>({'id': id})
        case final rejected?) {
      return rejected;
    }
    return _firestore.restore(
      _firestore.doc(FirestoreCollections.members, id),
    );
  }
}
