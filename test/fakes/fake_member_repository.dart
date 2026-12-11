import 'dart:async';

import 'package:tf_data/tf_data.dart';

/// [MemberRepository] için el yazımı test fake'i.
final class FakeMemberRepository implements MemberRepository {
  /// [result] döndürecek fake oluşturur.
  FakeMemberRepository(this.result);

  /// Bir sonraki [fetchMembers] çağrısının döneceği sonuç.
  FirestoreResult<List<MemberModel>> result;

  /// Verilirse bir sonraki [fetchMembers] çağrısı bu tamamlayıcıyı bekler ve
  /// ardından temizlenir (okuma sürerkenki durumu denemek için).
  Completer<FirestoreResult<List<MemberModel>>>? pending;

  /// [fetchMembers] çağrı sayısı.
  int fetchCount = 0;

  /// Her [fetchMembers] çağrısında verilen `includeInactive` değerleri.
  final List<bool> includeInactiveCalls = [];

  /// Bir sonraki [fetchDeletedMembers] çağrısının döneceği sonuç.
  FirestoreResult<List<MemberModel>> deletedResult = const FirebaseSuccess([]);

  /// [fetchDeletedMembers] çağrı sayısı.
  int fetchDeletedCount = 0;

  /// Bir sonraki [saveMember] çağrısının döneceği sonuç; `null` ise
  /// kaydedilen öğe (boş kimliğe `uye-test` verilerek) başarıyla döner.
  FirestoreResult<MemberModel>? saveResult;

  /// [saveMember] ile kaydedilmek istenen öğeler (çağrı sırasıyla).
  final List<MemberModel> savedItems = [];

  /// [newMemberId] çağrılarının döneceği kimlik.
  String nextId = 'uye-taslak';

  /// [newMemberId] çağrı sayısı.
  int newIdCount = 0;

  /// Bir sonraki [createMember] çağrısının döneceği sonuç; `null` ise gelen
  /// öğeyi başarıyla döner.
  FirestoreResult<MemberModel>? createResult;

  /// [createMember] ile gönderilen tüm kayıtlar.
  final List<MemberModel> createdItems = [];

  /// [softDeleteMember] çağrılarının döneceği sonuç.
  FirestoreResult<void> softDeleteResult = const FirebaseSuccess(null);

  /// [restoreMember] çağrılarının döneceği sonuç.
  FirestoreResult<void> restoreResult = const FirebaseSuccess(null);

  /// [softDeleteMember] ile silinmek istenen kimlikler (çağrı sırasıyla).
  final List<String> softDeletedIds = [];

  /// [restoreMember] ile geri alınmak istenen kimlikler (çağrı sırasıyla).
  final List<String> restoredIds = [];

  @override
  Future<FirestoreResult<List<MemberModel>>> fetchMembers({
    bool includeInactive = false,
  }) async {
    fetchCount++;
    includeInactiveCalls.add(includeInactive);
    final completer = pending;
    if (completer != null) {
      pending = null;
      return completer.future;
    }
    return result;
  }

  @override
  Future<FirestoreResult<List<MemberModel>>> fetchDeletedMembers() async {
    fetchDeletedCount++;
    return deletedResult;
  }

  @override
  Future<FirestoreResult<MemberModel>> saveMember(MemberModel item) async {
    savedItems.add(item);
    return saveResult ??
        FirebaseSuccess(item.id.isEmpty ? item.copyWith(id: 'uye-test') : item);
  }

  @override
  String newMemberId() {
    newIdCount++;
    return nextId;
  }

  @override
  Future<FirestoreResult<MemberModel>> createMember(MemberModel item) async {
    createdItems.add(item);
    return createResult ?? FirebaseSuccess(item);
  }

  @override
  Future<FirestoreResult<void>> softDeleteMember(String id) async {
    softDeletedIds.add(id);
    return softDeleteResult;
  }

  @override
  Future<FirestoreResult<void>> restoreMember(String id) async {
    restoredIds.add(id);
    return restoreResult;
  }
}
