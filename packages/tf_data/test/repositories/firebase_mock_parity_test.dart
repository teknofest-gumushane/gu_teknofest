import 'dart:convert';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../helpers/repo_sources.dart';

Future<void> _seedCollection(
  FakeFirebaseFirestore db, {
  required String collection,
  required String assetName,
}) async {
  final raw = File('$repoRoot/assets/mock/$assetName.json').readAsStringSync();
  final list = (jsonDecode(raw) as List<Object?>).cast<Map<String, Object?>>();
  for (final item in list) {
    final data = Map<String, Object?>.of(item);
    final id = data.remove('id')! as String;
    await db.collection(collection).doc(id).set(data);
  }
}

void main() {
  late FakeFirebaseFirestore db;
  late FirebaseFirestoreService firestore;
  late FirebaseAuthService auth;
  late MockDataSource mockSource;

  setUp(() async {
    db = FakeFirebaseFirestore();
    firestore = FirebaseFirestoreService(db);
    auth = FirebaseAuthService(MockFirebaseAuth());
    mockSource = MockDataSource(
      (name) async =>
          File('$repoRoot/assets/mock/$name.json').readAsStringSync(),
    );

    final clubInfoJson = readRepoJson('assets/mock/club_info.json');
    await db
        .collection(FirestoreCollections.clubInfo)
        .doc(FirestoreCollections.clubInfoDoc)
        .set(clubInfoJson);

    await _seedCollection(
      db,
      collection: FirestoreCollections.projects,
      assetName: MockProjectRepository.asset,
    );
    await _seedCollection(
      db,
      collection: FirestoreCollections.events,
      assetName: MockEventRepository.asset,
    );
    await _seedCollection(
      db,
      collection: FirestoreCollections.members,
      assetName: MockMemberRepository.asset,
    );
    await _seedCollection(
      db,
      collection: FirestoreCollections.gallery,
      assetName: MockGalleryRepository.asset,
    );
  });

  test('kulüp bilgisi sahte uygulamayla birebir aynı', () async {
    final mockRepo = MockClubInfoRepository(mockSource);
    final firebaseRepo = FirebaseClubInfoRepository(firestore);

    expect(
      (await firebaseRepo.fetchClubInfo()).dataOrNull,
      (await mockRepo.fetchClubInfo()).dataOrNull,
    );
  });

  test('projeler canlı ve silinmiş listeleri sahte uygulamayla aynı', () async {
    final mockRepo = MockProjectRepository(mockSource);
    final firebaseRepo = FirebaseProjectRepository(firestore, auth);

    expect(
      (await firebaseRepo.fetchProjects()).dataOrNull,
      (await mockRepo.fetchProjects()).dataOrNull,
    );
    expect(
      (await firebaseRepo.fetchDeletedProjects()).dataOrNull,
      (await mockRepo.fetchDeletedProjects()).dataOrNull,
    );
  });

  test(
    'etkinlikler canlı ve silinmiş listeleri sahte uygulamayla aynı',
    () async {
      final mockRepo = MockEventRepository(mockSource);
      final firebaseRepo = FirebaseEventRepository(firestore, auth);

      expect(
        (await firebaseRepo.fetchEvents()).dataOrNull,
        (await mockRepo.fetchEvents()).dataOrNull,
      );
      expect(
        (await firebaseRepo.fetchDeletedEvents()).dataOrNull,
        (await mockRepo.fetchDeletedEvents()).dataOrNull,
      );
    },
  );

  test(
    'üyeler aktif, tümü ve silinmiş listeleri sahte uygulamayla aynı',
    () async {
      final mockRepo = MockMemberRepository(mockSource);
      final firebaseRepo = FirebaseMemberRepository(firestore, auth);

      expect(
        (await firebaseRepo.fetchMembers()).dataOrNull,
        (await mockRepo.fetchMembers()).dataOrNull,
      );
      expect(
        (await firebaseRepo.fetchMembers(includeInactive: true)).dataOrNull,
        (await mockRepo.fetchMembers(includeInactive: true)).dataOrNull,
      );
      expect(
        (await firebaseRepo.fetchDeletedMembers()).dataOrNull,
        (await mockRepo.fetchDeletedMembers()).dataOrNull,
      );
    },
  );

  test('galeri canlı ve silinmiş listeleri sahte uygulamayla aynı', () async {
    final mockRepo = MockGalleryRepository(mockSource);
    final firebaseRepo = FirebaseGalleryRepository(firestore, auth);

    expect(
      (await firebaseRepo.fetchGallery()).dataOrNull,
      (await mockRepo.fetchGallery()).dataOrNull,
    );
    expect(
      (await firebaseRepo.fetchDeletedGalleryItems()).dataOrNull,
      (await mockRepo.fetchDeletedGalleryItems()).dataOrNull,
    );
  });
}
