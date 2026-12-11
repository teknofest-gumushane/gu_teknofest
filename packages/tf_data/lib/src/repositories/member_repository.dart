import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/models/member_model.dart';

/// Ekip üyeleri (`member` verisi). Silme soft delete'tir (D-10).
abstract interface class MemberRepository {
  /// Silinmemiş üyeler, sıra numarasına göre; [includeInactive] verilmezse yalnızca aktifler.
  Future<FirestoreResult<List<MemberModel>>> fetchMembers({
    bool includeInactive = false,
  });

  /// Silinmiş üyeler (aktif / pasif ayrımı olmadan), en son silinen önce.
  Future<FirestoreResult<List<MemberModel>>> fetchDeletedMembers();

  /// Kimliği boşsa oluşturur, doluysa günceller; kaydedileni döner.
  /// Güncellenecek kayıt yoksa `FirestoreError.notFound`.
  Future<FirestoreResult<MemberModel>> saveMember(MemberModel item);

  /// Yeni üye için belge kimliği ayırır; hiçbir şey yazılmaz. Profil
  /// fotoğrafı kayıt oluşturulmadan önce bu kimliğin klasörüne yüklenir (D-46).
  String newMemberId();

  /// [item]'ı kendi kimliğiyle oluşturur (kimlik [newMemberId]'den gelir).
  /// Boş ya da geçersiz kimlik → `FirestoreError.invalidArgument`.
  Future<FirestoreResult<MemberModel>> createMember(MemberModel item);

  /// Kaydı silinmiş olarak işaretler.
  Future<FirestoreResult<void>> softDeleteMember(String id);

  /// Silinmiş kaydı geri alır.
  Future<FirestoreResult<void>> restoreMember(String id);
}
