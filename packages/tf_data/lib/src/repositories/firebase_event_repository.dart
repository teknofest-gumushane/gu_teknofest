import 'package:tf_data/src/constants/firestore_collections.dart';
import 'package:tf_data/src/constants/firestore_fields.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/core/firestore_error.dart';
import 'package:tf_data/src/models/event_model.dart';
import 'package:tf_data/src/repositories/event_repository.dart';
import 'package:tf_data/src/repositories/firestore_payloads.dart';
import 'package:tf_data/src/repositories/mock_event_repository.dart';
import 'package:tf_data/src/repositories/query_x.dart';
import 'package:tf_data/src/repositories/repository_helpers.dart';
import 'package:tf_data/src/services/auth_service.dart';
import 'package:tf_data/src/services/firestore_service.dart';

/// [EventRepository]'nin Firestore uygulaması (`events`).
final class FirebaseEventRepository implements EventRepository {
  /// Verilen [FirestoreService] ve [AuthService] ile repository oluşturur.
  FirebaseEventRepository(this._firestore, this._auth);

  final FirestoreService _firestore;
  final AuthService _auth;

  @override
  Future<FirestoreResult<List<EventModel>>> fetchEvents() async {
    final query = _firestore
        .collection(FirestoreCollections.events)
        .notDeleted();
    final parsed = RepositoryHelpers.parseAll(
      await _firestore.getList(query),
      (doc) => EventModel.fromJson(doc.data, id: doc.id),
    );
    return switch (parsed) {
      FirebaseSuccess(:final data) => FirebaseSuccess(
        data..sort(MockEventRepository.compare),
      ),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }

  @override
  Future<FirestoreResult<List<EventModel>>> fetchDeletedEvents() async {
    final query = _firestore
        .collection(FirestoreCollections.events)
        .where(FirestoreFields.isDeleted, isEqualTo: true);
    final parsed = RepositoryHelpers.parseAll(
      await _firestore.getList(query),
      (doc) => EventModel.fromJson(doc.data, id: doc.id),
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
  Future<FirestoreResult<EventModel>> saveEvent(EventModel item) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (item.id.isEmpty) {
      final id = _firestore.newId(FirestoreCollections.events);
      final ref = _firestore.doc(FirestoreCollections.events, id);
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
    if (RepositoryHelpers.rejectInvalidIds<EventModel>({'id': item.id})
        case final rejected?) {
      return rejected;
    }
    final ref = _firestore.doc(FirestoreCollections.events, item.id);
    final result = await _firestore.update(
      ref,
      FirestorePayloads.update(item.toJson()),
    );
    return switch (result) {
      FirebaseSuccess() => FirebaseSuccess(item),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }

  @override
  String newEventId() => _firestore.newId(FirestoreCollections.events);

  @override
  Future<FirestoreResult<EventModel>> createEvent(EventModel item) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<EventModel>({'id': item.id})
        case final rejected?) {
      return rejected;
    }
    final ref = _firestore.doc(FirestoreCollections.events, item.id);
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
  Future<FirestoreResult<void>> softDeleteEvent(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<void>({'id': id})
        case final rejected?) {
      return rejected;
    }
    return _firestore.softDelete(
      _firestore.doc(FirestoreCollections.events, id),
      actorId: uid,
    );
  }

  @override
  Future<FirestoreResult<void>> restoreEvent(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const FirebaseFailure(FirestoreError.unauthenticated);
    }
    if (RepositoryHelpers.rejectInvalidIds<void>({'id': id})
        case final rejected?) {
      return rejected;
    }
    return _firestore.restore(
      _firestore.doc(FirestoreCollections.events, id),
    );
  }
}
