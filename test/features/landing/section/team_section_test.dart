import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/view/section/team_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/join_panel.dart';
import 'package:gu_teknofest/features/landing/view/widget/member_card.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_external_link.dart';
import 'package:gu_teknofest/product/widget/tf_grid_pattern.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_club_info_repository.dart';
import '../../../fakes/fake_member_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

const _threeMembers = [
  MemberModel(
    id: 'm1',
    name: 'Ayşe Demir',
    title: 'Kulüp Başkanı',
    description: 'Bilgisayar Mühendisliği, 4. sınıf',
    displayOrder: 1,
  ),
  MemberModel(
    id: 'm2',
    name: 'Mehmet Yılmaz',
    title: 'Yazılım Sorumlusu',
    imagePath: 'members/m2/20261001T100001Z_0000000000000001.jpg',
    displayOrder: 2,
  ),
  MemberModel(
    id: 'm3',
    name: 'Zeynep Kaya',
    title: 'Elektronik Sorumlusu',
    description: 'Elektrik-Elektronik Mühendisliği, 3. sınıf',
    displayOrder: 3,
  ),
];

const FirestoreResult<List<MemberModel>> _failure = FirebaseFailure(
  FirestoreError.unavailable,
);

const _clubEmail = 'iletisim@example.com';
const _clubInfoWithEmail = ClubInfoModel(contactEmail: _clubEmail);

