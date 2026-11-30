import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_state.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  const sampleInfo = ClubInfoModel(
    memberCount: 48,
    activeMemberCount: 21,
    projectCount: 3,
    isApplicationOpen: true,
  );
  const closedInfo = ClubInfoModel(
    memberCount: 10,
    activeMemberCount: 5,
    projectCount: 1,
  );

  group('ClubInfoState', () {
    test('varsayılan değerlerle oluşur ve isApplicationOpen null döner', () {
      const state = ClubInfoState();

      expect(state.info, isNull);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(state.isApplicationOpen, isNull);
    });

    test('copyWith her seferinde yalnızca verilen alanı değiştirir', () {
      const base = ClubInfoState(
        info: sampleInfo,
        isFetching: true,
        isError: true,
      );

      final withInfo = base.copyWith(info: closedInfo);
      expect(withInfo.info, closedInfo);
      expect(withInfo.isFetching, isTrue);
      expect(withInfo.isError, isTrue);

      final withFetching = base.copyWith(isFetching: false);
      expect(withFetching.info, sampleInfo);
      expect(withFetching.isFetching, isFalse);
      expect(withFetching.isError, isTrue);

      final withError = base.copyWith(isError: false);
      expect(withError.info, sampleInfo);
      expect(withError.isFetching, isTrue);
      expect(withError.isError, isFalse);

      expect(base.copyWith(), base);
    });

    test('props tüm alanları içerir', () {
      const a = ClubInfoState(info: sampleInfo, isFetching: true);
      const same = ClubInfoState(info: sampleInfo, isFetching: true);

      expect(a, same);
      expect(a, isNot(const ClubInfoState(info: closedInfo, isFetching: true)));
      expect(a, isNot(const ClubInfoState(info: sampleInfo)));
      expect(
        a,
        isNot(
          const ClubInfoState(
            info: sampleInfo,
            isFetching: true,
            isError: true,
          ),
        ),
      );
    });

    test('isApplicationOpen bilgi yoksa null, varsa modeldeki değerdir', () {
      expect(const ClubInfoState().isApplicationOpen, isNull);
      expect(const ClubInfoState(info: sampleInfo).isApplicationOpen, isTrue);
      expect(const ClubInfoState(info: closedInfo).isApplicationOpen, isFalse);
    });
  });
}
