import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  group('FirestorePayloads.create', () {
    test(
      'ortak alanları atıp BaseFieldsPayload.create değerlerini ekler',
      () {
        final source = <String, Object?>{
          FirestoreFields.name: 'Proje A',
          FirestoreFields.createdAt: 'eski-zaman',
          FirestoreFields.updatedAt: 'eski-guncelleme',
          FirestoreFields.createdBy: 'sahte-yazar',
          FirestoreFields.isDeleted: true,
          FirestoreFields.deletedAt: 'eski-silinme',
          FirestoreFields.deletedBy: 'eski-silen',
        };

        final payload = FirestorePayloads.create(source);

        expect(payload[FirestoreFields.name], 'Proje A');
        expect(payload[FirestoreFields.createdAt], isA<FieldValue>());
        expect(payload[FirestoreFields.updatedAt], isA<FieldValue>());
        expect(payload[FirestoreFields.isDeleted], isFalse);
        expect(payload.containsKey(FirestoreFields.deletedAt), isTrue);
        expect(payload[FirestoreFields.deletedAt], isNull);
        expect(payload.containsKey(FirestoreFields.deletedBy), isTrue);
        expect(payload[FirestoreFields.deletedBy], isNull);
        expect(payload.containsKey(FirestoreFields.createdBy), isFalse);
        // Kaynak harita değiştirilmez.
        expect(source[FirestoreFields.isDeleted], isTrue);
      },
    );

    test('createdBy verilince yüke ekler', () {
      final payload = FirestorePayloads.create(
        {FirestoreFields.name: 'Proje A'},
        createdBy: 'admin-1',
      );

      expect(payload[FirestoreFields.createdBy], 'admin-1');
    });
  });

  group('FirestorePayloads.update', () {
    test('ortak alanları çıkarır ve updatedAt eklemez', () {
      final payload = FirestorePayloads.update({
        FirestoreFields.name: 'Yeni Ad',
        FirestoreFields.createdAt: '2026-01-01',
        FirestoreFields.updatedAt: '2026-01-02',
        FirestoreFields.createdBy: 'admin-1',
        FirestoreFields.isDeleted: false,
        FirestoreFields.deletedAt: '2026-01-03',
        FirestoreFields.deletedBy: 'admin-2',
      });

      expect(payload, {FirestoreFields.name: 'Yeni Ad'});
    });

    test('clearable anahtarı yoksa null yazar, varsa değerini korur', () {
      final payload = FirestorePayloads.update(
        {
          FirestoreFields.name: 'Üye',
          FirestoreFields.description: 'Kısa tanıtım',
        },
        clearable: {
          FirestoreFields.imagePath,
          FirestoreFields.description,
        },
      );

      expect(payload.containsKey(FirestoreFields.imagePath), isTrue);
      expect(payload[FirestoreFields.imagePath], isNull);
      expect(payload[FirestoreFields.description], 'Kısa tanıtım');
    });
  });
}
