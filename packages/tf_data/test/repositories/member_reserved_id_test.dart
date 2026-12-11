import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../fakes/fake_app_clock.dart';

void main() {
  final now = DateTime.utc(2026, 12, 12, 10);

  group('MockMemberRepository newMemberId / createMember', () {
    late FakeAppClock clock;

    setUp(() => clock = FakeAppClock(now));

    MockMemberRepository repositoryOf(List<Object?> items) =>
        MockMemberRepository(
          MockDataSource(
            (name) async => name == MockMemberRepository.asset
                ? jsonEncode(items)
                : throw StateError('dosya yok: $name'),
          ),
          clock: clock,
        );

    test('newMemberId art arda farklı kimlik verir', () {
      final repository = repositoryOf([]);

      final first = repository.newMemberId();
      final second = repository.newMemberId();

      expect(first, isNotEmpty);
      expect(second, isNot(first));
    });

    test('createMember kaydı ayrılan kimlikle oluşturur ve damgalar', () async {
      final repository = repositoryOf([]);
      final id = repository.newMemberId();

      final created = await repository.createMember(
        MemberModel(id: id, name: 'Yeni', imagePath: 'members/$id/a.png'),
      );
      final fetched = (await repository.fetchMembers()).dataOrNull!.single;

      expect(created.dataOrNull!.id, id);
      expect(fetched.id, id);
      expect(fetched.createdAt, now);
      expect(fetched.imagePath, 'members/$id/a.png');
    });

    test(
      'aynı kimlikle ikinci create alreadyExists; boş kimlik invalidArgument',
      () async {
        final repository = repositoryOf([]);
        final item = MemberModel(id: repository.newMemberId(), name: 'Yeni');

        await repository.createMember(item);

        expect(
          (await repository.createMember(item)).errorOrNull,
          FirestoreError.alreadyExists,
        );
        expect(
          (await repository.createMember(
            const MemberModel(name: 'Boş'),
          )).errorOrNull,
          FirestoreError.invalidArgument,
        );
      },
    );

    test('save sonrası newMemberId kaydedilen kimlikle çakışmaz', () async {
      final repository = repositoryOf([]);

      final saved = await repository.saveMember(
        const MemberModel(name: 'Kaydedilen'),
      );

      expect(repository.newMemberId(), isNot(saved.dataOrNull!.id));
    });
  });

  group('FirebaseMemberRepository newMemberId / createMember', () {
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
          mockUser: MockUser(uid: 'admin-1', email: 'admin@example.com'),
        ),
      );
      guestAuth = FirebaseAuthService(MockFirebaseAuth());
    });

    test('newMemberId belge yazmaz', () async {
      final repo = FirebaseMemberRepository(firestore, adminAuth);

      final id = repo.newMemberId();

      expect(id, isNotEmpty);
      final all = await db.collection(FirestoreCollections.members).get();
      expect(all.docs, isEmpty);
    });

    test(
      'createMember belgeyi o kimlikle, createdBy ve isDeleted ile yazar',
      () async {
        final repo = FirebaseMemberRepository(firestore, adminAuth);
        final id = repo.newMemberId();

        final created = await repo.createMember(
          MemberModel(id: id, name: 'Yeni', imagePath: 'members/$id/a.png'),
        );

        expect(created.dataOrNull!.id, id);
        expect(created.dataOrNull!.createdBy, 'admin-1');
        final snap = await db
            .collection(FirestoreCollections.members)
            .doc(id)
            .get();
        final data = snap.data()!;
        expect(data[FirestoreFields.createdBy], 'admin-1');
        expect(data[FirestoreFields.isDeleted], isFalse);
        expect(data[FirestoreFields.createdAt], isNotNull);
        expect(data[FirestoreFields.imagePath], 'members/$id/a.png');
      },
    );

    test(
      'createMember oturumsuz unauthenticated, geçersiz kimlik invalidArgument',
      () async {
        expect(
          (await FirebaseMemberRepository(
                firestore,
                guestAuth,
              ).createMember(const MemberModel(id: 'u1', name: 'Yeni')))
              .errorOrNull,
          FirestoreError.unauthenticated,
        );
        expect(
          (await FirebaseMemberRepository(
                firestore,
                adminAuth,
              ).createMember(const MemberModel(id: 'a/b', name: 'Yeni')))
              .errorOrNull,
          FirestoreError.invalidArgument,
        );
        final all = await db.collection(FirestoreCollections.members).get();
        expect(all.docs, isEmpty);
      },
    );
  });
}
