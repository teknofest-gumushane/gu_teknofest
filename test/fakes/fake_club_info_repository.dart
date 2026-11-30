import 'dart:async';

import 'package:tf_data/tf_data.dart';

/// [ClubInfoRepository] için el yazımı test fake'i.
final class FakeClubInfoRepository implements ClubInfoRepository {
  /// [result] döndürecek fake oluşturur.
  FakeClubInfoRepository(this.result);

  /// Bir sonraki [fetchClubInfo] çağrısının döneceği sonuç.
  FirestoreResult<ClubInfoModel> result;

  /// Verilirse bir sonraki [fetchClubInfo] çağrısı bu tamamlayıcıyı bekler ve
  /// ardından temizlenir (okuma sürerkenki durumu denemek için).
  Completer<FirestoreResult<ClubInfoModel>>? pending;

  /// [fetchClubInfo] çağrı sayısı.
  int fetchCount = 0;

  @override
  Future<FirestoreResult<ClubInfoModel>> fetchClubInfo() async {
    fetchCount++;
    final completer = pending;
    if (completer != null) {
      pending = null;
      return completer.future;
    }
    return result;
  }

  @override
  Future<FirestoreResult<ClubInfoModel>> saveClubInfo(ClubInfoModel info) =>
      throw UnimplementedError();
}
