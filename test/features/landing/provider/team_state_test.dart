import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/provider/team_state.dart';
import 'package:tf_data/tf_data.dart';

const _sampleMember = MemberModel(
  id: 'm1',
  name: 'Ayşe Demir',
  title: 'Kulüp Başkanı',
  displayOrder: 1,
);

void main() {
  group('TeamState', () {
    test('varsayılan değerler boş liste, yüklenmiyor, hata yok', () {
      const state = TeamState();

      expect(state.members, isEmpty);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
    });

    test('eşitlik tüm alanları karşılaştırır', () {
      const base = TeamState(members: [_sampleMember]);

      expect(base, const TeamState(members: [_sampleMember]));
      expect(base, isNot(const TeamState()));
      expect(base, isNot(base.copyWith(isFetching: true)));
      expect(base, isNot(base.copyWith(isError: true)));
    });

    test('copyWith her alanı tek tek günceller ve diğerlerini korur', () {
      const initial = TeamState();

      final fetching = initial.copyWith(isFetching: true);
      expect(fetching.isFetching, isTrue);
      expect(fetching.members, isEmpty);
      expect(fetching.isError, isFalse);

      final loaded = fetching.copyWith(
        members: const [_sampleMember],
        isFetching: false,
      );
      expect(loaded.members, const [_sampleMember]);
      expect(loaded.isFetching, isFalse);
      expect(loaded.isError, isFalse);

      final failed = loaded.copyWith(isError: true);
      expect(failed.members, const [_sampleMember]);
      expect(failed.isFetching, isFalse);
      expect(failed.isError, isTrue);

      expect(failed.copyWith(), failed);
    });
  });
}