void main() {
  late AppLocalizations l10n;
  late FakeMemberRepository fake;
  late FakeClubInfoRepository clubInfoFake;

  setUpAll(() async => l10n = await loadL10n());

  Future<void> registerDependencies(
    FirestoreResult<List<MemberModel>> result, {
    FirestoreResult<ClubInfoModel> clubInfoResult = const FirebaseSuccess(
      _clubInfoWithEmail,
    ),
  }) async {
    await ProjectDependency.reset();
    fake = FakeMemberRepository(result);
    clubInfoFake = FakeClubInfoRepository(clubInfoResult);
    GetIt.I
      ..registerSingleton<MemberRepository>(fake)
      ..registerSingleton<ClubInfoRepository>(clubInfoFake)
      ..registerSingleton<ImageUrlRepository>(const MockImageUrlRepository());
    addTearDown(ProjectDependency.reset);
  }

  Future<void> fetchClubInfo(WidgetTester tester) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TeamSection)),
    );
    await container.read(clubInfoViewModelProvider.notifier).fetch();
    await tester.pumpAndSettle();
  }

  group('TeamSection', () {
    testWidgets(
      'dolu durumda üç kart, baş harfler, görsel, açıklama ve Semantics görünür',
      (tester) async {
        await registerDependencies(const FirebaseSuccess(_threeMembers));

        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            Scaffold(
              body: SingleChildScrollView(child: TeamSection(onJoin: () {})),
            ),
          );

          expect(find.byType(TfComingSoon), findsNothing);
          expect(find.byType(MemberCard), findsNWidgets(3));

          // Üye bilgileri.
          expect(find.text('Ayşe Demir'), findsOneWidget);
          expect(find.text('Kulüp Başkanı'), findsOneWidget);
          expect(
            find.text('Bilgisayar Mühendisliği, 4. sınıf'),
            findsOneWidget,
          );

          // Görseli olmayan üyede baş harfler (Ayşe Demir → AD).
          expect(find.text('AD'), findsOneWidget);

          // Görseli dolu üyede TfNetworkImage çizilir.
          expect(find.byType(TfNetworkImage), findsOneWidget);

          // Açıklaması null olan üyede yalnızca iki metin (ad + ünvan) çizilir.
          final secondCard = find.byType(MemberCard).at(1);
          expect(
            find.descendant(
              of: secondCard,
              matching: find.text('Mehmet Yılmaz'),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: secondCard,
              matching: find.text('Yazılım Sorumlusu'),
            ),
            findsOneWidget,
          );

          // Kart Semantics etiketi "ad, ünvan".
          for (final member in _threeMembers) {
            expect(
              find.bySemanticsLabel(
                l10n.teamMemberSemantics(member.name, member.title),
              ),
              findsOneWidget,
            );
          }

          // Kulüp bilgisinden iletişim e-posta bağlantısı görünür.
          await fetchClubInfo(tester);
          final link = tester.widget<TfExternalLink>(
            find.byType(TfExternalLink),
          );
          expect(link.label, _clubEmail);
          expect(find.text(_clubEmail), findsOneWidget);
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets(
      'kulüp bilgisinde contactEmail null veya boşsa e-posta bağlantısı '
      'görünmez',
      (tester) async {
        await registerDependencies(
          const FirebaseSuccess(_threeMembers),
          clubInfoResult: const FirebaseSuccess(ClubInfoModel()),
        );

        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(child: TeamSection(onJoin: () {})),
          ),
        );
        await fetchClubInfo(tester);

        expect(find.byType(TfExternalLink), findsNothing);
      },
    );

    testWidgets(
      'kulüp bilgisi okuma hatasında e-posta bağlantısı görünmez ve '
      'yer kaplamaz',
      (tester) async {
        await registerDependencies(
          const FirebaseSuccess(_threeMembers),
          clubInfoResult: const FirebaseFailure(FirestoreError.unavailable),
        );

        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(child: TeamSection(onJoin: () {})),
          ),
        );
        final heightBefore = tester.getSize(find.byType(TeamSection)).height;
        await fetchClubInfo(tester);

        expect(find.byType(TfExternalLink), findsNothing);
        expect(find.byType(TfErrorState), findsNothing);
        expect(tester.getSize(find.byType(TeamSection)).height, heightBefore);
      },
    );

    testWidgets('contactEmail boş verildiğinde e-posta bağlantısı çizilmez', (
      tester,
    ) async {
      await registerDependencies(const FirebaseSuccess(_threeMembers));

      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            child: TeamSection(onJoin: () {}, contactEmail: ''),
          ),
        ),
      );

      expect(find.byType(TfExternalLink), findsNothing);
    });

    testWidgets('Ekibe Katıl butonuna basınca onJoin bir kez çağrılır', (
      tester,
    ) async {
      await registerDependencies(const FirebaseSuccess(_threeMembers));
      var taps = 0;

      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            child: TeamSection(onJoin: () => taps++),
          ),
        ),
      );

      await tester.tap(find.widgetWithText(TfButton, l10n.teamJoin));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets(
      'contactEmail parametresi verildiğinde kulüp bilgisinin yerine kullanılır',
      (tester) async {
        await registerDependencies(const FirebaseSuccess(_threeMembers));
        const email = 'ornek@example.com';

        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(
              child: TeamSection(onJoin: () {}, contactEmail: email),
            ),
          ),
        );
        await fetchClubInfo(tester);

        final link = tester.widget<TfExternalLink>(find.byType(TfExternalLink));
        expect(link.label, email);
        expect(find.text(email), findsOneWidget);
        expect(find.text(_clubEmail), findsNothing);
      },
    );

    testWidgets(
      'hata durumunda teamErrorMessage, Tekrar dene ve Ekibe Katıl görünür',
      (tester) async {
        await registerDependencies(_failure);

        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(child: TeamSection(onJoin: () {})),
          ),
        );

        expect(find.byType(TfErrorState), findsOneWidget);
        expect(find.text(l10n.teamErrorMessage), findsOneWidget);
        expect(find.widgetWithText(TfButton, l10n.teamJoin), findsOneWidget);

        // Tekrar dene çalışır.
        fake.result = const FirebaseSuccess(_threeMembers);
        await tester.tap(find.widgetWithText(TfButton, l10n.commonRetry));
        await tester.pumpAndSettle();

        expect(find.byType(MemberCard), findsNWidgets(3));
      },
    );

    testWidgets('yükleniyor durumunda TfLoadingState ve Ekibe Katıl görünür', (
      tester,
    ) async {
      await registerDependencies(const FirebaseSuccess(_threeMembers));
      final completer = Completer<FirestoreResult<List<MemberModel>>>();
      fake.pending = completer;

      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(child: TeamSection(onJoin: () {})),
        ),
        settle: false,
      );
      await tester.pump();

      expect(find.byType(TfLoadingState), findsOneWidget);
      expect(find.widgetWithText(TfButton, l10n.teamJoin), findsOneWidget);

      completer.complete(const FirebaseSuccess(_threeMembers));
      await tester.pumpAndSettle();
    });

    testWidgets('boş durumda teamEmptyTitle ve Ekibe Katıl görünür', (
      tester,
    ) async {
      await registerDependencies(const FirebaseSuccess([]));

      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(child: TeamSection(onJoin: () {})),
        ),
      );

      expect(find.byType(TfEmptyState), findsOneWidget);
      expect(find.text(l10n.teamEmptyTitle), findsOneWidget);
      expect(find.widgetWithText(TfButton, l10n.teamJoin), findsOneWidget);
    });

    for (final entry in <Size, int>{
      TfTestSizes.mobile: 1,
      TfTestSizes.tablet: 3,
      TfTestSizes.desktop: 3,
      TfTestSizes.wide: 3,
    }.entries) {
      testWidgets(
        'uzun içerikle taşma yok ve sütun sayısı ${entry.value} — ${entry.key}',
        (tester) async {
          const longMembers = [
            MemberModel(
              id: 'l1',
              name: 'Abdurrahman Mustafa Kılıçarslan',
              title: 'Otonom Sistemler ve Yapay Zekâ Koordinatörü',
              description:
                  'Gümüşhane Üniversitesi Bilgisayar Mühendisliği bölümü '
                  'öğrencisi; gömülü yazılım, görüntü işleme ve insansız '
                  'hava aracı projelerinde görev alır.',
              displayOrder: 1,
            ),
            MemberModel(
              id: 'l2',
              name: 'Hatice Kübra Karahan',
              title: 'Mekanik Tasarım ve Üretim Sorumlusu',
              description:
                  'Makine Mühendisliği öğrencisi; kompozit gövde ve aerodinamik '
                  'tasarım süreçlerini yürütür.',
              displayOrder: 2,
            ),
            MemberModel(
              id: 'l3',
              name: 'Yusuf Emre Çetin',
              title: 'Aviyonik ve Haberleşme Sorumlusu',
              description:
                  'Elektrik-Elektronik Mühendisliği öğrencisi; telemetri ve '
                  'uçuş kontrol kartı geliştirme ekibinde yer alır.',
              displayOrder: 3,
            ),
          ];

          await registerDependencies(const FirebaseSuccess(longMembers));

          await tester.pumpApp(
            Scaffold(
              body: SingleChildScrollView(
                child: TeamSection(
                  onJoin: () {},
                  contactEmail: 'iletisim.uzun.adres@example.com',
                ),
              ),
            ),
            size: entry.key,
          );

          expect(find.byType(MemberCard), findsNWidgets(3));
          expect(tester.takeException(), isNull);

          // İlk satırdaki kart sayısı beklenen sütun sayısına eşittir.
          final firstRowY = tester.getTopLeft(find.byType(MemberCard).first).dy;
          var firstRowCount = 0;
          for (var i = 0; i < 3; i++) {
            final y = tester.getTopLeft(find.byType(MemberCard).at(i)).dy;
            if ((y - firstRowY).abs() < 1) firstRowCount++;
          }
          expect(firstRowCount, entry.value);

          // Bir satırdaki kartlar aynı yüksekliktedir ve en fazla 260 px'tir.
          final firstHeight = tester
              .getSize(find.byType(MemberCard).first)
              .height;
          for (var i = 0; i < firstRowCount; i++) {
            final size = tester.getSize(find.byType(MemberCard).at(i));
            expect(size.height, moreOrLessEquals(firstHeight));
            expect(
              size.width,
              lessThanOrEqualTo(TfSizes.memberCardMaxWidth + 0.01),
            );
          }
          expect(find.byType(JoinPanel), findsOneWidget);
        },
      );
    }

    for (final entry in <Size, int>{
      TfTestSizes.mobile: 1,
      TfTestSizes.tablet: 3,
      TfTestSizes.desktop: 5,
      TfTestSizes.wide: 5,
    }.entries) {
      testWidgets(
        'beş üyede ilk satır ${entry.value} kart, satırlar ortalı ve taşma '
        'yok — ${entry.key}',
        (tester) async {
          await registerDependencies(
            FirebaseSuccess([
              for (var i = 1; i <= 5; i++)
                MemberModel(
                  id: 'f$i',
                  name: 'Örnek Üye $i',
                  title: 'Komite Lideri',
                  description: 'Bilgisayar Mühendisliği, $i. sınıf',
                  displayOrder: i,
                ),
            ]),
          );

          await tester.pumpApp(
            Scaffold(
              body: SingleChildScrollView(child: TeamSection(onJoin: () {})),
            ),
            size: entry.key,
          );

          expect(find.byType(MemberCard), findsNWidgets(5));
          expect(tester.takeException(), isNull);

          final firstRowY = tester.getTopLeft(find.byType(MemberCard).first).dy;
          var firstRowCount = 0;
          for (var i = 0; i < 5; i++) {
            final y = tester.getTopLeft(find.byType(MemberCard).at(i)).dy;
            if ((y - firstRowY).abs() < 1) firstRowCount++;
          }
          expect(firstRowCount, entry.value);

          // İlk satır yatayda ortalıdır.
          final left = tester.getTopLeft(find.byType(MemberCard).first).dx;
          final right = tester
              .getTopRight(find.byType(MemberCard).at(firstRowCount - 1))
              .dx;
          expect(left, moreOrLessEquals(entry.key.width - right, epsilon: 1));
        },
      );
    }

    testWidgets('uzay başlığı: "05" numarası ve kırmızı çizgi görünür', (
      tester,
    ) async {
      await registerDependencies(const FirebaseSuccess(_threeMembers));

      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(child: TeamSection(onJoin: () {})),
        ),
      );

      final frame = tester.widget<TfSectionFrame>(find.byType(TfSectionFrame));
      expect(frame.tone, TfSectionTone.surface);
      expect(find.text('05'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('tf-section-accent-bar')),
        findsOneWidget,
      );
      expect(find.byType(TfDotPattern), findsOneWidget);
    });

    testWidgets(
      'katılım paneli kulüp bilgisinden başvuru durumunu gösterir',
      (tester) async {
        await registerDependencies(
          const FirebaseSuccess(_threeMembers),
          clubInfoResult: const FirebaseSuccess(
            ClubInfoModel(contactEmail: _clubEmail, isApplicationOpen: true),
          ),
        );

        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(child: TeamSection(onJoin: () {})),
          ),
        );

        // Kulüp bilgisi gelmeden durum satırı yok.
        expect(find.text(l10n.teamApplicationsOpen), findsNothing);
        expect(find.text(l10n.teamApplicationsClosed), findsNothing);

        await fetchClubInfo(tester);
        expect(find.text(l10n.teamJoinPanelTitle), findsOneWidget);
        expect(find.text(l10n.teamApplicationsOpen), findsOneWidget);
        expect(
          tester.widget<JoinPanel>(find.byType(JoinPanel)).isApplicationOpen,
          isTrue,
        );
      },
    );

    testWidgets('başvurular kapalıysa katılım panelinde "Kapalı" yazar', (
      tester,
    ) async {
      await registerDependencies(
        const FirebaseSuccess(_threeMembers),
        clubInfoResult: const FirebaseSuccess(ClubInfoModel()),
      );

      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(child: TeamSection(onJoin: () {})),
        ),
      );
      await fetchClubInfo(tester);

      expect(find.text(l10n.teamApplicationsClosed), findsOneWidget);
      expect(find.text(l10n.teamApplicationsOpen), findsNothing);
    });
  });
}
