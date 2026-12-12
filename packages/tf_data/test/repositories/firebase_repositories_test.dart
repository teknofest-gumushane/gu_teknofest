import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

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
        mockUser: MockUser(uid: 'admin-1', email: 'admin@example.com'),
      ),
    );
    guestAuth = FirebaseAuthService(MockFirebaseAuth());
  });

  group('FirebaseClubInfoRepository', () {
    test('belge yokken notFound döner', () async {
      final repo = FirebaseClubInfoRepository(firestore);

      final result = await repo.fetchClubInfo();

      expect(result.errorOrNull, FirestoreError.notFound);
    });

    test('bozuk alan parse hatası döner', () async {
      await db
          .collection(FirestoreCollections.clubInfo)
          .doc(FirestoreCollections.clubInfoDoc)
          .set({FirestoreFields.memberCount: 'çok'});
      final repo = FirebaseClubInfoRepository(firestore);

      final result = await repo.fetchClubInfo();

      expect(result.errorOrNull, FirestoreError.parse);
    });

    test(
      'saveClubInfo yazar, beş iletişim alanını saklar ve null ile temizler',
      () async {
        final repo = FirebaseClubInfoRepository(firestore);
        const initial = ClubInfoModel(
          logoPath: 'club/logo.png',
          memberCount: 60,
          activeMemberCount: 25,
          projectCount: 5,
          isApplicationOpen: true,
          contactEmail: 'iletisim@example.com',
          instagramUrl: 'https://instagram.com/ornek',
          whatsappUrl: 'https://chat.whatsapp.com/ornek',
          youtubeUrl: 'https://youtube.com/@ornek',
          linkedinUrl: 'https://linkedin.com/company/ornek',
          nsosyalUrl: 'https://nsosyal.com/ornek',
        );

        final saved = await repo.saveClubInfo(initial);
        expect(saved.dataOrNull, initial);

        final fetched = (await repo.fetchClubInfo()).dataOrNull!;
        expect(fetched.logoPath, 'club/logo.png');
        expect(fetched.memberCount, 60);
        expect(fetched.activeMemberCount, 25);
        expect(fetched.projectCount, 5);
        expect(fetched.isApplicationOpen, isTrue);
        expect(fetched.contactEmail, 'iletisim@example.com');
        expect(fetched.instagramUrl, 'https://instagram.com/ornek');
        expect(fetched.whatsappUrl, 'https://chat.whatsapp.com/ornek');
        expect(fetched.youtubeUrl, 'https://youtube.com/@ornek');
        expect(fetched.linkedinUrl, 'https://linkedin.com/company/ornek');
        expect(fetched.nsosyalUrl, 'https://nsosyal.com/ornek');
        expect(fetched.updatedAt, isNotNull);

        final cleared = fetched.copyWith(
          clearLogoPath: true,
          clearContactEmail: true,
          clearInstagramUrl: true,
          clearWhatsappUrl: true,
          clearYoutubeUrl: true,
          clearLinkedinUrl: true,
          clearNsosyalUrl: true,
        );
        expect((await repo.saveClubInfo(cleared)).isSuccess, isTrue);

        final afterClear = (await repo.fetchClubInfo()).dataOrNull!;
        expect(afterClear.logoPath, isNull);
        expect(afterClear.contactEmail, isNull);
        expect(afterClear.instagramUrl, isNull);
        expect(afterClear.whatsappUrl, isNull);
        expect(afterClear.youtubeUrl, isNull);
        expect(afterClear.linkedinUrl, isNull);
        expect(afterClear.nsosyalUrl, isNull);
      },
    );
  });

  group('FirebaseProjectRepository', () {
    Future<void> seedProject(
      String id, {
      required String name,
      int order = 0,
      String? imagePath,
      bool deleted = false,
      DateTime? deletedAt,
      String? createdBy,
      DateTime? createdAt,
    }) => db.collection(FirestoreCollections.projects).doc(id).set({
      FirestoreFields.name: name,
      FirestoreFields.description: 'Açıklama',
      FirestoreFields.imagePath: ?imagePath,
      FirestoreFields.tags: const ['Robotik'],
      FirestoreFields.status: ProjectStatus.active.name,
      FirestoreFields.displayOrder: order,
      FirestoreFields.isDeleted: deleted,
      if (deletedAt != null)
        FirestoreFields.deletedAt: Timestamp.fromDate(deletedAt),
      FirestoreFields.createdBy: ?createdBy,
      if (createdAt != null)
        FirestoreFields.createdAt: Timestamp.fromDate(createdAt),
    });

    test('silinmişleri süzer ve sıra + ada göre dizerek okur', () async {
      await seedProject('p3', name: 'Zeta', order: 2);
      await seedProject('p2', name: 'Beta', order: 1);
      await seedProject('p1', name: 'Alfa', order: 1);
      await seedProject('p4', name: 'Silinmiş', deleted: true);
      final repo = FirebaseProjectRepository(firestore, adminAuth);

      final result = await repo.fetchProjects();

      expect(result.dataOrNull!.map((p) => p.id), ['p1', 'p2', 'p3']);
    });

    test('fetchDeletedProjects silinmişleri deletedAt azalan verir', () async {
      final earlier = DateTime.utc(2026, 10);
      final later = DateTime.utc(2026, 10, 10);
      await seedProject('live', name: 'Canlı');
      await seedProject('d-null', name: 'Null', deleted: true);
      await seedProject(
        'd-old',
        name: 'Eski',
        deleted: true,
        deletedAt: earlier,
      );
      await seedProject('d-new', name: 'Yeni', deleted: true, deletedAt: later);
      final repo = FirebaseProjectRepository(firestore, adminAuth);

      final deleted = await repo.fetchDeletedProjects();

      expect(deleted.dataOrNull!.map((p) => p.id), [
        'd-new',
        'd-old',
        'd-null',
      ]);
    });

    test('oluşturma id ve ortak alanları yazar', () async {
      final repo = FirebaseProjectRepository(firestore, adminAuth);

      final saved = await repo.saveProject(
        const ProjectModel(
          name: 'Yeni Proje',
          imagePath: 'projects/yeni.png',
          tags: ['İHA'],
          displayOrder: 2,
        ),
      );

      final model = saved.dataOrNull!;
      expect(model.id, isNotEmpty);
      expect(model.createdBy, 'admin-1');

      final snap = await db
          .collection(FirestoreCollections.projects)
          .doc(model.id)
          .get();
      final data = snap.data()!;
      expect(data[FirestoreFields.createdBy], 'admin-1');
      expect(data[FirestoreFields.isDeleted], isFalse);
      expect(data[FirestoreFields.createdAt], isNotNull);
      expect(data[FirestoreFields.updatedAt], isNotNull);
      expect(data[FirestoreFields.deletedAt], isNull);
      expect(data[FirestoreFields.deletedBy], isNull);
    });

    test(
      'güncelleme ortak alanlara dokunmaz, imagePath null yazar ve hataları döner',
      () async {
        final created = DateTime.utc(2026, 9);
        await seedProject(
          'p1',
          name: 'Eski',
          imagePath: 'projects/kapak.png',
          createdBy: 'kurucu-1',
          createdAt: created,
        );
        final repo = FirebaseProjectRepository(firestore, adminAuth);

        final updated = await repo.saveProject(
          const ProjectModel(id: 'p1', name: 'Güncel', displayOrder: 3),
        );
        expect(updated.isSuccess, isTrue);

        final snap = await db
            .collection(FirestoreCollections.projects)
            .doc('p1')
            .get();
        final data = snap.data()!;
        expect(data[FirestoreFields.name], 'Güncel');
        expect(data[FirestoreFields.createdBy], 'kurucu-1');
        expect(
          (data[FirestoreFields.createdAt]! as Timestamp).toDate().toUtc(),
          created,
        );
        expect(data.containsKey(FirestoreFields.imagePath), isTrue);
        expect(data[FirestoreFields.imagePath], isNull);

        final missing = await repo.saveProject(
          const ProjectModel(id: 'yok', name: 'Yok'),
        );
        expect(missing.errorOrNull, FirestoreError.notFound);

        final invalid = await repo.saveProject(
          const ProjectModel(id: 'a/b', name: 'Geçersiz'),
        );
        expect(invalid.errorOrNull, FirestoreError.invalidArgument);
      },
    );

    test('soft delete ve geri alma listeleri ve alanları günceller', () async {
      await seedProject('p1', name: 'Proje');
      final repo = FirebaseProjectRepository(firestore, adminAuth);

      expect((await repo.softDeleteProject('p1')).isSuccess, isTrue);
      expect((await repo.fetchProjects()).dataOrNull, isEmpty);
      expect((await repo.fetchDeletedProjects()).dataOrNull!.map((p) => p.id), [
        'p1',
      ]);

      final deletedSnap = await db
          .collection(FirestoreCollections.projects)
          .doc('p1')
          .get();
      expect(deletedSnap.data()![FirestoreFields.isDeleted], isTrue);
      expect(deletedSnap.data()![FirestoreFields.deletedBy], 'admin-1');
      expect(deletedSnap.data()![FirestoreFields.deletedAt], isNotNull);

      expect((await repo.restoreProject('p1')).isSuccess, isTrue);
      expect((await repo.fetchProjects()).dataOrNull!.map((p) => p.id), ['p1']);
      expect((await repo.fetchDeletedProjects()).dataOrNull, isEmpty);

      final restoredSnap = await db
          .collection(FirestoreCollections.projects)
          .doc('p1')
          .get();
      expect(restoredSnap.data()![FirestoreFields.isDeleted], isFalse);
      expect(restoredSnap.data()![FirestoreFields.deletedAt], isNull);
      expect(restoredSnap.data()![FirestoreFields.deletedBy], isNull);

      expect(
        (await repo.softDeleteProject('a/b')).errorOrNull,
        FirestoreError.invalidArgument,
      );
      expect(
        (await repo.restoreProject('a/b')).errorOrNull,
        FirestoreError.invalidArgument,
      );
    });

    test(
      'oturumsuz yazma unauthenticated döner ve belgeyi değiştirmez',
      () async {
        await seedProject('p1', name: 'Sabit');
        final repo = FirebaseProjectRepository(firestore, guestAuth);

        expect(
          (await repo.saveProject(const ProjectModel(name: 'Yeni')))
              .errorOrNull,
          FirestoreError.unauthenticated,
        );
        expect(
          (await repo.saveProject(
            const ProjectModel(id: 'p1', name: 'Değişmesin'),
          )).errorOrNull,
          FirestoreError.unauthenticated,
        );
        expect(
          (await repo.softDeleteProject('p1')).errorOrNull,
          FirestoreError.unauthenticated,
        );
        expect(
          (await repo.restoreProject('p1')).errorOrNull,
          FirestoreError.unauthenticated,
        );

        final snap = await db
            .collection(FirestoreCollections.projects)
            .doc('p1')
            .get();
        expect(snap.data()![FirestoreFields.name], 'Sabit');
        expect(snap.data()![FirestoreFields.isDeleted], isFalse);
      },
    );

    test('newProjectId belge yazmaz', () async {
      final repo = FirebaseProjectRepository(firestore, adminAuth);

      final id = repo.newProjectId();

      expect(id, isNotEmpty);
      final all = await db.collection(FirestoreCollections.projects).get();
      expect(all.docs, isEmpty);
    });

    test(
      'createProject belgeyi o kimlikle, createdBy ve isDeleted ile yazar',
      () async {
        final repo = FirebaseProjectRepository(firestore, adminAuth);
        final id = repo.newProjectId();

        final created = await repo.createProject(
          ProjectModel(id: id, name: 'Yeni', imagePath: 'projects/$id/a.png'),
        );

        expect(created.dataOrNull!.id, id);
        expect(created.dataOrNull!.createdBy, 'admin-1');
        final snap = await db
            .collection(FirestoreCollections.projects)
            .doc(id)
            .get();
        final data = snap.data()!;
        expect(data[FirestoreFields.createdBy], 'admin-1');
        expect(data[FirestoreFields.isDeleted], isFalse);
        expect(data[FirestoreFields.createdAt], isNotNull);
      },
    );

    test(
      'createProject oturumsuz unauthenticated, geçersiz kimlik invalidArgument',
      () async {
        expect(
          (await FirebaseProjectRepository(
                firestore,
                guestAuth,
              ).createProject(const ProjectModel(id: 'p1', name: 'Yeni')))
              .errorOrNull,
          FirestoreError.unauthenticated,
        );
        expect(
          (await FirebaseProjectRepository(
                firestore,
                adminAuth,
              ).createProject(const ProjectModel(id: 'a/b', name: 'Yeni')))
              .errorOrNull,
          FirestoreError.invalidArgument,
        );
        final all = await db.collection(FirestoreCollections.projects).get();
        expect(all.docs, isEmpty);
      },
    );
  });

  group('FirebaseEventRepository', () {
    Future<void> seedEvent(
      String id, {
      required String name,
      required DateTime eventTime,
      bool deleted = false,
      DateTime? deletedAt,
      String? createdBy,
      DateTime? createdAt,
    }) => db.collection(FirestoreCollections.events).doc(id).set({
      FirestoreFields.name: name,
      FirestoreFields.description: 'Açıklama',
      FirestoreFields.eventTime: Timestamp.fromDate(eventTime),
      FirestoreFields.location: 'Gümüşhane',
      FirestoreFields.place: 'Konferans Salonu',
      FirestoreFields.images: const <Map<String, Object?>>[],
      FirestoreFields.isDeleted: deleted,
      if (deletedAt != null)
        FirestoreFields.deletedAt: Timestamp.fromDate(deletedAt),
      FirestoreFields.createdBy: ?createdBy,
      if (createdAt != null)
        FirestoreFields.createdAt: Timestamp.fromDate(createdAt),
    });

    test('silinmişleri süzer ve eventTime azalan sırayla döner', () async {
      await seedEvent('e1', name: 'Eski', eventTime: DateTime.utc(2026, 5));
      await seedEvent('e2', name: 'Yeni', eventTime: DateTime.utc(2026, 11));
      await seedEvent(
        'e3',
        name: 'Silinmiş',
        eventTime: DateTime.utc(2026, 12),
        deleted: true,
      );
      final repo = FirebaseEventRepository(firestore, adminAuth);

      final result = await repo.fetchEvents();

      expect(result.dataOrNull!.map((e) => e.id), ['e2', 'e1']);
    });

    test('fetchDeletedEvents silinmişleri deletedAt azalan verir', () async {
      await seedEvent(
        'd1',
        name: 'Eski',
        eventTime: DateTime.utc(2026, 5),
        deleted: true,
        deletedAt: DateTime.utc(2026, 10),
      );
      await seedEvent(
        'd2',
        name: 'Yeni',
        eventTime: DateTime.utc(2026, 6),
        deleted: true,
        deletedAt: DateTime.utc(2026, 10, 5),
      );
      final repo = FirebaseEventRepository(firestore, adminAuth);

      final result = await repo.fetchDeletedEvents();

      expect(result.dataOrNull!.map((e) => e.id), ['d2', 'd1']);
    });

    test('oluşturma, güncelleme, soft delete ve geri alma çalışır', () async {
      final created = DateTime.utc(2026, 9);
      final repo = FirebaseEventRepository(firestore, adminAuth);

      final createdResult = await repo.saveEvent(
        EventModel(
          name: 'Tanışma',
          eventTime: DateTime.utc(2026, 11, 20, 14),
          images: const [EventImageModel(path: 'events/1.jpg', title: 'Kapak')],
        ),
      );
      final createdEvent = createdResult.dataOrNull!;
      expect(createdEvent.id, isNotEmpty);
      expect(createdEvent.createdBy, 'admin-1');

      await seedEvent(
        'e1',
        name: 'İlk',
        eventTime: DateTime.utc(2026, 10),
        createdBy: 'kurucu-1',
        createdAt: created,
      );
      final updated = await repo.saveEvent(
        EventModel(
          id: 'e1',
          name: 'Güncel',
          eventTime: DateTime.utc(2026, 10, 2),
        ),
      );
      expect(updated.isSuccess, isTrue);

      final snap = await db
          .collection(FirestoreCollections.events)
          .doc('e1')
          .get();
      expect(snap.data()![FirestoreFields.name], 'Güncel');
      expect(snap.data()![FirestoreFields.createdBy], 'kurucu-1');
      expect(
        (snap.data()![FirestoreFields.createdAt]! as Timestamp)
            .toDate()
            .toUtc(),
        created,
      );

      expect(
        (await repo.saveEvent(
          EventModel(id: 'yok', name: 'Yok', eventTime: DateTime.utc(2026)),
        )).errorOrNull,
        FirestoreError.notFound,
      );
      expect(
        (await repo.saveEvent(
          EventModel(id: 'a/b', name: 'Hata', eventTime: DateTime.utc(2026)),
        )).errorOrNull,
        FirestoreError.invalidArgument,
      );

      expect((await repo.softDeleteEvent('e1')).isSuccess, isTrue);
      expect(
        (await repo.fetchDeletedEvents()).dataOrNull!.map((e) => e.id),
        contains('e1'),
      );
      expect((await repo.restoreEvent('e1')).isSuccess, isTrue);
      expect((await repo.fetchDeletedEvents()).dataOrNull, isEmpty);
    });

    test('oturumsuz yazma unauthenticated döner', () async {
      await seedEvent('e1', name: 'Sabit', eventTime: DateTime.utc(2026, 10));
      final repo = FirebaseEventRepository(firestore, guestAuth);

      expect(
        (await repo.saveEvent(
          EventModel(name: 'Yeni', eventTime: DateTime.utc(2026, 10)),
        )).errorOrNull,
        FirestoreError.unauthenticated,
      );
      expect(
        (await repo.softDeleteEvent('e1')).errorOrNull,
        FirestoreError.unauthenticated,
      );
      expect(
        (await repo.restoreEvent('e1')).errorOrNull,
        FirestoreError.unauthenticated,
      );
    });
  });

  group('FirebaseMemberRepository', () {
    Future<void> seedMember(
      String id, {
      required String name,
      int order = 0,
      bool isActive = true,
      String? imagePath,
      String? description,
      bool deleted = false,
      DateTime? deletedAt,
      String? createdBy,
      DateTime? createdAt,
    }) => db.collection(FirestoreCollections.members).doc(id).set({
      FirestoreFields.name: name,
      FirestoreFields.title: 'Üye',
      FirestoreFields.description: ?description,
      FirestoreFields.imagePath: ?imagePath,
      FirestoreFields.displayOrder: order,
      FirestoreFields.isActive: isActive,
      FirestoreFields.isDeleted: deleted,
      if (deletedAt != null)
        FirestoreFields.deletedAt: Timestamp.fromDate(deletedAt),
      FirestoreFields.createdBy: ?createdBy,
      if (createdAt != null)
        FirestoreFields.createdAt: Timestamp.fromDate(createdAt),
    });

    test('includeInactive iki yönde süzüyor ve sıraya göre diziyor', () async {
      await seedMember('m2', name: 'İkinci', order: 2);
      await seedMember('m1', name: 'Birinci', order: 1);
      await seedMember('m-pasif', name: 'Pasif', isActive: false);
      await seedMember('m-sil', name: 'Silinmiş', deleted: true);
      final repo = FirebaseMemberRepository(firestore, adminAuth);

      final activeOnly = await repo.fetchMembers();
      final withInactive = await repo.fetchMembers(includeInactive: true);

      expect(activeOnly.dataOrNull!.map((m) => m.id), ['m1', 'm2']);
      expect(withInactive.dataOrNull!.map((m) => m.id), [
        'm-pasif',
        'm1',
        'm2',
      ]);
    });

    test('fetchDeletedMembers pasif silinmiş üyeyi de getirir', () async {
      await seedMember(
        'm-pasif-sil',
        name: 'Pasif Silinmiş',
        isActive: false,
        deleted: true,
        deletedAt: DateTime.utc(2026, 10, 5),
      );
      await seedMember(
        'm-aktif-sil',
        name: 'Aktif Silinmiş',
        deleted: true,
        deletedAt: DateTime.utc(2026, 10),
      );
      final repo = FirebaseMemberRepository(firestore, adminAuth);

      final result = await repo.fetchDeletedMembers();

      expect(result.dataOrNull!.map((m) => m.id), [
        'm-pasif-sil',
        'm-aktif-sil',
      ]);
    });

    test(
      'oluşturma, güncelleme (imagePath ve description null), soft delete ve geri alma',
      () async {
        final created = DateTime.utc(2026, 9);
        final repo = FirebaseMemberRepository(firestore, adminAuth);

        final createdResult = await repo.saveMember(
          const MemberModel(name: 'Yeni Üye', title: 'Kaptan'),
        );
        expect(createdResult.dataOrNull!.id, isNotEmpty);
        expect(createdResult.dataOrNull!.createdBy, 'admin-1');

        await seedMember(
          'm1',
          name: 'Örnek Üye',
          imagePath: 'members/m1.png',
          description: 'Kısa tanıtım',
          createdBy: 'kurucu-1',
          createdAt: created,
        );
        final updated = await repo.saveMember(
          const MemberModel(id: 'm1', name: 'Güncel Üye', title: 'Üye'),
        );
        expect(updated.isSuccess, isTrue);

        final snap = await db
            .collection(FirestoreCollections.members)
            .doc('m1')
            .get();
        final data = snap.data()!;
        expect(data[FirestoreFields.name], 'Güncel Üye');
        expect(data[FirestoreFields.createdBy], 'kurucu-1');
        expect(
          (data[FirestoreFields.createdAt]! as Timestamp).toDate().toUtc(),
          created,
        );
        expect(data.containsKey(FirestoreFields.imagePath), isTrue);
        expect(data[FirestoreFields.imagePath], isNull);
        expect(data.containsKey(FirestoreFields.description), isTrue);
        expect(data[FirestoreFields.description], isNull);

        expect(
          (await repo.saveMember(
            const MemberModel(id: 'yok', name: 'Yok'),
          )).errorOrNull,
          FirestoreError.notFound,
        );
        expect(
          (await repo.saveMember(
            const MemberModel(id: 'a/b', name: 'Hata'),
          )).errorOrNull,
          FirestoreError.invalidArgument,
        );

        expect((await repo.softDeleteMember('m1')).isSuccess, isTrue);
        expect(
          (await repo.fetchDeletedMembers()).dataOrNull!.map((m) => m.id),
          ['m1'],
        );
        expect((await repo.restoreMember('m1')).isSuccess, isTrue);
        expect((await repo.fetchDeletedMembers()).dataOrNull, isEmpty);
      },
    );

    test('oturumsuz yazma unauthenticated döner', () async {
      await seedMember('m1', name: 'Sabit');
      final repo = FirebaseMemberRepository(firestore, guestAuth);

      expect(
        (await repo.saveMember(const MemberModel(name: 'Yeni'))).errorOrNull,
        FirestoreError.unauthenticated,
      );
      expect(
        (await repo.softDeleteMember('m1')).errorOrNull,
        FirestoreError.unauthenticated,
      );
      expect(
        (await repo.restoreMember('m1')).errorOrNull,
        FirestoreError.unauthenticated,
      );
    });
  });

  group('FirebaseGalleryRepository', () {
    Future<void> seedGallery(
      String id, {
      required String imagePath,
      int order = 0,
      String? description,
      bool deleted = false,
      DateTime? deletedAt,
      String? createdBy,
      DateTime? createdAt,
    }) => db.collection(FirestoreCollections.gallery).doc(id).set({
      FirestoreFields.imagePath: imagePath,
      FirestoreFields.title: 'Görsel $id',
      FirestoreFields.description: ?description,
      FirestoreFields.displayOrder: order,
      FirestoreFields.isDeleted: deleted,
      if (deletedAt != null)
        FirestoreFields.deletedAt: Timestamp.fromDate(deletedAt),
      FirestoreFields.createdBy: ?createdBy,
      if (createdAt != null)
        FirestoreFields.createdAt: Timestamp.fromDate(createdAt),
    });

    test('silinmişleri süzer ve displayOrder artan döner', () async {
      await seedGallery('g2', imagePath: 'gallery/2.jpg', order: 2);
      await seedGallery('g1', imagePath: 'gallery/1.jpg', order: 1);
      await seedGallery(
        'g3',
        imagePath: 'gallery/3.jpg',
        deleted: true,
      );
      final repo = FirebaseGalleryRepository(firestore, adminAuth);

      final result = await repo.fetchGallery();

      expect(result.dataOrNull!.map((g) => g.id), ['g1', 'g2']);
    });

    test(
      'oluşturma, güncelleme (description null), soft delete ve geri alma',
      () async {
        final created = DateTime.utc(2026, 9);
        final repo = FirebaseGalleryRepository(firestore, adminAuth);

        final createdResult = await repo.saveGalleryItem(
          const GalleryItemModel(
            imagePath: 'gallery/yeni.jpg',
            title: 'Yeni',
          ),
        );
        expect(createdResult.dataOrNull!.id, isNotEmpty);
        expect(createdResult.dataOrNull!.createdBy, 'admin-1');

        await seedGallery(
          'g1',
          imagePath: 'gallery/1.jpg',
          description: 'İlk açıklama',
          createdBy: 'kurucu-1',
          createdAt: created,
        );
        final updated = await repo.saveGalleryItem(
          const GalleryItemModel(
            id: 'g1',
            imagePath: 'gallery/1.jpg',
            title: 'Güncel',
          ),
        );
        expect(updated.isSuccess, isTrue);

        final snap = await db
            .collection(FirestoreCollections.gallery)
            .doc('g1')
            .get();
        final data = snap.data()!;
        expect(data[FirestoreFields.title], 'Güncel');
        expect(data[FirestoreFields.createdBy], 'kurucu-1');
        expect(
          (data[FirestoreFields.createdAt]! as Timestamp).toDate().toUtc(),
          created,
        );
        expect(data.containsKey(FirestoreFields.description), isTrue);
        expect(data[FirestoreFields.description], isNull);

        expect(
          (await repo.saveGalleryItem(
            const GalleryItemModel(id: 'yok', imagePath: 'gallery/yok.jpg'),
          )).errorOrNull,
          FirestoreError.notFound,
        );
        expect(
          (await repo.saveGalleryItem(
            const GalleryItemModel(id: 'a/b', imagePath: 'gallery/hata.jpg'),
          )).errorOrNull,
          FirestoreError.invalidArgument,
        );

        expect((await repo.softDeleteGalleryItem('g1')).isSuccess, isTrue);
        expect(
          (await repo.fetchDeletedGalleryItems()).dataOrNull!.map((g) => g.id),
          ['g1'],
        );
        expect((await repo.restoreGalleryItem('g1')).isSuccess, isTrue);
        expect((await repo.fetchDeletedGalleryItems()).dataOrNull, isEmpty);
      },
    );

    test('newGalleryItemId belge yazmaz', () async {
      final repo = FirebaseGalleryRepository(firestore, adminAuth);

      final id = repo.newGalleryItemId();

      expect(id, isNotEmpty);
      final all = await db.collection(FirestoreCollections.gallery).get();
      expect(all.docs, isEmpty);
    });

    test(
      'createGalleryItem belgeyi o kimlikle, createdBy ve isDeleted ile yazar',
      () async {
        final repo = FirebaseGalleryRepository(firestore, adminAuth);
        final id = repo.newGalleryItemId();

        final created = await repo.createGalleryItem(
          GalleryItemModel(id: id, imagePath: 'gallery/$id/a.jpg'),
        );

        expect(created.dataOrNull!.id, id);
        expect(created.dataOrNull!.createdBy, 'admin-1');
        final snap = await db
            .collection(FirestoreCollections.gallery)
            .doc(id)
            .get();
        final data = snap.data()!;
        expect(data[FirestoreFields.createdBy], 'admin-1');
        expect(data[FirestoreFields.isDeleted], isFalse);
        expect(data[FirestoreFields.createdAt], isNotNull);
      },
    );

    test(
      'createGalleryItem oturumsuz unauthenticated, geçersiz kimlik invalidArgument',
      () async {
        expect(
          (await FirebaseGalleryRepository(
                firestore,
                guestAuth,
              ).createGalleryItem(
                const GalleryItemModel(id: 'g1', imagePath: 'gallery/1.jpg'),
              ))
              .errorOrNull,
          FirestoreError.unauthenticated,
        );
        expect(
          (await FirebaseGalleryRepository(
                firestore,
                adminAuth,
              ).createGalleryItem(
                const GalleryItemModel(id: 'a/b', imagePath: 'gallery/1.jpg'),
              ))
              .errorOrNull,
          FirestoreError.invalidArgument,
        );
        final all = await db.collection(FirestoreCollections.gallery).get();
        expect(all.docs, isEmpty);
      },
    );

    test('oturumsuz yazma unauthenticated döner', () async {
      await seedGallery('g1', imagePath: 'gallery/1.jpg');
      final repo = FirebaseGalleryRepository(firestore, guestAuth);

      expect(
        (await repo.saveGalleryItem(
          const GalleryItemModel(imagePath: 'gallery/yeni.jpg'),
        )).errorOrNull,
        FirestoreError.unauthenticated,
      );
      expect(
        (await repo.softDeleteGalleryItem('g1')).errorOrNull,
        FirestoreError.unauthenticated,
      );
      expect(
        (await repo.restoreGalleryItem('g1')).errorOrNull,
        FirestoreError.unauthenticated,
      );
    });
  });
}
