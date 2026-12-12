import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../helpers/repo_sources.dart';

void main() {
  final instant = DateTime.utc(2026, 10, 8, 20, 15);

  group('ClubInfoModel', () {
    test('fromJson alanları okur; eksik alanlar varsayılanı alır', () {
      final model = ClubInfoModel.fromJson(const {
        FirestoreFields.memberCount: 48,
        FirestoreFields.isApplicationOpen: true,
      });

      expect(model.memberCount, 48);
      expect(model.activeMemberCount, 0);
      expect(model.isApplicationOpen, isTrue);
      expect(model.logoPath, isNull);
      expect(model.contactEmail, isNull);
      expect(model.instagramUrl, isNull);
      expect(model.whatsappUrl, isNull);
      expect(model.youtubeUrl, isNull);
      expect(model.linkedinUrl, isNull);
      expect(model.nsosyalUrl, isNull);
    });

    test('iletişim ve sosyal medya alanları fromJson / toJson gidiş-dönüş '
        'korunur', () {
      const json = <String, Object?>{
        FirestoreFields.memberCount: 48,
        FirestoreFields.activeMemberCount: 21,
        FirestoreFields.projectCount: 3,
        FirestoreFields.isApplicationOpen: true,
        FirestoreFields.contactEmail: 'iletisim@example.com',
        FirestoreFields.instagramUrl: 'https://instagram.com/ornek',
        FirestoreFields.whatsappUrl: 'https://wa.me/905550000000',
        FirestoreFields.youtubeUrl: 'https://youtube.com/@ornek',
        FirestoreFields.linkedinUrl: 'https://linkedin.com/company/ornek',
        FirestoreFields.nsosyalUrl: 'https://nsosyal.com/ornek',
      };

      final model = ClubInfoModel.fromJson(json);
      final encoded = model.toJson();

      expect(model.contactEmail, 'iletisim@example.com');
      expect(model.instagramUrl, 'https://instagram.com/ornek');
      expect(model.whatsappUrl, 'https://wa.me/905550000000');
      expect(model.youtubeUrl, 'https://youtube.com/@ornek');
      expect(model.linkedinUrl, 'https://linkedin.com/company/ornek');
      expect(model.nsosyalUrl, 'https://nsosyal.com/ornek');
      expect(ClubInfoModel.fromJson(encoded), model);
    });

    test('copyWith clear* bayrakları ilgili alanı null yapar ve eşitlik '
        'yeni alanları kapsar', () {
      const base = ClubInfoModel(
        logoPath: 'club/main/a.jpg',
        contactEmail: 'iletisim@example.com',
        instagramUrl: 'https://instagram.com/ornek',
        whatsappUrl: 'https://wa.me/905550000000',
        youtubeUrl: 'https://youtube.com/@ornek',
        linkedinUrl: 'https://linkedin.com/company/ornek',
        nsosyalUrl: 'https://nsosyal.com/ornek',
      );

      expect(base.copyWith(clearLogoPath: true).logoPath, isNull);
      expect(base.copyWith(memberCount: 3).logoPath, 'club/main/a.jpg');
      expect(base.copyWith(clearContactEmail: true).contactEmail, isNull);
      expect(base.copyWith(clearInstagramUrl: true).instagramUrl, isNull);
      expect(base.copyWith(clearWhatsappUrl: true).whatsappUrl, isNull);
      expect(base.copyWith(clearYoutubeUrl: true).youtubeUrl, isNull);
      expect(base.copyWith(clearLinkedinUrl: true).linkedinUrl, isNull);
      expect(base.copyWith(clearNsosyalUrl: true).nsosyalUrl, isNull);

      expect(base, isNot(base.copyWith(contactEmail: 'baska@example.com')));
      expect(base, isNot(base.copyWith(clearInstagramUrl: true)));
      expect(base, isNot(base.copyWith(clearWhatsappUrl: true)));
      expect(base, isNot(base.copyWith(clearYoutubeUrl: true)));
      expect(base, isNot(base.copyWith(clearLinkedinUrl: true)));
      expect(base, isNot(base.copyWith(clearNsosyalUrl: true)));
    });

    test(
      'assets/mock/club_info.json iletişim ve sosyal medya alanlarıyla okunur',
      () {
        final json = readRepoJson('assets/mock/club_info.json');

        final model = ClubInfoModel.fromJson(json);

        expect(model.memberCount, greaterThan(0));
        expect(model.contactEmail, isNotEmpty);
        expect(model.instagramUrl, isNotEmpty);
        expect(model.whatsappUrl, isNotEmpty);
        expect(model.youtubeUrl, isNotEmpty);
        expect(model.linkedinUrl, isNotEmpty);
        expect(model.nsosyalUrl, isNotEmpty);
      },
    );
  });

  group('ProjectModel', () {
    test("kimlik JSON'dan değil parametreden gelir ve JSON'a yazılmaz", () {
      final model = ProjectModel.fromJson(const {
        'id': 'veri-icindeki-kimlik',
        FirestoreFields.name: 'Örnek',
        FirestoreFields.status: 'completed',
        FirestoreFields.tags: ['Robotik'],
      }, id: 'p01');

      expect(model.id, 'p01');
      expect(model.status, ProjectStatus.completed);
      expect(model.tags, ['Robotik']);
      expect(model.toJson().containsKey('id'), isFalse);
    });

    test('ISO-8601 zaman dizgisi UTC ana çevrilir', () {
      final model = ProjectModel.fromJson(const {
        FirestoreFields.name: 'Örnek',
        FirestoreFields.createdAt: '2026-10-08T20:15:00Z',
      }, id: 'p01');

      expect(model.createdAt, instant);
    });

    test('bilinmeyen durum değeri ayrıştırma hatasıdır', () {
      expect(
        () => ProjectModel.fromJson(const {
          FirestoreFields.name: 'Örnek',
          FirestoreFields.status: 'bilinmeyen',
        }, id: 'p01'),
        throwsA(anything),
      );
    });

    test(
      'isLive silinmiş kayıtta false; clearDeletion silme izini temizler',
      () {
        final deleted = ProjectModel(
          name: 'Örnek',
          isDeleted: true,
          deletedAt: instant,
          deletedBy: 'yonetici',
        );

        expect(deleted.isLive, isFalse);

        final restored = deleted.copyWith(
          isDeleted: false,
          clearDeletion: true,
        );

        expect(restored.isLive, isTrue);
        expect(restored.deletedAt, isNull);
        expect(restored.deletedBy, isNull);
      },
    );
  });

  group('EventModel', () {
    test('gömülü görseller ayrıştırılır ve geri yazılır', () {
      final model = EventModel.fromJson(const {
        FirestoreFields.name: 'Örnek',
        FirestoreFields.eventTime: '2026-10-08T20:15:00Z',
        FirestoreFields.images: [
          {
            FirestoreFields.path: 'events/e01/a.jpg',
            FirestoreFields.title: 'A',
          },
        ],
      }, id: 'e01');

      expect(model.images.single.path, 'events/e01/a.jpg');
      expect(model.images.single.title, 'A');

      final images = model.toJson()[FirestoreFields.images]! as List<Object?>;

      expect(
        (images.single! as Map<String, Object?>)[FirestoreFields.path],
        'events/e01/a.jpg',
      );
    });

    test('etkinlik anı zorunludur', () {
      expect(
        () => EventModel.fromJson(const {
          FirestoreFields.name: 'Örnek',
        }, id: 'e01'),
        throwsA(anything),
      );
    });

    test('isUpcomingAt etkinlik anını verilen anla karşılaştırır', () {
      final model = EventModel(name: 'Örnek', eventTime: instant);

      expect(
        model.isUpcomingAt(instant.subtract(const Duration(minutes: 1))),
        isTrue,
      );
      expect(model.isUpcomingAt(instant), isFalse);
      expect(
        model.isUpcomingAt(instant.add(const Duration(minutes: 1))),
        isFalse,
      );
    });
  });

  group('MemberModel · GalleryItemModel · JoinApplicationModel', () {
    test('üye varsayılan olarak aktiftir', () {
      final model = MemberModel.fromJson(const {
        FirestoreFields.name: 'Örnek Üye',
      }, id: 'm01');

      expect(model.isActive, isTrue);
      expect(model.title, isEmpty);
    });

    test('galeri kaydında görsel yolu zorunludur', () {
      expect(
        () => GalleryItemModel.fromJson(const {
          FirestoreFields.title: 'Örnek',
        }, id: 'g01'),
        throwsA(anything),
      );
    });

    test("başvuru gidiş-dönüşte aynı kalır; boş tanıtım JSON'a yazılmaz", () {
      const model = JoinApplicationModel(
        id: 'b01',
        firstName: 'Ad',
        lastName: 'Soyad',
        classYear: '2. sınıf',
        department: 'Örnek Bölüm',
        email: 'ornek@example.com',
        phone: '+90 000 000 00 00',
        kvkkAccepted: true,
        kvkkVersion: 'taslak',
      );
      final json = model.toJson();

      expect(json.containsKey(FirestoreFields.about), isFalse);
      expect(json[FirestoreFields.kvkkAccepted], isTrue);
      expect(json[FirestoreFields.kvkkVersion], 'taslak');
      expect(JoinApplicationModel.fromJson(json, id: 'b01'), model);
    });

    test('eski başvuru kaydında KVKK alanları yoksa false / null okunur ve '
        'eşitlik ile copyWith yeni alanları kapsar', () {
      final legacy = JoinApplicationModel.fromJson(const {
        FirestoreFields.firstName: 'Ad',
        FirestoreFields.lastName: 'Soyad',
        FirestoreFields.classYear: '2. sınıf',
        FirestoreFields.department: 'Örnek Bölüm',
        FirestoreFields.email: 'ornek@example.com',
        FirestoreFields.phone: '+905550000000',
      }, id: 'b02');

      expect(legacy.kvkkAccepted, isFalse);
      expect(legacy.kvkkVersion, isNull);

      final withConsent = legacy.copyWith(
        kvkkAccepted: true,
        kvkkVersion: '2026-12-10',
      );
      expect(withConsent.kvkkAccepted, isTrue);
      expect(withConsent.kvkkVersion, '2026-12-10');
      expect(withConsent, isNot(equals(legacy)));
      expect(
        withConsent,
        isNot(equals(withConsent.copyWith(kvkkVersion: 'taslak'))),
      );
      expect(
        withConsent.copyWith(clearKvkkVersion: true).kvkkVersion,
        isNull,
      );
    });
  });
}
