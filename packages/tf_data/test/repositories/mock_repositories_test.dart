import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../fakes/fake_app_clock.dart';
import '../helpers/repo_sources.dart';

/// Dosya adı → JSON metni veren sahte yükleyiciyle kaynak kurar.
MockDataSource _sourceOf(Map<String, Object?> files) => MockDataSource(
  (name) async => files.containsKey(name)
      ? jsonEncode(files[name])
      : throw StateError('dosya yok: $name'),
);

Map<String, Object?> _project(
  String id, {
  required int order,
  String? name,
  bool deleted = false,
}) => {
  'id': id,
  FirestoreFields.name: name ?? 'Proje $id',
  FirestoreFields.displayOrder: order,
  FirestoreFields.isDeleted: deleted,
};

void main() {
  final now = DateTime.utc(2026, 10, 8, 20, 15);
  late FakeAppClock clock;

  setUp(() => clock = FakeAppClock(now));

  group('MockDataSource', () {
    test('her dosyayı yalnızca bir kez okur', () async {
      var reads = 0;
      final source = MockDataSource((name) async {
        reads++;
        return '[]';
      });

      await source.readList('projects');
      await source.readList('projects');

      expect(reads, 1);
    });

    test('liste yerine nesne gelirse FormatException fırlatır', () {
      final source = _sourceOf({'projects': <String, Object?>{}});

      expect(() => source.readList('projects'), throwsFormatException);
    });
  });

  group('MockProjectRepository', () {
    MockProjectRepository repositoryOf(List<Map<String, Object?>> items) =>
        MockProjectRepository(_sourceOf({'projects': items}), clock: clock);

    test('silinmişleri süzer ve sıra numarasına göre dizer', () async {
      final repository = repositoryOf([
        _project('p03', order: 3),
        _project('p01', order: 1),
        _project('p04', order: 0, deleted: true),
        _project('p02', order: 2),
      ]);

      final result = await repository.fetchProjects();

      expect(result.dataOrNull!.map((p) => p.id), ['p01', 'p02', 'p03']);
    });

    test('bozuk veri parse başarısızlığıdır', () async {
      final repository = repositoryOf([
        {'id': 'p01', FirestoreFields.status: 'bilinmeyen'},
      ]);

      final result = await repository.fetchProjects();

      expect(result.errorOrNull, FirestoreError.parse);
    });

    test(
      'kimliği boş kayıt oluşturulur: kimlik ve zaman damgası alır',
      () async {
        final repository = repositoryOf([]);

        final saved = await repository.saveProject(
          const ProjectModel(name: 'Yeni'),
        );

        expect(saved.dataOrNull!.id, isNotEmpty);
        expect(saved.dataOrNull!.createdAt, now);
        expect((await repository.fetchProjects()).dataOrNull, hasLength(1));
      },
    );

    test('var olan kayıt güncellenir; olmayan kayıt notFound döner', () async {
      final repository = repositoryOf([_project('p01', order: 1)]);
      final existing = (await repository.fetchProjects()).dataOrNull!.single;

      final updated = await repository.saveProject(
        existing.copyWith(name: 'Değişti'),
      );
      final missing = await repository.saveProject(
        const ProjectModel(id: 'yok', name: 'Yok'),
      );

      expect(updated.dataOrNull!.name, 'Değişti');
      expect(updated.dataOrNull!.updatedAt, now);
      expect(missing.errorOrNull, FirestoreError.notFound);
    });

    test(
      'soft delete kaydı listeden çıkarır, geri alma geri getirir',
      () async {
        final repository = repositoryOf([_project('p01', order: 1)]);

        expect((await repository.softDeleteProject('p01')).isSuccess, isTrue);
        expect((await repository.fetchProjects()).dataOrNull, isEmpty);

        expect((await repository.restoreProject('p01')).isSuccess, isTrue);

        final restored = (await repository.fetchProjects()).dataOrNull!.single;

        expect(restored.isDeleted, isFalse);
        expect(restored.deletedAt, isNull);
        expect(
          (await repository.softDeleteProject('yok')).errorOrNull,
          FirestoreError.notFound,
        );
      },
    );

    test('newProjectId art arda farklı kimlik verir', () {
      final repository = repositoryOf([]);

      final first = repository.newProjectId();
      final second = repository.newProjectId();

      expect(first, isNotEmpty);
      expect(second, isNot(first));
    });

    test(
      'createProject kaydı ayrılan kimlikle oluşturur ve damgalar',
      () async {
        final repository = repositoryOf([]);
        final id = repository.newProjectId();

        final created = await repository.createProject(
          ProjectModel(id: id, name: 'Yeni'),
        );
        final fetched = (await repository.fetchProjects()).dataOrNull!.single;

        expect(created.dataOrNull!.id, id);
        expect(fetched.id, id);
        expect(fetched.createdAt, now);
      },
    );

    test(
      'aynı kimlikle ikinci create alreadyExists; boş kimlik invalidArgument',
      () async {
        final repository = repositoryOf([]);
        final item = ProjectModel(id: repository.newProjectId(), name: 'Yeni');

        await repository.createProject(item);

        expect(
          (await repository.createProject(item)).errorOrNull,
          FirestoreError.alreadyExists,
        );
        expect(
          (await repository.createProject(
            const ProjectModel(name: 'Boş'),
          )).errorOrNull,
          FirestoreError.invalidArgument,
        );
      },
    );

    test('save sonrası newProjectId kaydedilen kimlikle çakışmaz', () async {
      final repository = repositoryOf([]);

      final saved = await repository.saveProject(
        const ProjectModel(name: 'Kaydedilen'),
      );

      expect(repository.newProjectId(), isNot(saved.dataOrNull!.id));
    });
  });

  group('MockEventRepository', () {
    test('en yeni etkinlik önce gelir', () async {
      final repository = MockEventRepository(
        _sourceOf({
          'events': [
            {
              'id': 'eski',
              FirestoreFields.name: 'Eski',
              FirestoreFields.eventTime: '2026-01-01T10:00:00Z',
            },
            {
              'id': 'yeni',
              FirestoreFields.name: 'Yeni',
              FirestoreFields.eventTime: '2027-01-01T10:00:00Z',
            },
          ],
        }),
        clock: clock,
      );

      final result = await repository.fetchEvents();

      expect(result.dataOrNull!.map((e) => e.id), ['yeni', 'eski']);
    });
  });

  group('MockMemberRepository', () {
    final files = {
      'members': [
        {
          'id': 'm02',
          FirestoreFields.name: 'İki',
          FirestoreFields.displayOrder: 2,
        },
        {
          'id': 'm03',
          FirestoreFields.name: 'Üç',
          FirestoreFields.displayOrder: 3,
          FirestoreFields.isActive: false,
        },
        {
          'id': 'm01',
          FirestoreFields.name: 'Bir',
          FirestoreFields.displayOrder: 1,
        },
      ],
    };

    test('varsayılan olarak yalnızca aktif üyeler, sırayla', () async {
      final repository = MockMemberRepository(_sourceOf(files), clock: clock);

      final result = await repository.fetchMembers();

      expect(result.dataOrNull!.map((m) => m.id), ['m01', 'm02']);
    });

    test('includeInactive pasif üyeleri de getirir', () async {
      final repository = MockMemberRepository(_sourceOf(files), clock: clock);

      final result = await repository.fetchMembers(includeInactive: true);

      expect(result.dataOrNull!.map((m) => m.id), ['m01', 'm02', 'm03']);
    });
  });

  group('MockGalleryRepository · MockClubInfoRepository', () {
    MockGalleryRepository galleryOf() => MockGalleryRepository(
      _sourceOf({'gallery': <Object?>[]}),
      clock: clock,
    );

    test('galeri sıra numarasına göre gelir', () async {
      final repository = MockGalleryRepository(
        _sourceOf({
          'gallery': [
            {
              'id': 'g02',
              FirestoreFields.imagePath: 'gallery/g02/b.jpg',
              FirestoreFields.displayOrder: 2,
            },
            {
              'id': 'g01',
              FirestoreFields.imagePath: 'gallery/g01/a.jpg',
              FirestoreFields.displayOrder: 1,
            },
          ],
        }),
        clock: clock,
      );

      final result = await repository.fetchGallery();

      expect(result.dataOrNull!.map((g) => g.id), ['g01', 'g02']);
    });

    test('newGalleryItemId art arda farklı kimlik verir', () {
      final repository = galleryOf();

      final first = repository.newGalleryItemId();
      final second = repository.newGalleryItemId();

      expect(first, isNotEmpty);
      expect(second, isNot(first));
    });

    test(
      'createGalleryItem kaydı ayrılan kimlikle oluşturur ve damgalar',
      () async {
        final repository = galleryOf();
        final id = repository.newGalleryItemId();

        final created = await repository.createGalleryItem(
          GalleryItemModel(id: id, imagePath: 'gallery/$id/a.jpg'),
        );
        final fetched = (await repository.fetchGallery()).dataOrNull!.single;

        expect(created.dataOrNull!.id, id);
        expect(fetched.id, id);
        expect(fetched.createdAt, now);
      },
    );

    test(
      'aynı kimlikle ikinci create alreadyExists; boş kimlik invalidArgument',
      () async {
        final repository = galleryOf();
        final id = repository.newGalleryItemId();
        final item = GalleryItemModel(id: id, imagePath: 'gallery/$id/a.jpg');

        await repository.createGalleryItem(item);

        expect(
          (await repository.createGalleryItem(item)).errorOrNull,
          FirestoreError.alreadyExists,
        );
        expect(
          (await repository.createGalleryItem(
            const GalleryItemModel(imagePath: 'gallery/bos.jpg'),
          )).errorOrNull,
          FirestoreError.invalidArgument,
        );
      },
    );

    test(
      'save sonrası newGalleryItemId kaydedilen kimlikle çakışmaz',
      () async {
        final repository = galleryOf();

        final saved = await repository.saveGalleryItem(
          const GalleryItemModel(imagePath: 'gallery/kaydedilen.jpg'),
        );

        expect(repository.newGalleryItemId(), isNot(saved.dataOrNull!.id));
      },
    );

    test(
      'kulüp bilgisi okunur; kaydedilen değer sonraki okumada gelir',
      () async {
        final repository = MockClubInfoRepository(
          _sourceOf({
            'club_info': {FirestoreFields.memberCount: 48},
          }),
          clock: clock,
        );

        final first = (await repository.fetchClubInfo()).dataOrNull!;
        await repository.saveClubInfo(first.copyWith(memberCount: 50));
        final second = (await repository.fetchClubInfo()).dataOrNull!;

        expect(first.memberCount, 48);
        expect(second.memberCount, 50);
        expect(second.updatedAt, now);
      },
    );

    test('kulüp bilgisi dosyası yoksa parse başarısızlığı döner', () async {
      final repository = MockClubInfoRepository(_sourceOf({}), clock: clock);

      expect(
        (await repository.fetchClubInfo()).errorOrNull,
        FirestoreError.parse,
      );
    });
  });

  group('MockJoinApplicationRepository', () {
    const application = JoinApplicationModel(
      id: 'disaridan-gelen-kimlik',
      firstName: 'Ad',
      lastName: 'Soyad',
      classYear: '2. sınıf',
      department: 'Örnek Bölüm',
      email: 'ornek@example.com',
      phone: '+90 000 000 00 00',
    );

    test('boş başlar; her gönderim yeni kimlikli yeni kayıttır', () async {
      final repository = MockJoinApplicationRepository(
        _sourceOf({}),
        clock: clock,
      );

      expect((await repository.fetchApplications()).dataOrNull, isEmpty);

      final first = await repository.submitApplication(application);
      final second = await repository.submitApplication(application);

      expect(first.dataOrNull!.id, isNot('disaridan-gelen-kimlik'));
      expect(first.dataOrNull!.id, isNot(second.dataOrNull!.id));
      expect(first.dataOrNull!.createdAt, now);
      expect((await repository.fetchApplications()).dataOrNull, hasLength(2));
    });

    test('en yeni başvuru önce gelir; silinen listeden çıkar', () async {
      final repository = MockJoinApplicationRepository(
        _sourceOf({}),
        clock: clock,
      );
      final older = (await repository.submitApplication(
        application,
      )).dataOrNull!;
      clock.advance(const Duration(minutes: 5));
      final newer = (await repository.submitApplication(
        application,
      )).dataOrNull!;

      final listed = (await repository.fetchApplications()).dataOrNull!;

      expect(listed.map((a) => a.id), [newer.id, older.id]);

      await repository.softDeleteApplication(newer.id);

      expect(
        (await repository.fetchApplications()).dataOrNull!.map((a) => a.id),
        [older.id],
      );
    });
  });

  group('fetchDeleted* (D-10 · #59)', () {
    test(
      'MockProjectRepository: softDelete → fetchDeleted → restore, deletedAt '
      'azalan ve null en sonda',
      () async {
        final repository = MockProjectRepository(
          _sourceOf({
            'projects': [
              _project('p01', order: 1),
              _project('p02', order: 2),
              _project('p-null-date', order: 3, deleted: true),
            ],
          }),
          clock: clock,
        );

        await repository.softDeleteProject('p01');
        clock.advance(const Duration(minutes: 10));
        await repository.softDeleteProject('p02');

        expect((await repository.fetchProjects()).dataOrNull, isEmpty);

        final deleted = (await repository.fetchDeletedProjects()).dataOrNull!;
        expect(deleted.map((p) => p.id), ['p02', 'p01', 'p-null-date']);
        expect(deleted.first.isDeleted, isTrue);
        expect(deleted.first.deletedAt, now.add(const Duration(minutes: 10)));
        expect(deleted.first.deletedBy, MockCollection.mockAdminId);

        await repository.restoreProject('p02');
        expect(
          (await repository.fetchProjects()).dataOrNull!.map((p) => p.id),
          ['p02'],
        );
        expect(
          (await repository.fetchDeletedProjects()).dataOrNull!.map(
            (p) => p.id,
          ),
          ['p01', 'p-null-date'],
        );
      },
    );

    test(
      'MockProjectRepository: assets/mock/projects.json içindeki silinmiş '
      'kayıt fetchDeletedProjects ile gelir',
      () async {
        final source = MockDataSource(
          (name) async => readRepoFile('assets/mock/$name.json'),
        );
        final repository = MockProjectRepository(source, clock: clock);

        final deleted = (await repository.fetchDeletedProjects()).dataOrNull!;

        expect(deleted, isNotEmpty);
        expect(deleted.every((p) => p.isDeleted), isTrue);
      },
    );

    test(
      'MockEventRepository: softDelete → fetchDeleted → restore ve deletedAt '
      'azalan sıra',
      () async {
        final repository = MockEventRepository(
          _sourceOf({
            'events': [
              {
                'id': 'e01',
                FirestoreFields.name: 'İlk',
                FirestoreFields.eventTime: '2026-01-01T10:00:00Z',
              },
              {
                'id': 'e02',
                FirestoreFields.name: 'İkinci',
                FirestoreFields.eventTime: '2026-02-01T10:00:00Z',
              },
            ],
          }),
          clock: clock,
        );

        await repository.softDeleteEvent('e01');
        clock.advance(const Duration(minutes: 5));
        await repository.softDeleteEvent('e02');

        expect((await repository.fetchEvents()).dataOrNull, isEmpty);
        final deleted = (await repository.fetchDeletedEvents()).dataOrNull!;
        expect(deleted.map((e) => e.id), ['e02', 'e01']);
        expect(deleted.first.isDeleted, isTrue);
        expect(deleted.first.deletedAt, isNotNull);
        expect(deleted.first.deletedBy, MockCollection.mockAdminId);

        await repository.restoreEvent('e01');
        expect(
          (await repository.fetchEvents()).dataOrNull!.map((e) => e.id),
          ['e01'],
        );
        expect(
          (await repository.fetchDeletedEvents()).dataOrNull!.map((e) => e.id),
          ['e02'],
        );
      },
    );

    test(
      'MockMemberRepository: aktif ve pasif silinmiş üyeler birlikte, '
      'deletedAt azalan gelir',
      () async {
        final repository = MockMemberRepository(
          _sourceOf({
            'members': [
              {
                'id': 'm-aktif',
                FirestoreFields.name: 'Aktif Üye',
                FirestoreFields.displayOrder: 1,
                FirestoreFields.isActive: true,
              },
              {
                'id': 'm-pasif',
                FirestoreFields.name: 'Pasif Üye',
                FirestoreFields.displayOrder: 2,
                FirestoreFields.isActive: false,
              },
            ],
          }),
          clock: clock,
        );

        await repository.softDeleteMember('m-aktif');
        clock.advance(const Duration(minutes: 5));
        await repository.softDeleteMember('m-pasif');

        expect(
          (await repository.fetchMembers(includeInactive: true)).dataOrNull,
          isEmpty,
        );
        final deleted = (await repository.fetchDeletedMembers()).dataOrNull!;
        expect(deleted.map((m) => m.id), ['m-pasif', 'm-aktif']);
        expect(deleted.first.isActive, isFalse);
        expect(deleted.first.isDeleted, isTrue);
        expect(deleted.first.deletedAt, isNotNull);
        expect(deleted.first.deletedBy, MockCollection.mockAdminId);

        await repository.restoreMember('m-pasif');
        expect(
          (await repository.fetchDeletedMembers()).dataOrNull!.map((m) => m.id),
          ['m-aktif'],
        );
        expect(
          (await repository.fetchMembers(
            includeInactive: true,
          )).dataOrNull!.map((m) => m.id),
          ['m-pasif'],
        );
      },
    );

    test(
      'MockGalleryRepository: softDelete → fetchDeleted → restore ve deletedAt '
      'azalan sıra',
      () async {
        final repository = MockGalleryRepository(
          _sourceOf({
            'gallery': [
              {
                'id': 'g01',
                FirestoreFields.imagePath: 'gallery/g01/a.jpg',
                FirestoreFields.displayOrder: 1,
              },
              {
                'id': 'g02',
                FirestoreFields.imagePath: 'gallery/g02/b.jpg',
                FirestoreFields.displayOrder: 2,
              },
            ],
          }),
          clock: clock,
        );

        await repository.softDeleteGalleryItem('g01');
        clock.advance(const Duration(minutes: 5));
        await repository.softDeleteGalleryItem('g02');

        expect((await repository.fetchGallery()).dataOrNull, isEmpty);
        final deleted =
            (await repository.fetchDeletedGalleryItems()).dataOrNull!;
        expect(deleted.map((g) => g.id), ['g02', 'g01']);
        expect(deleted.first.isDeleted, isTrue);
        expect(deleted.first.deletedAt, isNotNull);
        expect(deleted.first.deletedBy, MockCollection.mockAdminId);

        await repository.restoreGalleryItem('g01');
        expect(
          (await repository.fetchGallery()).dataOrNull!.map((g) => g.id),
          ['g01'],
        );
        expect(
          (await repository.fetchDeletedGalleryItems()).dataOrNull!.map(
            (g) => g.id,
          ),
          ['g02'],
        );
      },
    );

    test(
      'MockJoinApplicationRepository: softDelete → fetchDeleted → restore ve '
      'deletedAt azalan sıra',
      () async {
        const sample = JoinApplicationModel(
          firstName: 'Ad',
          lastName: 'Soyad',
          classYear: '2. sınıf',
          department: 'Bilgisayar Mühendisliği',
          email: 'ornek@example.com',
          phone: '+905550000000',
        );
        final repository = MockJoinApplicationRepository(
          _sourceOf({}),
          clock: clock,
        );
        final first = (await repository.submitApplication(sample)).dataOrNull!;
        final second = (await repository.submitApplication(sample)).dataOrNull!;

        await repository.softDeleteApplication(first.id);
        clock.advance(const Duration(minutes: 5));
        await repository.softDeleteApplication(second.id);

        expect((await repository.fetchApplications()).dataOrNull, isEmpty);
        final deleted =
            (await repository.fetchDeletedApplications()).dataOrNull!;
        expect(deleted.map((a) => a.id), [second.id, first.id]);
        expect(deleted.first.isDeleted, isTrue);
        expect(deleted.first.deletedAt, isNotNull);
        expect(deleted.first.deletedBy, MockCollection.mockAdminId);

        await repository.restoreApplication(first.id);
        expect(
          (await repository.fetchApplications()).dataOrNull!.map((a) => a.id),
          [first.id],
        );
        expect(
          (await repository.fetchDeletedApplications()).dataOrNull!.map(
            (a) => a.id,
          ),
          [second.id],
        );
      },
    );

    test(
      'MockJoinApplicationRepository.compare en yeni önce, null createdAt sona',
      () {
        JoinApplicationModel app(String id, DateTime? createdAt) =>
            JoinApplicationModel(
              id: id,
              firstName: 'Örnek',
              lastName: 'Başvuran',
              classYear: '2. sınıf',
              department: 'Bilgisayar Mühendisliği',
              email: 'ornek@example.com',
              phone: '+905321234567',
              createdAt: createdAt,
            );

        final items = [
          app('null-1', null),
          app('eski', DateTime.utc(2026, 10, 2)),
          app('null-2', null),
          app('yeni', DateTime.utc(2026, 10, 5)),
        ]..sort(MockJoinApplicationRepository.compare);

        expect(items.map((a) => a.id).toList(), [
          'yeni',
          'eski',
          'null-1',
          'null-2',
        ]);
        expect(
          MockJoinApplicationRepository.compare(
            app('a', null),
            app('b', null),
          ),
          0,
        );
      },
    );
  });
}
