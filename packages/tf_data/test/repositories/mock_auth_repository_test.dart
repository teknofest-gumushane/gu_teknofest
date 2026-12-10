import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

const List<Map<String, Object>> _sampleAccounts = [
  {
    'uid': 'admin-1',
    'email': 'yonetici@ornek.test',
    'password': 'sifre-yonetici-test',
    'isAdmin': true,
  },
  {
    'uid': 'user-1',
    'email': 'uye@ornek.test',
    'password': 'sifre-uye-test',
    'isAdmin': false,
  },
];

void main() {
  MockDataSource sourceWith(String raw) => MockDataSource((_) async => raw);

  group('MockAuthRepository', () {
    test('watchSession ilk olarak null yayınlar; doğru girişte oturum '
        '(büyük harf ve boşluklu e-posta ile de) yayınlanır', () async {
      final repo = MockAuthRepository(sourceWith(jsonEncode(_sampleAccounts)));
      final emissions = <AdminSession?>[];
      final sub = repo.watchSession().listen(emissions.add);
      addTearDown(sub.cancel);

      await Future<void>.delayed(Duration.zero);
      expect(emissions, [null]);

      final result = await repo.signIn(
        email: '  YONETICI@ORNEK.TEST  ',
        password: 'sifre-yonetici-test',
      );

      await Future<void>.delayed(Duration.zero);

      const expected = AdminSession(
        uid: 'admin-1',
        email: 'yonetici@ornek.test',
        isAdmin: true,
      );
      expect(result, isA<FirebaseSuccess<AdminSession, AuthError>>());
      expect(result.dataOrNull, expected);
      expect(emissions, [null, expected]);
    });

    test('yanlış şifre veya bilinmeyen e-posta invalidCredentials döner ve '
        'akışı değiştirmez', () async {
      final repo = MockAuthRepository(sourceWith(jsonEncode(_sampleAccounts)));
      final emissions = <AdminSession?>[];
      final sub = repo.watchSession().listen(emissions.add);
      addTearDown(sub.cancel);

      await Future<void>.delayed(Duration.zero);

      final wrongPass = await repo.signIn(
        email: 'yonetici@ornek.test',
        password: 'yanlis',
      );
      final unknownUser = await repo.signIn(
        email: 'yok@ornek.test',
        password: 'sifre-yonetici-test',
      );
      await Future<void>.delayed(Duration.zero);

      expect(wrongPass.errorOrNull, AuthError.invalidCredentials);
      expect(unknownUser.errorOrNull, AuthError.invalidCredentials);
      expect(emissions, [null]);
    });

    test('isAdmin false olan hesap başarıyla döner', () async {
      final repo = MockAuthRepository(sourceWith(jsonEncode(_sampleAccounts)));

      final result = await repo.signIn(
        email: 'uye@ornek.test',
        password: 'sifre-uye-test',
      );

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.uid, 'user-1');
      expect(result.dataOrNull?.isAdmin, isFalse);
    });

    test('signOut oturumu kapatır ve akışa null yayınlar', () async {
      final repo = MockAuthRepository(sourceWith(jsonEncode(_sampleAccounts)));
      final emissions = <AdminSession?>[];
      final sub = repo.watchSession().listen(emissions.add);
      addTearDown(sub.cancel);

      await repo.signIn(
        email: 'yonetici@ornek.test',
        password: 'sifre-yonetici-test',
      );
      final signOutResult = await repo.signOut();
      await Future<void>.delayed(Duration.zero);

      expect(signOutResult.isSuccess, isTrue);
      expect(emissions.last, isNull);
    });

    test('asset null iken her giriş invalidCredentials döner', () async {
      final repo = MockAuthRepository(
        sourceWith(jsonEncode(_sampleAccounts)),
        asset: null,
      );

      final result = await repo.signIn(
        email: 'yonetici@ornek.test',
        password: 'sifre-yonetici-test',
      );

      expect(result.errorOrNull, AuthError.invalidCredentials);
    });

    test('bozuk dosya veya eksik alan AuthError.unknown döner', () async {
      final brokenJson = MockAuthRepository(sourceWith('{bozuk'));
      final missingField = MockAuthRepository(
        sourceWith(
          jsonEncode([
            {'uid': 'a', 'email': 'a@ornek.test'},
          ]),
        ),
      );

      final r1 = await brokenJson.signIn(email: 'a@ornek.test', password: 'x');
      final r2 = await missingField.signIn(
        email: 'a@ornek.test',
        password: 'x',
      );

      expect(r1.errorOrNull, AuthError.unknown);
      expect(r2.errorOrNull, AuthError.unknown);
    });
  });
}
