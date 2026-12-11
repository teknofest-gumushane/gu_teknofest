import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../fakes/sdk_auth_stubs.dart';

/// `getDoc` çağrılarında her zaman hata dönen [FirestoreService] sarmalayıcısı.
final class _FailingGetDocFirestoreService implements FirestoreService {
  _FailingGetDocFirestoreService(this._delegate);

  final FirestoreService _delegate;

  @override
  DocumentReference<Json> doc(String collectionPath, String id) =>
      _delegate.doc(collectionPath, id);

  @override
  Future<FirestoreResult<FirestoreDoc?>> getDoc(
    DocumentReference<Json> ref,
  ) async => const FirebaseFailure(FirestoreError.unavailable);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('_FailingGetDocFirestoreService');
}

void main() {
  const adminEmail = 'yonetici@ornek.test';
  const userEmail = 'uye@ornek.test';
  const password = 'test-only-password';

  late FakeFirebaseFirestore db;
  late FirebaseFirestoreService firestore;

  setUp(() async {
    db = FakeFirebaseFirestore();
    firestore = FirebaseFirestoreService(db);
    await db.collection(FirestoreCollections.admins).doc('admin-1').set({
      'role': 'admin',
    });
  });

  group('FirebaseAuthRepository · watchSession', () {
    test(
      'oturum yokken null, yönetici girişinde isAdmin=true, çıkışta null',
      () async {
        final mockAuth = MockFirebaseAuth(
          mockUser: MockUser(uid: 'admin-1', email: adminEmail),
        );
        final authService = FirebaseAuthService(mockAuth);
        addTearDown(authService.dispose);
        final repo = FirebaseAuthRepository(authService, firestore);

        final emitted = <AdminSession?>[];
        final sub = repo.watchSession().listen(emitted.add);
        addTearDown(sub.cancel);

        await Future<void>.delayed(Duration.zero);
        await authService.signIn(email: adminEmail, password: password);
        await Future<void>.delayed(Duration.zero);
        await authService.signOut();
        await Future<void>.delayed(Duration.zero);

        expect(emitted, [
          null,
          const AdminSession(uid: 'admin-1', email: adminEmail, isAdmin: true),
          null,
        ]);
      },
    );

    test('admins belgesi olmayan kullanıcıda isAdmin=false yayınlar', () async {
      final mockAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'uye-1', email: userEmail),
      );
      final authService = FirebaseAuthService(mockAuth);
      addTearDown(authService.dispose);
      final repo = FirebaseAuthRepository(authService, firestore);

      final session = await repo.watchSession().first;

      expect(
        session,
        const AdminSession(uid: 'uye-1', email: userEmail, isAdmin: false),
      );
    });

    test('admins okuması başarısız olursa isAdmin=false yayınlar', () async {
      final mockAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'admin-1', email: adminEmail),
      );
      final authService = FirebaseAuthService(mockAuth);
      addTearDown(authService.dispose);
      final repo = FirebaseAuthRepository(
        authService,
        _FailingGetDocFirestoreService(firestore),
      );

      final session = await repo.watchSession().first;

      expect(
        session,
        const AdminSession(uid: 'admin-1', email: adminEmail, isAdmin: false),
      );
    });
  });

  group('FirebaseAuthRepository · signIn ve signOut', () {
    test('yönetici girişi isAdmin=true döner', () async {
      final mockAuth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'admin-1', email: adminEmail),
      );
      final authService = FirebaseAuthService(mockAuth);
      addTearDown(authService.dispose);
      final repo = FirebaseAuthRepository(authService, firestore);

      final result = await repo.signIn(email: adminEmail, password: password);

      expect(
        result.dataOrNull,
        const AdminSession(uid: 'admin-1', email: adminEmail, isAdmin: true),
      );
    });

    test(
      'yönetici olmayan kullanıcı girişi isAdmin=false döner ve oturum açık kalır',
      () async {
        final mockAuth = MockFirebaseAuth(
          mockUser: MockUser(uid: 'uye-1', email: userEmail),
        );
        final authService = FirebaseAuthService(mockAuth);
        addTearDown(authService.dispose);
        final repo = FirebaseAuthRepository(authService, firestore);

        final result = await repo.signIn(email: userEmail, password: password);

        expect(
          result.dataOrNull,
          const AdminSession(uid: 'uye-1', email: userEmail, isAdmin: false),
        );
        expect(authService.currentUser?.uid, 'uye-1');
      },
    );

    test('yanlış şifre AuthError.invalidCredentials döner', () async {
      final stubAuth = StubFirebaseAuth(
        error: authException('invalid-credential'),
      );
      final authService = FirebaseAuthService(stubAuth);
      addTearDown(authService.dispose);
      final repo = FirebaseAuthRepository(authService, firestore);

      final result = await repo.signIn(email: adminEmail, password: 'yanlis');

      expect(result.errorOrNull, AuthError.invalidCredentials);
    });

    test(
      'admins okuması başarısız olursa signIn isAdmin=false döner',
      () async {
        final mockAuth = MockFirebaseAuth(
          mockUser: MockUser(uid: 'admin-1', email: adminEmail),
        );
        final authService = FirebaseAuthService(mockAuth);
        addTearDown(authService.dispose);
        final repo = FirebaseAuthRepository(
          authService,
          _FailingGetDocFirestoreService(firestore),
        );

        final result = await repo.signIn(email: adminEmail, password: password);

        expect(
          result.dataOrNull,
          const AdminSession(uid: 'admin-1', email: adminEmail, isAdmin: false),
        );
      },
    );

    test('signOut başarılı olur ve oturumu kapatır', () async {
      final mockAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'admin-1', email: adminEmail),
      );
      final authService = FirebaseAuthService(mockAuth);
      addTearDown(authService.dispose);
      final repo = FirebaseAuthRepository(authService, firestore);

      final result = await repo.signOut();

      expect(result.isSuccess, isTrue);
      expect(authService.currentUser, isNull);
    });
  });
}
