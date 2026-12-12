import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/section/hero_section.dart';
import 'package:gu_teknofest/features/landing/view/section/socials_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/social_account.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_club_info_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/space_motion.dart';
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

/// Etiketiyle sosyal medya karosu. Karonun ipucu ekran okuyucudan
/// gizlendiği için `find.byTooltip` yerine kullanılır.
Finder _tile(String label) => find.byWidgetPredicate(
  (widget) => widget is TfIconButton && widget.label == label,
);

Widget _section({Map<SocialAccount, String>? urls = _allUrls}) => Scaffold(
  body: SingleChildScrollView(
    child: SocialsSection(urls: urls, onOpen: (_) async => true),
  ),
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
          final tileFinder = _tile(label);
          expect(tileFinder, findsOneWidget);
          positions.add(tester.getCenter(tileFinder).dx);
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
      expect(_tile(l10n.socialsOpenWhatsapp), findsNothing);
      expect(_tile(l10n.socialsOpenInstagram), findsOneWidget);
      expect(_tile(l10n.socialsOpenYoutube), findsOneWidget);
      expect(_tile(l10n.socialsOpenLinkedin), findsOneWidget);
      expect(_tile(l10n.socialsOpenNsosyal), findsOneWidget);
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
      expect(_tile(l10n.socialsOpenWhatsapp), findsNothing);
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

        await tester.tap(_tile(l10n.socialsOpenYoutube));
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

      await tester.tap(_tile(l10n.socialsOpenInstagram));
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

      await tester.tap(_tile(l10n.socialsOpenInstagram));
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
        // Koyu (deep) bantta okunur olması için açık renkli çizilir.
        expect(
          tester.widget<TfEmptyState>(find.byType(TfEmptyState)).onBrand,
          isTrue,
        );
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

  group('SocialsSection · uzay görünümü', () {
    testWidgets('deep bant, 06 numarası, seyrek yıldızlar ve iki halka', (
      tester,
    ) async {
      await tester.pumpApp(_section());

      final frame = tester.widget<TfSectionFrame>(find.byType(TfSectionFrame));
      expect(frame.tone, TfSectionTone.deep);
      expect(frame.number, 6);
      expect(frame.pattern, TfSectionPattern.starsSparse);
      expect(frame.backdrop, hasLength(2));
      expect(find.text('06'), findsOneWidget);
      expect(find.text(l10n.socialsTitle), findsOneWidget);
      expect(find.byType(TfStarField), findsOneWidget);
      expect(find.byType(TfOrbitRings), findsNWidgets(2));
    });

    testWidgets('seyrek yıldızlar yalnız göz kırpar (D-52)', (tester) async {
      allowSpaceMotion();
      await tester.pumpApp(_section(), settle: false);
      await tester.pump();

      expect(
        tester.widget<TfSectionFrame>(find.byType(TfSectionFrame)).motion,
        TfSpaceMotion.twinkle,
      );
      await expectTwinkleOnly(tester, find.byType(SocialsSection));
    });

    testWidgets('hareket azaltma açıkken durağan', (tester) async {
      allowSpaceMotion();
      await tester.pumpApp(reduceMotion(_section()));

      expectStillStars(tester, find.byType(SocialsSection));
    });

    for (final size in TfTestSizes.all) {
      testWidgets('$size: göz kırparken taşma yok', (tester) async {
        allowSpaceMotion();
        await tester.pumpApp(_section(), size: size, settle: false);
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 250));
        }

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('karolar kare karo görünümündedir', (tester) async {
      await tester.pumpApp(_section());

      final buttons = tester.widgetList<TfIconButton>(
        find.byType(TfIconButton),
      );
      expect(buttons, hasLength(5));
      expect(buttons.every((button) => button.tile), isTrue);
    });

    for (final size in const [TfTestSizes.desktop, TfTestSizes.wide]) {
      testWidgets('masaüstünde başlık solda, karolar sağda — $size', (
        tester,
      ) async {
        await tester.pumpApp(_section(), size: size);

        final frame = tester.widget<TfSectionFrame>(
          find.byType(TfSectionFrame),
        );
        expect(frame.trailing, isNotNull);
        expect(frame.child, isNull);

        final title = tester.getRect(find.text(l10n.socialsTitle));
        final first = tester.getRect(_tile(l10n.socialsOpenInstagram));
        expect(first.left, greaterThan(title.left));
        // Karolar başlıkla aynı satırda (alt kenarlar hizalı).
        expect(first.top, lessThan(title.bottom));
      });
    }

    testWidgets('geniş masaüstünde karo kenarı TfSizes.socialTile', (
      tester,
    ) async {
      await tester.pumpApp(_section(), size: TfTestSizes.wide);

      final size = tester.getSize(_tile(l10n.socialsOpenInstagram));
      expect(size.width, TfSizes.socialTile);
      expect(size.height, TfSizes.socialTile);
    });

    for (final size in const [TfTestSizes.mobile, TfTestSizes.tablet]) {
      testWidgets(
        'dar ekranda karolar başlığın altında tek satırda — $size',
        (tester) async {
          await tester.pumpApp(_section(), size: size);

          final frame = tester.widget<TfSectionFrame>(
            find.byType(TfSectionFrame),
          );
          expect(frame.trailing, isNull);

          final title = tester.getRect(find.text(l10n.socialsTitle));
          final rects = [
            for (final account in SocialAccount.values)
              tester.getRect(_tile(account.label(l10n))),
          ];
          for (final rect in rects) {
            expect(rect.top, greaterThan(title.bottom));
            expect(rect.top, rects.first.top);
            expect(rect.width, greaterThanOrEqualTo(TfSizes.tapTarget));
            expect(rect.width, lessThanOrEqualTo(TfSizes.socialTile));
          }
        },
      );
    }

    testWidgets('bir hesap gizlense de karo boyu değişmez', (tester) async {
      await tester.pumpApp(_section(), size: TfTestSizes.mobile);
      final full = tester.getSize(_tile(l10n.socialsOpenInstagram));

      await tester.pumpApp(
        _section(
          urls: const {
            SocialAccount.instagram: 'https://example.com/instagram',
            SocialAccount.youtube: 'https://example.com/youtube',
          },
        ),
        size: TfTestSizes.mobile,
      );

      expect(tester.getSize(_tile(l10n.socialsOpenInstagram)), full);
    });

    testWidgets('masaüstünde boş durum başlığın altında tam genişliktedir', (
      tester,
    ) async {
      await tester.pumpApp(_section(urls: const {}), size: TfTestSizes.wide);

      final frame = tester.widget<TfSectionFrame>(find.byType(TfSectionFrame));
      expect(frame.trailing, isNull);
      expect(frame.child, isA<TfEmptyState>());
      expect(
        tester.getTopLeft(find.byType(TfEmptyState)).dy,
        greaterThan(tester.getRect(find.text(l10n.socialsTitle)).bottom),
      );
    });

    testWidgets('ekran okuyucu karoları etiketli buton olarak duyurur', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(_section());

        for (final account in SocialAccount.values) {
          expect(
            tester.getSemantics(_tile(account.label(l10n))),
            matchesSemantics(
              label: account.label(l10n),
              isButton: true,
              hasEnabledState: true,
              isEnabled: true,
              hasTapAction: true,
              isFocusable: true,
              hasFocusAction: true,
            ),
          );
        }
      } finally {
        semantics.dispose();
      }
    });

    for (final size in TfTestSizes.all) {
      testWidgets('urls ile taşma yok — $size', (tester) async {
        await tester.pumpApp(_section(), size: size);

        expect(find.byType(TfIconButton), findsNWidgets(5));
        expect(tester.takeException(), isNull);
      });
    }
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
        expect(_tile(account.label(l10n)), findsOneWidget);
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
      expect(_tile(l10n.socialsOpenInstagram), findsOneWidget);
      expect(_tile(l10n.socialsOpenLinkedin), findsOneWidget);
      expect(_tile(l10n.socialsOpenWhatsapp), findsNothing);
      expect(_tile(l10n.socialsOpenYoutube), findsNothing);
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
      expect(
        tester.widget<TfLoadingState>(find.byType(TfLoadingState)).onBrand,
        isTrue,
      );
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
        expect(
          tester.widget<TfErrorState>(find.byType(TfErrorState)).onBrand,
          isTrue,
        );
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
