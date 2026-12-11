import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_project_form_state.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_project_form_view_model.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_project_repository.dart';

final _createdAt = DateTime.utc(2026, 9, 1, 9);

final _existingProjects = [
  ProjectModel(
    id: 'p1',
    name: 'Otonom Araç',
    description: 'Açıklama',
    imagePath: 'projects/p1/hero.jpg',
    tags: const ['Robotik', 'Otonom'],
    displayOrder: 1,
    createdAt: _createdAt,
    createdBy: 'admin-1',
  ),
  const ProjectModel(
    id: 'p2',
    name: 'Web Sitesi',
    tags: ['Web'],
    status: ProjectStatus.completed,
    displayOrder: 4,
  ),
];

void main() {
  late FakeProjectRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeProjectRepository(FirebaseSuccess(_existingProjects));
    GetIt.I.registerSingleton<ProjectRepository>(fake);
    container = ProviderContainer()
      ..listen(adminProjectFormViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  group('AdminProjectFormViewModel · load', () {
    test(
      'eklemede suggestedOrder en büyük sıra + 1 olur; boş listede 0',
      () async {
        final notifier = container.read(
          adminProjectFormViewModelProvider.notifier,
        );

        await notifier.load();
        var state = container.read(adminProjectFormViewModelProvider);
        expect(state.original, isNull);
        expect(state.suggestedOrder, 5);
        expect(state.tags, isEmpty);
        expect(state.status, ProjectStatus.active);
        expect(state.isLoading, isFalse);

        // Boş listede önerilen sıra 0.
        fake.result = const FirebaseSuccess([]);
        await notifier.load();
        state = container.read(adminProjectFormViewModelProvider);
        expect(state.suggestedOrder, 0);
      },
    );

    test(
      'düzenlemede kaydı kimlikle bulur, etiket ve durumu doldurur',
      () async {
        await container
            .read(adminProjectFormViewModelProvider.notifier)
            .load(id: 'p2');

        final state = container.read(adminProjectFormViewModelProvider);
        expect(state.original, _existingProjects[1]);
        expect(state.tags, const ['Web']);
        expect(state.status, ProjectStatus.completed);
        expect(state.isNotFound, isFalse);
        expect(state.isLoadError, isFalse);
      },
    );

    test(
      'eklemede draftId newProjectId ile ayrılır, ikinci load değiştirmez',
      () async {
        final notifier = container.read(
          adminProjectFormViewModelProvider.notifier,
        );

        await notifier.load();
        expect(
          container.read(adminProjectFormViewModelProvider).draftId,
          fake.nextId,
        );
        expect(fake.newIdCount, 1);

        final firstId = fake.nextId;
        fake.nextId = 'proje-baska';
        await notifier.load();
        expect(
          container.read(adminProjectFormViewModelProvider).draftId,
          firstId,
        );
        expect(fake.newIdCount, 1);
      },
    );

    test('düzenlemede draftId ve imagePath kayıttan gelir', () async {
      await container
          .read(adminProjectFormViewModelProvider.notifier)
          .load(id: 'p1');

      final state = container.read(adminProjectFormViewModelProvider);
      expect(state.draftId, 'p1');
      expect(state.imagePath, 'projects/p1/hero.jpg');
      expect(fake.newIdCount, 0);
    });

    test('bilinmeyen veya silinmiş kimlikte isNotFound true olur', () async {
      await container
          .read(adminProjectFormViewModelProvider.notifier)
          .load(id: 'silinmis-p4');

      final state = container.read(adminProjectFormViewModelProvider);
      expect(state.isNotFound, isTrue);
      expect(state.original, isNull);
    });

    test('okuma hatasında isLoadError true olur', () async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);

      await container
          .read(adminProjectFormViewModelProvider.notifier)
          .load(id: 'p1');

      final state = container.read(adminProjectFormViewModelProvider);
      expect(state.isLoadError, isTrue);
      expect(state.isLoading, isFalse);
    });
  });

  group('AdminProjectFormViewModel · etiket ve durum', () {
    test('addTag kırpar, yinelemeyi Türkçe küçük harfle yok sayar ve '
        'sınırları uygular', () {
      final notifier = container.read(
        adminProjectFormViewModelProvider.notifier,
      );

      // Boş metin yok sayılır.
      expect(notifier.addTag('   '), isFalse);
      expect(container.read(adminProjectFormViewModelProvider).tags, isEmpty);
      expect(container.read(adminProjectFormViewModelProvider).errors, isEmpty);

      // Geçerli etiket eklenir (büyük/küçük harf korunur).
      expect(notifier.addTag('  Robotik '), isTrue);
      expect(
        container.read(adminProjectFormViewModelProvider).tags,
        const ['Robotik'],
      );

      // Aynı etiket (farklı harf büyüklüğü, Türkçe İ/i dahil) eklenmez, hata yok.
      expect(notifier.addTag('robotik'), isFalse);
      expect(notifier.addTag('ROBOTİK'), isFalse);
      expect(
        container.read(adminProjectFormViewModelProvider).tags,
        const ['Robotik'],
      );
      expect(container.read(adminProjectFormViewModelProvider).errors, isEmpty);

      // Uzunluk sınırı aşımı → tooLong.
      expect(notifier.addTag('a' * (Limits.tagMaxLength + 1)), isFalse);
      expect(
        container
            .read(adminProjectFormViewModelProvider)
            .errors[AdminProjectField.tags],
        FormFieldError.tooLong,
      );

      // clearError hatayı kaldırır.
      notifier.clearError(AdminProjectField.tags);
      expect(container.read(adminProjectFormViewModelProvider).errors, isEmpty);

      // 10 etikete kadar eklenir, 11. limitExceeded verir.
      for (var i = 2; i <= Limits.tagsMaxCount; i++) {
        expect(notifier.addTag('Etiket $i'), isTrue);
      }
      expect(
        container.read(adminProjectFormViewModelProvider).tags.length,
        Limits.tagsMaxCount,
      );
      expect(notifier.addTag('OnBirinci'), isFalse);
      expect(
        container
            .read(adminProjectFormViewModelProvider)
            .errors[AdminProjectField.tags],
        FormFieldError.limitExceeded,
      );

      // removeTag etiketi siler ve sınırı açar.
      notifier.removeTag('Robotik');
      expect(
        container.read(adminProjectFormViewModelProvider).tags,
        isNot(contains('Robotik')),
      );
      expect(container.read(adminProjectFormViewModelProvider).errors, isEmpty);
    });

    test('setStatus durumu değiştirir', () {
      container
          .read(adminProjectFormViewModelProvider.notifier)
          .setStatus(ProjectStatus.completed);
      expect(
        container.read(adminProjectFormViewModelProvider).status,
        ProjectStatus.completed,
      );
    });
  });

  group('AdminProjectFormViewModel · kapak görseli', () {
    test('setImagePath yolu yazar, null kaldırır', () {
      final notifier = container.read(
        adminProjectFormViewModelProvider.notifier,
      )..setImagePath('projects/proje-taslak/kapak.png');
      expect(
        container.read(adminProjectFormViewModelProvider).imagePath,
        'projects/proje-taslak/kapak.png',
      );

      notifier.setImagePath(null);
      expect(
        container.read(adminProjectFormViewModelProvider).imagePath,
        isNull,
      );
    });
  });

  group('AdminProjectFormViewModel · save', () {
    test(
      'boş ad ve bozuk sıra doğrulama hatası verir, repository çağrılmaz',
      () async {
        final notifier = container.read(
          adminProjectFormViewModelProvider.notifier,
        );

        await notifier.save(
          name: ' ',
          description: 'x' * (Limits.longTextMaxLength + 1),
          displayOrder: 'abc',
        );

        var state = container.read(adminProjectFormViewModelProvider);
        expect(state.errors, const {
          AdminProjectField.name: FormFieldError.required,
          AdminProjectField.description: FormFieldError.tooLong,
          AdminProjectField.displayOrder: FormFieldError.invalidFormat,
        });
        expect(fake.createdItems, isEmpty);

        // Sıra aralık dışı.
        await notifier.save(
          name: 'Geçerli Ad',
          description: '',
          displayOrder: '${Limits.displayOrderMax + 1}',
        );
        state = container.read(adminProjectFormViewModelProvider);
        expect(
          state.errors[AdminProjectField.displayOrder],
          FormFieldError.limitExceeded,
        );
        expect(fake.createdItems, isEmpty);
      },
    );

    test(
      'yeni proje draftId kimliğiyle createProject ile oluşur; değerler '
      'kırpılır, görsel/etiket/durum/sıra gider',
      () async {
        final notifier = container.read(
          adminProjectFormViewModelProvider.notifier,
        );
        await notifier.load();
        notifier
          ..addTag('Otonom')
          ..setStatus(ProjectStatus.completed)
          ..setImagePath('projects/proje-taslak/kapak.png');

        await notifier.save(
          name: '  Yeni Proje  ',
          description: '  Açıklama  ',
          displayOrder: ' 5 ',
        );

        final state = container.read(adminProjectFormViewModelProvider);
        expect(state.isSaving, isFalse);
        expect(state.isError, isFalse);
        expect(state.saved?.id, state.draftId);
        expect(fake.savedItems, isEmpty);
        expect(fake.createdItems, hasLength(1));

        final sent = fake.createdItems.single;
        expect(sent.id, state.draftId);
        expect(sent.id, fake.nextId);
        expect(sent.imagePath, 'projects/proje-taslak/kapak.png');
        expect(sent.name, 'Yeni Proje');
        expect(sent.description, 'Açıklama');
        expect(sent.tags, const ['Otonom']);
        expect(sent.status, ProjectStatus.completed);
        expect(sent.displayOrder, 5);
      },
    );

    test('düzenlemede id, imagePath, createdAt ve createdBy korunur', () async {
      final notifier = container.read(
        adminProjectFormViewModelProvider.notifier,
      );
      await notifier.load(id: 'p1');

      await notifier.save(
        name: 'Güncel Otonom Araç',
        description: '',
        displayOrder: '2',
      );

      final sent = fake.savedItems.single;
      expect(sent.id, 'p1');
      expect(sent.name, 'Güncel Otonom Araç');
      expect(sent.description, isEmpty);
      expect(sent.imagePath, 'projects/p1/hero.jpg');
      expect(sent.createdAt, _createdAt);
      expect(sent.createdBy, 'admin-1');
      expect(sent.tags, const ['Robotik', 'Otonom']);
      expect(sent.displayOrder, 2);
    });

    test('düzenlemede kaldırılan görsel kayıtta null olur', () async {
      final notifier = container.read(
        adminProjectFormViewModelProvider.notifier,
      );
      await notifier.load(id: 'p1');
      notifier.setImagePath(null);

      await notifier.save(
        name: 'Otonom Araç',
        description: '',
        displayOrder: '1',
      );

      final sent = fake.savedItems.single;
      expect(sent.id, 'p1');
      expect(sent.imagePath, isNull);
      expect(sent.createdBy, 'admin-1');
    });

    test(
      'createProject hatasında isError true olur ve saved null kalır',
      () async {
        fake.createResult = const FirebaseFailure(FirestoreError.unavailable);
        final notifier = container.read(
          adminProjectFormViewModelProvider.notifier,
        );
        await notifier.load();

        await notifier.save(
          name: 'Örnek Proje',
          description: '',
          displayOrder: '0',
        );

        final state = container.read(adminProjectFormViewModelProvider);
        expect(state.isError, isTrue);
        expect(state.isSaving, isFalse);
        expect(state.saved, isNull);
      },
    );

    test('kaydetme sürerken ikinci save çağrısı yok sayılır', () async {
      final completer = Completer<FirestoreResult<ProjectModel>>();
      fake.createPending = completer;
      final notifier = container.read(
        adminProjectFormViewModelProvider.notifier,
      );

      final first = notifier.save(
        name: 'Örnek Proje',
        description: '',
        displayOrder: '0',
      );
      expect(
        container.read(adminProjectFormViewModelProvider).isSaving,
        isTrue,
      );

      final second = notifier.save(
        name: 'Örnek Proje',
        description: '',
        displayOrder: '0',
      );
      expect(fake.createdItems, hasLength(1));

      completer.complete(FirebaseSuccess(fake.createdItems.single));
      await Future.wait([first, second]);

      expect(fake.createdItems, hasLength(1));
      expect(
        container.read(adminProjectFormViewModelProvider).saved,
        isNotNull,
      );
    });

    test('kaydetme sürerken container kapanırsa hata fırlatmaz', () async {
      final completer = Completer<FirestoreResult<ProjectModel>>();
      fake.createPending = completer;

      final future = container
          .read(adminProjectFormViewModelProvider.notifier)
          .save(name: 'Örnek Proje', description: '', displayOrder: '0');
      container.dispose();
      completer.complete(FirebaseSuccess(fake.createdItems.single));

      await expectLater(future, completes);
    });
  });
}
