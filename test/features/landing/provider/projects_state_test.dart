import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/provider/projects_state.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  const projectAutonomous = ProjectModel(
    id: 'p1',
    name: 'Otonom Araç',
    description: 'İstanbul parkuru için engel algılayan araç.',
    tags: ['Robotik', 'Otonom'],
    displayOrder: 1,
  );
  const projectHealth = ProjectModel(
    id: 'p2',
    name: 'ISPARTA Görüntü Analizi',
    description: 'Sağlık alanında yapay zekâ destekli teşhis.',
    tags: ['Yapay Zekâ', 'Sağlık'],
    displayOrder: 2,
  );
  const projectWeb = ProjectModel(
    id: 'p3',
    name: 'Kulüp Web Sitesi',
    description: 'İHA ve robotik projelerini tanıtan web uygulaması.',
    tags: ['Web', 'Robotik'],
    status: ProjectStatus.completed,
    displayOrder: 3,
  );

  group('ProjectsState', () {
    test('varsayılan değerlerle oluşur', () {
      const state = ProjectsState();

      expect(state.projects, isEmpty);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(state.selectedTag, isNull);
      expect(state.query, isEmpty);
      expect(state.tags, isEmpty);
      expect(state.visibleProjects, isEmpty);
      expect(state.hasActiveFilter, isFalse);
    });

    test(
      'copyWith her alanı tek başına günceller ve clearSelectedTag çalışır',
      () {
        const base = ProjectsState(
          projects: [projectAutonomous],
          isFetching: true,
          isError: true,
          selectedTag: 'Robotik',
          query: 'otonom',
        );

        final withProjects = base.copyWith(projects: const []);
        expect(withProjects.projects, isEmpty);
        expect(withProjects.isFetching, isTrue);
        expect(withProjects.isError, isTrue);
        expect(withProjects.selectedTag, 'Robotik');
        expect(withProjects.query, 'otonom');

        final withFetching = base.copyWith(isFetching: false);
        expect(withFetching.isFetching, isFalse);
        expect(withFetching.projects, [projectAutonomous]);

        final withError = base.copyWith(isError: false);
        expect(withError.isError, isFalse);
        expect(withError.isFetching, isTrue);

        final withTag = base.copyWith(selectedTag: 'Web');
        expect(withTag.selectedTag, 'Web');
        expect(withTag.query, 'otonom');

        final clearedTag = base.copyWith(clearSelectedTag: true);
        expect(clearedTag.selectedTag, isNull);
        expect(clearedTag.query, 'otonom');

        final withQuery = base.copyWith(query: 'web');
        expect(withQuery.query, 'web');
        expect(withQuery.selectedTag, 'Robotik');

        expect(base.copyWith(), base);
      },
    );

    test('props beş alanın tamamını içerir', () {
      const a = ProjectsState(
        projects: [projectAutonomous],
        isFetching: true,
        selectedTag: 'Robotik',
        query: 'araç',
      );
      const same = ProjectsState(
        projects: [projectAutonomous],
        isFetching: true,
        selectedTag: 'Robotik',
        query: 'araç',
      );

      expect(a, same);
      expect(a, isNot(a.copyWith(projects: const [projectWeb])));
      expect(a, isNot(a.copyWith(isFetching: false)));
      expect(a, isNot(a.copyWith(isError: true)));
      expect(a, isNot(a.copyWith(selectedTag: 'Web')));
      expect(a, isNot(a.copyWith(clearSelectedTag: true)));
      expect(a, isNot(a.copyWith(query: 'farklı')));
    });

    test('tags tekil ve Türkçe alfabetik sıradadır', () {
      const turkishTagProject = ProjectModel(
        id: 'p4',
        name: 'Çevre İzleme',
        tags: ['İHA', 'Çevre', 'Işık', 'Robotik'],
      );
      const state = ProjectsState(
        projects: [
          projectAutonomous,
          projectHealth,
          projectWeb,
          turkishTagProject,
        ],
      );

      expect(state.tags, [
        'Çevre',
        'Işık',
        'İHA',
        'Otonom',
        'Robotik',
        'Sağlık',
        'Web',
        'Yapay Zekâ',
      ]);
    });

    test('visibleProjects etiket ve aramaya göre sırayı koruyarak süzer', () {
      const base = ProjectsState(
        projects: [projectAutonomous, projectHealth, projectWeb],
      );

      // Filtre yok → hepsi aynı sırada.
      expect(base.visibleProjects, [
        projectAutonomous,
        projectHealth,
        projectWeb,
      ]);

      // Yalnız etiket.
      expect(base.copyWith(selectedTag: 'Robotik').visibleProjects, [
        projectAutonomous,
        projectWeb,
      ]);

      // Yalnız arama (adda ve açıklamada, baş/son boşluk yok sayılır).
      expect(base.copyWith(query: '  görüntü  ').visibleProjects, [
        projectHealth,
      ]);
      expect(base.copyWith(query: 'engel').visibleProjects, [
        projectAutonomous,
      ]);

      // Etiket + arama birlikte.
      expect(
        base.copyWith(selectedTag: 'Robotik', query: 'tanıtan').visibleProjects,
        [projectWeb],
      );

      // Eşleşme yok.
      expect(
        base.copyWith(selectedTag: 'Web', query: 'engel').visibleProjects,
        isEmpty,
      );
    });

    test('arama Türkçe büyük/küçük harf duyarlıdır (İ/i ve I/ı)', () {
      const base = ProjectsState(
        projects: [projectAutonomous, projectHealth, projectWeb],
      );

      // İSTANBUL ↔ istanbul
      expect(base.copyWith(query: 'İSTANBUL').visibleProjects, [
        projectAutonomous,
      ]);
      expect(base.copyWith(query: 'istanbul').visibleProjects, [
        projectAutonomous,
      ]);
      // I ile başlayan yanlış eşleşme olmamalı ('Istanbul' → 'ıstanbul').
      expect(base.copyWith(query: 'ISTANBUL').visibleProjects, isEmpty);

      // ISPARTA ↔ ısparta
      expect(base.copyWith(query: 'ısparta').visibleProjects, [projectHealth]);
      expect(base.copyWith(query: 'ISPARTA').visibleProjects, [projectHealth]);
      // Noktalı 'isparta' 'ISPARTA' ile eşleşmemeli.
      expect(base.copyWith(query: 'isparta').visibleProjects, isEmpty);

      // İHA ↔ iha
      expect(base.copyWith(query: 'iha').visibleProjects, [projectWeb]);
    });

    test('hasActiveFilter etiket ya da dolu arama varken true döner', () {
      const base = ProjectsState(projects: [projectAutonomous]);

      expect(base.hasActiveFilter, isFalse);
      expect(base.copyWith(query: '   ').hasActiveFilter, isFalse);
      expect(base.copyWith(selectedTag: 'Robotik').hasActiveFilter, isTrue);
      expect(base.copyWith(query: 'araç').hasActiveFilter, isTrue);
      expect(
        base.copyWith(selectedTag: 'Robotik', query: 'araç').hasActiveFilter,
        isTrue,
      );
    });
  });
}
