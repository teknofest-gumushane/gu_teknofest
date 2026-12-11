import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../fakes/fake_app_clock.dart';

JoinApplicationModel _sample({
  String id = '',
  String? about,
  bool kvkkAccepted = true,
  String? kvkkVersion = 'taslak',
}) => JoinApplicationModel(
  id: id,
  firstName: 'Örnek',
  lastName: 'Başvuran',
  classYear: '2. sınıf',
  department: 'Bilgisayar Mühendisliği',
  email: 'ornek@example.com',
  phone: '+905321234567',
  about: about,
  kvkkAccepted: kvkkAccepted,
  kvkkVersion: kvkkVersion,
);

void main() {
  late FakeFirebaseFirestore db;
  late FirebaseFirestoreService firestore;
  late FirebaseAuthService adminAuth;
  late FirebaseAuthService guestAuth;

  setUp(() {
    db = FakeFirebaseFirestore();
    firestore = FirebaseFirestoreService(db);
    adminAuth = FirebaseAuthService(
      MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'admin-1', email: 'yonetici@example.com'),
      ),
    );
    guestAuth = FirebaseAuthService(MockFirebaseAuth());
  });

  Future<void> seedApplication(
    String id, {
    DateTime? createdAt,
    bool deleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) => db.collection(FirestoreCollections.applications).doc(id).set({
    FirestoreFields.firstName: 'Örnek',
    FirestoreFields.lastName: 'Başvuran',
    FirestoreFields.classYear: '2. sınıf',
    FirestoreFields.department: 'Bilgisayar Mühendisliği',
    FirestoreFields.email: 'ornek@example.com',
    FirestoreFields.phone: '+905321234567',
    FirestoreFields.kvkkAccepted: true,
    FirestoreFields.kvkkVersion: 'taslak',
    FirestoreFields.isDeleted: deleted,
    if (createdAt != null)
      FirestoreFields.createdAt: Timestamp.fromDate(createdAt),
    if (deletedAt != null)
      FirestoreFields.deletedAt: Timestamp.fromDate(deletedAt),
    FirestoreFields.deletedBy: ?deletedBy,
  });

  group('FirebaseJoinApplicationRepository', () {
    test(
      'submitApplication oturumsuz yazar, gelen id yok sayılır, about null '
      'yükte yer almaz ve KVKK alanları saklanır',
      () async {
        final repo = FirebaseJoinApplicationRepository(firestore, guestAuth);

        final result = await repo.submitApplication(_sample(id: 'x'));

        final saved = result.dataOrNull!;
        expect(saved.id, isNotEmpty);
        expect(saved.id, isNot('x'));

        final snap = await db
            .collection(FirestoreCollections.applications)
            .doc(saved.id)
            .get();
        final data = snap.data()!;
        expect(data[FirestoreFields.firstName], 'Örnek');
        expect(data[FirestoreFields.email], 'ornek@example.com');
        expect(data[FirestoreFields.phone], '+905321234567');
        expect(data[FirestoreFields.kvkkAccepted], isTrue);
        expect(data[FirestoreFields.kvkkVersion], 'taslak');
        expect(data[FirestoreFields.isDeleted], isFalse);
        expect(data[FirestoreFields.createdAt], isNotNull);
        expect(data[FirestoreFields.updatedAt], isNotNull);
        expect(data[FirestoreFields.deletedAt], isNull);
        expect(data[FirestoreFields.deletedBy], isNull);
        expect(data.containsKey(FirestoreFields.createdBy), isFalse);
        expect(data.containsKey(FirestoreFields.about), isFalse);
      },
    );

    test(
      'fetchApplications silinmişleri süzer ve en yeni önce döner',
      () async {
        await seedApplication('a-null');
        await seedApplication('a-eski', createdAt: DateTime.utc(2026, 10, 2));
        await seedApplication('a-yeni', createdAt: DateTime.utc(2026, 10, 8));
        await seedApplication(
          'a-silinmis',
          createdAt: DateTime.utc(2026, 10, 9),
          deleted: true,
        );
        final repo = FirebaseJoinApplicationRepository(firestore, adminAuth);

        final result = await repo.fetchApplications();

        expect(result.dataOrNull!.map((a) => a.id), [
          'a-yeni',
          'a-eski',
          'a-null',
        ]);
      },
    );

    test(
      'fetchDeletedApplications yalnızca silinmişleri deletedAt azalan verir '
      've MockJoinApplicationRepository ile aynı sırayı üretir',
      () async {
        final t1 = DateTime.utc(2026, 10, 2, 10);
        final t2 = DateTime.utc(2026, 10, 2, 12);
        final clock = FakeAppClock(t1);
        final mockRepo = MockJoinApplicationRepository(
          MockDataSource((_) async => '[]'),
          clock: clock,
        );
        final first = (await mockRepo.submitApplication(_sample())).dataOrNull!;
        final second = (await mockRepo.submitApplication(_sample()))
            .dataOrNull!;
        await mockRepo.softDeleteApplication(first.id);
        clock.advance(t2.difference(t1));
        await mockRepo.softDeleteApplication(second.id);
        final mockDeleted =
            (await mockRepo.fetchDeletedApplications()).dataOrNull!;

        await seedApplication('live', createdAt: t1);
        await seedApplication(
          first.id,
          createdAt: t1,
          deleted: true,
          deletedAt: t1,
          deletedBy: MockCollection.mockAdminId,
        );
        await seedApplication(
          second.id,
          createdAt: t1,
          deleted: true,
          deletedAt: t2,
          deletedBy: MockCollection.mockAdminId,
        );
        final firebaseRepo = FirebaseJoinApplicationRepository(
          firestore,
          adminAuth,
        );
        final firebaseDeleted =
            (await firebaseRepo.fetchDeletedApplications()).dataOrNull!;

        expect(
          firebaseDeleted.map((a) => a.id).toList(),
          mockDeleted.map((a) => a.id).toList(),
        );
        expect(firebaseDeleted.map((a) => a.id), [second.id, first.id]);
      },
    );

    test(
      'softDeleteApplication ve restoreApplication alanları günceller, '
      'oturumsuzda unauthenticated ve geçersiz kimlikte invalidArgument döner',
      () async {
        await seedApplication('a1', createdAt: DateTime.utc(2026, 10, 2));
        final adminRepo = FirebaseJoinApplicationRepository(
          firestore,
          adminAuth,
        );
        final guestRepo = FirebaseJoinApplicationRepository(
          firestore,
          guestAuth,
        );

        expect(
          (await guestRepo.softDeleteApplication('a1')).errorOrNull,
          FirestoreError.unauthenticated,
        );
        expect(
          (await guestRepo.restoreApplication('a1')).errorOrNull,
          FirestoreError.unauthenticated,
        );
        expect(
          (await adminRepo.softDeleteApplication('a/b')).errorOrNull,
          FirestoreError.invalidArgument,
        );
        expect(
          (await adminRepo.restoreApplication('a/b')).errorOrNull,
          FirestoreError.invalidArgument,
        );

        expect((await adminRepo.softDeleteApplication('a1')).isSuccess, isTrue);
        final deletedSnap = await db
            .collection(FirestoreCollections.applications)
            .doc('a1')
            .get();
        expect(deletedSnap.data()![FirestoreFields.isDeleted], isTrue);
        expect(deletedSnap.data()![FirestoreFields.deletedBy], 'admin-1');
        expect(deletedSnap.data()![FirestoreFields.deletedAt], isNotNull);
        expect((await adminRepo.fetchApplications()).dataOrNull, isEmpty);

        expect((await adminRepo.restoreApplication('a1')).isSuccess, isTrue);
        final restoredSnap = await db
            .collection(FirestoreCollections.applications)
            .doc('a1')
            .get();
        expect(restoredSnap.data()![FirestoreFields.isDeleted], isFalse);
        expect(restoredSnap.data()![FirestoreFields.deletedAt], isNull);
        expect(restoredSnap.data()![FirestoreFields.deletedBy], isNull);
        expect(
          (await adminRepo.fetchApplications()).dataOrNull!.map((a) => a.id),
          ['a1'],
        );
      },
    );
  });
}
