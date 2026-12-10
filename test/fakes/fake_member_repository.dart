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
  Future<FirestoreResult<MemberModel>> saveMember(MemberModel item) =>
      throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> softDeleteMember(String id) =>
      throw UnimplementedError();

  @override
  Future<FirestoreResult<void>> restoreMember(String id) =>
      throw UnimplementedError();
}
