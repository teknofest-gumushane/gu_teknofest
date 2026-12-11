import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../fakes/fake_app_clock.dart';

void main() {
  final now = DateTime.utc(2026, 12, 11, 10);
  final eventTime = DateTime.utc(2027, 1, 15, 9);

  group('MockEventRepository newEventId / createEvent', () {
    late FakeAppClock clock;

    setUp(() => clock = FakeAppClock(now));

    MockEventRepository repositoryOf(List<Object?> items) =>
        MockEventRepository(
          MockDataSource(
            (name) async => name == MockEventRepository.asset
                ? jsonEncode(items)
                : throw StateError('dosya yok: $name'),
          ),
          clock: clock,
        );

    test('newEventId art arda farklı kimlik verir', () {
      final repository = repositoryOf([]);

      final first = repository.newEventId();
      final second = repository.newEventId();

      expect(first, isNotEmpty);
      expect(second, isNot(first));
    });

    test('createEvent kaydı ayrılan kimlikle oluşturur ve damgalar', () async {
      final repository = repositoryOf([]);
      final id = repository.newEventId();

      final created = await repository.createEvent(
        EventModel(
          id: id,
          name: 'Yeni',
          eventTime: eventTime,
          images: [EventImageModel(path: 'events/$id/a.png', title: 'Bir')],
        ),
      );
      final fetched = (await repository.fetchEvents()).dataOrNull!.single;

      expect(created.dataOrNull!.id, id);
      expect(fetched.id, id);
      expect(fetched.createdAt, now);
      expect(fetched.images.single.title, 'Bir');
    });

    test(
      'aynı kimlikle ikinci create alreadyExists; boş kimlik invalidArgument',
      () async {
        final repository = repositoryOf([]);
        final item = EventModel(
          id: repository.newEventId(),
          name: 'Yeni',
          eventTime: eventTime,
        );

        await repository.createEvent(item);

        expect(
          (await repository.createEvent(item)).errorOrNull,
          FirestoreError.alreadyExists,
        );
        expect(
          (await repository.createEvent(
            EventModel(name: 'Boş', eventTime: eventTime),
          )).errorOrNull,
          FirestoreError.invalidArgument,
        );
      },
    );

    test('save sonrası newEventId kaydedilen kimlikle çakışmaz', () async {
      final repository = repositoryOf([]);

      final saved = await repository.saveEvent(
        EventModel(name: 'Kaydedilen', eventTime: eventTime),
      );

      expect(repository.newEventId(), isNot(saved.dataOrNull!.id));
    });
  });

  group('FirebaseEventRepository newEventId / createEvent', () {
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

    test('newEventId belge yazmaz', () async {
      final repo = FirebaseEventRepository(firestore, adminAuth);

      final id = repo.newEventId();

      expect(id, isNotEmpty);
      final all = await db.collection(FirestoreCollections.events).get();
      expect(all.docs, isEmpty);
    });

    test(
      'createEvent belgeyi o kimlikle, createdBy ve isDeleted ile yazar',
      () async {
        final repo = FirebaseEventRepository(firestore, adminAuth);
        final id = repo.newEventId();

        final created = await repo.createEvent(
          EventModel(
            id: id,
            name: 'Yeni',
            eventTime: eventTime,
            images: [EventImageModel(path: 'events/$id/a.png', title: 'Bir')],
          ),
        );

        expect(created.dataOrNull!.id, id);
        expect(created.dataOrNull!.createdBy, 'admin-1');
        final snap = await db
            .collection(FirestoreCollections.events)
            .doc(id)
            .get();
        final data = snap.data()!;
        expect(data[FirestoreFields.createdBy], 'admin-1');
        expect(data[FirestoreFields.isDeleted], isFalse);
        expect(data[FirestoreFields.createdAt], isNotNull);
        expect(data[FirestoreFields.images], [
          {
            FirestoreFields.path: 'events/$id/a.png',
            FirestoreFields.title: 'Bir',
          },
        ]);
      },
    );

    test(
      'createEvent oturumsuz unauthenticated, geçersiz kimlik invalidArgument',
      () async {
        expect(
          (await FirebaseEventRepository(firestore, guestAuth).createEvent(
            EventModel(id: 'e1', name: 'Yeni', eventTime: eventTime),
          )).errorOrNull,
          FirestoreError.unauthenticated,
        );
        expect(
          (await FirebaseEventRepository(firestore, adminAuth).createEvent(
            EventModel(id: 'a/b', name: 'Yeni', eventTime: eventTime),
          )).errorOrNull,
          FirestoreError.invalidArgument,
        );
        final all = await db.collection(FirestoreCollections.events).get();
        expect(all.docs, isEmpty);
      },
    );
  });
}
