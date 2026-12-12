import 'package:tf_data/src/constants/firestore_collections.dart';
import 'package:tf_data/src/constants/firestore_fields.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/core/firestore_error.dart';
import 'package:tf_data/src/models/club_info_model.dart';
import 'package:tf_data/src/repositories/club_info_repository.dart';
import 'package:tf_data/src/repositories/firestore_payloads.dart';
import 'package:tf_data/src/repositories/repository_helpers.dart';
import 'package:tf_data/src/services/firestore_service.dart';

/// [ClubInfoRepository]'nin Firestore uygulaması (`clubInfo/main`).
final class FirebaseClubInfoRepository implements ClubInfoRepository {
  /// Verilen [FirestoreService] ile repository oluşturur.
  FirebaseClubInfoRepository(this._firestore);

  static const Set<String> _clearableFields = {
    FirestoreFields.logoPath,
    FirestoreFields.contactEmail,
    FirestoreFields.instagramUrl,
    FirestoreFields.whatsappUrl,
    FirestoreFields.youtubeUrl,
    FirestoreFields.linkedinUrl,
    FirestoreFields.nsosyalUrl,
  };

  final FirestoreService _firestore;

  @override
  Future<FirestoreResult<ClubInfoModel>> fetchClubInfo() async {
    final ref = _firestore.doc(
      FirestoreCollections.clubInfo,
      FirestoreCollections.clubInfoDoc,
    );
    final result = await _firestore.getDoc(ref);
    return switch (result) {
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
      FirebaseSuccess(data: null) => FirebaseFailure(
        FirestoreError.notFound,
        message: '${ref.path}: bulunamadı',
      ),
      FirebaseSuccess(:final data?) => RepositoryHelpers.parse(
        data,
        (doc) => ClubInfoModel.fromJson(doc.data),
      ),
    };
  }

  @override
  Future<FirestoreResult<ClubInfoModel>> saveClubInfo(
    ClubInfoModel info,
  ) async {
    final ref = _firestore.doc(
      FirestoreCollections.clubInfo,
      FirestoreCollections.clubInfoDoc,
    );
    final payload = {
      ...FirestorePayloads.update(info.toJson(), clearable: _clearableFields),
      FirestoreFields.updatedAt: _firestore.serverTimestamp(),
    };
    final result = await _firestore.set(ref, payload, merge: true);
    return switch (result) {
      FirebaseSuccess() => FirebaseSuccess(info),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }
}
