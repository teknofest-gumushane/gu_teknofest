import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/section/socials_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/social_account.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

const Map<SocialAccount, String> _allUrls = {
  SocialAccount.instagram: 'https://example.com/instagram',
  SocialAccount.whatsapp: 'https://example.com/whatsapp',
  SocialAccount.youtube: 'https://example.com/youtube',
  SocialAccount.linkedin: 'https://example.com/linkedin',
};

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  group('SocialsSection', () {
    testWidgets(
      'dört adres doluyken dört buton sabit sırada ve doğru etiketlerle görünür',
      (tester) async {
        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(
              child: SocialsSection(urls: _allUrls, onOpen: (_) async => true),
            ),
          ),
        );

        expect(find.byType(TfComingSoon), findsNothing);
        expect(find.byType(TfIconButton), findsNWidgets(4));

        final expectedLabels = [
          l10n.socialsOpenInstagram,
          l10n.socialsOpenWhatsapp,
          l10n.socialsOpenYoutube,
          l10n.socialsOpenLinkedin,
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
              },
              onOpen: (_) async => true,
            ),
          ),
        ),
      );

      expect(find.byType(TfIconButton), findsNWidgets(3));
      expect(find.byTooltip(l10n.socialsOpenWhatsapp), findsNothing);
      expect(find.byTooltip(l10n.socialsOpenInstagram), findsOneWidget);
      expect(find.byTooltip(l10n.socialsOpenYoutube), findsOneWidget);
      expect(find.byTooltip(l10n.socialsOpenLinkedin), findsOneWidget);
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
              },
              onOpen: (_) async => true,
            ),
          ),
        ),
      );

      expect(find.byType(TfIconButton), findsNWidgets(3));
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
      'varsayılanlarla adresi girilen hesapların butonları görünür',
      (tester) async {
        await tester.pumpApp(
          const Scaffold(body: SingleChildScrollView(child: SocialsSection())),
        );

        expect(find.byType(TfComingSoon), findsNothing);
        expect(find.byType(TfEmptyState), findsNothing);

        final activeAccounts = SocialAccount.values
            .where((account) => account.defaultUrl.trim().isNotEmpty)
            .toList();
        expect(activeAccounts, isNotEmpty);
        expect(
          find.byType(TfIconButton),
          findsNWidgets(activeAccounts.length),
        );
        for (final account in activeAccounts) {
          expect(find.byTooltip(account.label(l10n)), findsOneWidget);
        }
      },
    );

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

    for (final size in TfTestSizes.all) {
      testWidgets('taşma yok — $size', (tester) async {
        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(
              child: SocialsSection(urls: _allUrls, onOpen: (_) async => true),
            ),
          ),
          size: size,
        );

        expect(find.byType(TfIconButton), findsNWidgets(4));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
