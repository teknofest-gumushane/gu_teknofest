import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/section/hero_section.dart';
import 'package:gu_teknofest/features/landing/view/section/socials_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/social_account.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_club_info_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

const Map<SocialAccount, String> _allUrls = {
  SocialAccount.instagram: 'https://example.com/instagram',
  SocialAccount.whatsapp: 'https://example.com/whatsapp',
  SocialAccount.youtube: 'https://example.com/youtube',
  SocialAccount.linkedin: 'https://example.com/linkedin',
  SocialAccount.nsosyal: 'https://example.com/nsosyal',
};

const _fullClubInfo = ClubInfoModel(
  instagramUrl: 'https://example.com/instagram',
  whatsappUrl: 'https://example.com/whatsapp',
  youtubeUrl: 'https://example.com/youtube',
  linkedinUrl: 'https://example.com/linkedin',
  nsosyalUrl: 'https://example.com/nsosyal',
);

const FirestoreResult<ClubInfoModel> _failure = FirebaseFailure(
  FirestoreError.unavailable,
);

void main() {
  late AppLocalizations l10n;
  late FakeClubInfoRepository fake;

  setUpAll(() async => l10n = await loadL10n());

  Future<void> registerClubInfo(FirestoreResult<ClubInfoModel> result) async {
    await ProjectDependency.reset();
    fake = FakeClubInfoRepository(result);
    GetIt.I.registerSingleton<ClubInfoRepository>(fake);
    addTearDown(ProjectDependency.reset);
  }

  group('SocialsSection · urls parametresi', () {
    testWidgets(
      'beş adres doluyken beş buton sabit sırada ve doğru etiketlerle görünür',
      (tester) async {
        await registerClubInfo(const FirebaseSuccess(_fullClubInfo));

        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(
              child: SocialsSection(urls: _allUrls, onOpen: (_) async => true),
            ),
          ),
        );

        expect(fake.fetchCount, 0);
        expect(find.byType(TfComingSoon), findsNothing);
        expect(find.byType(TfIconButton), findsNWidgets(5));

        final expectedLabels = [
          l10n.socialsOpenInstagram,
          l10n.socialsOpenWhatsapp,
          l10n.socialsOpenYoutube,
          l10n.socialsOpenLinkedin,
          l10n.socialsOpenNsosyal,
        ];

        final positions = <double>[];
        for (final label in expectedLabels) {
          final tooltipFinder = find.byTooltip(label);
          expect(tooltipFinder, findsOneWidget);
          positions.add(tester.getCenter(tooltipFinder).dx);
        }

        for (var i = 1; i < positions.length; i++) {
          expect(positions[i], greaterThan(positions[i - 1]));
        }
      },
    );

    testWidgets('bir adres boşsa o hesabın butonu çizilmez', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            child: SocialsSection(
              urls: const {
                SocialAccount.instagram: 'https://example.com/instagram',
                SocialAccount.whatsapp: '',
                SocialAccount.youtube: 'https://example.com/youtube',
                SocialAccount.linkedin: 'https://example.com/linkedin',
                SocialAccount.nsosyal: 'https://example.com/nsosyal',
              },
              onOpen: (_) async => true,
            ),
          ),
        ),
      );

      expect(find.byType(TfIconButton), findsNWidgets(4));
      expect(find.byTooltip(l10n.socialsOpenWhatsapp), findsNothing);
      expect(find.byTooltip(l10n.socialsOpenInstagram), findsOneWidget);
      expect(find.byTooltip(l10n.socialsOpenYoutube), findsOneWidget);
      expect(find.byTooltip(l10n.socialsOpenLinkedin), findsOneWidget);
      expect(find.byTooltip(l10n.socialsOpenNsosyal), findsOneWidget);
    });

    testWidgets('geçersiz adresin butonu çizilmez', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            child: SocialsSection(
              urls: const {
                SocialAccount.instagram: 'https://example.com/instagram',
                SocialAccount.whatsapp: '::',
                SocialAccount.youtube: 'https://example.com/youtube',
                SocialAccount.linkedin: 'https://example.com/linkedin',
                SocialAccount.nsosyal: 'https://example.com/nsosyal',
              },
              onOpen: (_) async => true,
            ),
          ),
        ),
      );

      expect(find.byType(TfIconButton), findsNWidgets(4));
      expect(find.byTooltip(l10n.socialsOpenWhatsapp), findsNothing);
    });

    testWidgets(
      'YouTube butonuna basınca onOpen doğru adresle bir kez çağrılır',
      (tester) async {
        final opened = <Uri>[];

        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(
              child: SocialsSection(
                urls: _allUrls,
                onOpen: (uri) async {
                  opened.add(uri);
                  return true;
                },
              ),
            ),
          ),
        );

        await tester.tap(find.byTooltip(l10n.socialsOpenYoutube));
        await tester.pumpAndSettle();

        expect(opened, [Uri.parse(_allUrls[SocialAccount.youtube]!)]);
      },
    );

    testWidgets('onOpen false dönerse linkOpenFailed bildirimi görünür', (
      tester,
    ) async {
      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            child: SocialsSection(urls: _allUrls, onOpen: (_) async => false),
          ),
        ),
      );

      await tester.tap(find.byTooltip(l10n.socialsOpenInstagram));
      await tester.pumpAndSettle();

      expect(find.text(l10n.linkOpenFailed), findsOneWidget);
    });

    testWidgets('onOpen true dönerse bildirim görünmez', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            child: SocialsSection(urls: _allUrls, onOpen: (_) async => true),
          ),
        ),
      );

      await tester.tap(find.byTooltip(l10n.socialsOpenInstagram));
      await tester.pumpAndSettle();

      expect(find.text(l10n.linkOpenFailed), findsNothing);
    });

    testWidgets(
      'tüm adresler boşken buton yok ve socialsEmptyTitle görünür',
      (tester) async {
        await tester.pumpApp(
          const Scaffold(
            body: SingleChildScrollView(child: SocialsSection(urls: {})),
          ),
        );

        expect(find.byType(TfComingSoon), findsNothing);
        expect(find.byType(TfIconButton), findsNothing);
        expect(find.byType(TfEmptyState), findsOneWidget);
        expect(find.text(l10n.socialsEmptyTitle), findsOneWidget);
      },
    );

    testWidgets('Tab ile ilk butona odaklanır ve Enter onOpen çağırır', (
      tester,
    ) async {
      final opened = <Uri>[];

      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            child: SocialsSection(
              urls: _allUrls,
              onOpen: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(opened, [Uri.parse(_allUrls[SocialAccount.instagram]!)]);
    });
  });

  group('SocialsSection · kulüp bilgisinden okuma', () {
    testWidgets('beş adres doluyken beş buton görünür', (tester) async {
      await registerClubInfo(const FirebaseSuccess(_fullClubInfo));

      await tester.pumpApp(
        const Scaffold(body: SingleChildScrollView(child: SocialsSection())),
      );

      expect(fake.fetchCount, 1);
      expect(find.byType(TfComingSoon), findsNothing);
      expect(find.byType(TfEmptyState), findsNothing);
      expect(find.byType(TfIconButton), findsNWidgets(5));
      for (final account in SocialAccount.values) {
        expect(find.byTooltip(account.label(l10n)), findsOneWidget);
      }
    });

    testWidgets('biri null biri geçersizse yalnızca iki buton görünür', (
      tester,
    ) async {
      await registerClubInfo(
        const FirebaseSuccess(
          ClubInfoModel(
            instagramUrl: 'https://example.com/instagram',
            youtubeUrl: '::',
            linkedinUrl: 'https://example.com/linkedin',
          ),
        ),
      );

      await tester.pumpApp(
        const Scaffold(body: SingleChildScrollView(child: SocialsSection())),
      );

      expect(find.byType(TfIconButton), findsNWidgets(2));
      expect(find.byTooltip(l10n.socialsOpenInstagram), findsOneWidget);
      expect(find.byTooltip(l10n.socialsOpenLinkedin), findsOneWidget);
      expect(find.byTooltip(l10n.socialsOpenWhatsapp), findsNothing);
      expect(find.byTooltip(l10n.socialsOpenYoutube), findsNothing);
    });

    testWidgets('kulüp bilgisinde hiç adres yoksa socialsEmptyTitle görünür', (
      tester,
    ) async {
      await registerClubInfo(const FirebaseSuccess(ClubInfoModel()));

      await tester.pumpApp(
        const Scaffold(body: SingleChildScrollView(child: SocialsSection())),
      );

      expect(find.byType(TfIconButton), findsNothing);
      expect(find.byType(TfEmptyState), findsOneWidget);
      expect(find.text(l10n.socialsEmptyTitle), findsOneWidget);
    });

    testWidgets('okuma sürerken TfLoadingState görünür', (tester) async {
      await registerClubInfo(const FirebaseSuccess(_fullClubInfo));
      final completer = Completer<FirestoreResult<ClubInfoModel>>();
      fake.pending = completer;

      await tester.pumpApp(
        const Scaffold(body: SingleChildScrollView(child: SocialsSection())),
        settle: false,
      );
      await tester.pump();

      expect(find.byType(TfLoadingState), findsOneWidget);
      expect(find.byType(TfIconButton), findsNothing);

      completer.complete(const FirebaseSuccess(_fullClubInfo));
      await tester.pumpAndSettle();

      expect(find.byType(TfLoadingState), findsNothing);
      expect(find.byType(TfIconButton), findsNWidgets(5));
    });

    testWidgets(
      'okuma hatasında socialsErrorMessage ve Tekrar dene görünür; '
      'Tekrar dene yeniden okur',
      (tester) async {
        await registerClubInfo(_failure);

        await tester.pumpApp(
          const Scaffold(body: SingleChildScrollView(child: SocialsSection())),
        );

        expect(fake.fetchCount, 1);
        expect(find.byType(TfErrorState), findsOneWidget);
        expect(find.text(l10n.socialsErrorMessage), findsOneWidget);

        fake.result = const FirebaseSuccess(_fullClubInfo);
        await tester.tap(find.widgetWithText(TfButton, l10n.commonRetry));
        await tester.pumpAndSettle();

        expect(fake.fetchCount, 2);
        expect(find.byType(TfErrorState), findsNothing);
        expect(find.byType(TfIconButton), findsNWidgets(5));
      },
    );

    testWidgets(
      'HeroSection ile birlikte açıldığında kulüp bilgisi tek kez okunur',
      (tester) async {
        await registerClubInfo(const FirebaseSuccess(_fullClubInfo));

        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  HeroSection(onJoin: () {}, onSectionSelected: (_) {}),
                  const SocialsSection(),
                ],
              ),
            ),
          ),
        );

        expect(fake.fetchCount, 1);
        expect(find.byType(TfIconButton), findsNWidgets(5));
      },
    );

    for (final size in TfTestSizes.all) {
      testWidgets('taşma yok — $size', (tester) async {
        await registerClubInfo(const FirebaseSuccess(_fullClubInfo));

        await tester.pumpApp(
          const Scaffold(body: SingleChildScrollView(child: SocialsSection())),
          size: size,
        );

        expect(find.byType(TfIconButton), findsNWidgets(5));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
