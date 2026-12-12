import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/landing_footer.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_external_link.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_app_clock.dart';
import '../../../fakes/fake_club_info_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/space_motion.dart';
import '../../../helpers/tf_test_sizes.dart';

const _sampleAddress = 'Örnek adres, Gümüşhane';
const _sampleEmail = 'ornek@example.com';
const _sampleNote = 'Örnek bilgilendirme notu.';

void _ignoreSection(LandingSectionId _) {}

Widget _fullFooter({
  ValueChanged<LandingSectionId> onSectionSelected = _ignoreSection,
  VoidCallback? onBackToTop,
}) => Scaffold(
  body: SingleChildScrollView(
    child: LandingFooter(
      year: 2026,
      address: _sampleAddress,
      contactEmail: _sampleEmail,
      note: _sampleNote,
      onSectionSelected: onSectionSelected,
      onBackToTop: onBackToTop,
    ),
  ),
);

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  Future<void> registerClubInfo(FirestoreResult<ClubInfoModel> result) async {
    await ProjectDependency.reset();
    GetIt.I.registerSingleton<ClubInfoRepository>(
      FakeClubInfoRepository(result),
    );
    addTearDown(ProjectDependency.reset);
  }

  Future<void> fetchClubInfo(WidgetTester tester) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LandingFooter)),
    );
    await container.read(clubInfoViewModelProvider.notifier).fetch();
    await tester.pumpAndSettle();
  }

  group('LandingFooter', () {
    testWidgets(
      'varsayılan durumda adres, kulüp bilgisinden e-posta, not, görseller ve '
      'telif görünür',
      (tester) async {
        await registerClubInfo(
          const FirebaseSuccess(ClubInfoModel(contactEmail: _sampleEmail)),
        );
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            const Scaffold(
              body: SingleChildScrollView(child: LandingFooter(year: 2026)),
            ),
          );
          await fetchClubInfo(tester);

          expect(find.byType(TfLogo), findsOneWidget);
          expect(
            find.text(l10n.footerBrandFull),
            findsOneWidget,
          );
          expect(find.text(l10n.footerAddress), findsOneWidget);
          expect(find.text(_sampleEmail), findsOneWidget);
          expect(find.text(l10n.footerNote), findsOneWidget);
          expect(find.text(l10n.footerCopyright('2026')), findsOneWidget);
          expect(find.byType(TfExternalLink), findsOneWidget);
          // TfLogo + üniversite logosu + kampüs görseli = 3 Image.
          expect(find.byType(Image), findsNWidgets(3));
          expect(
            find.bySemanticsLabel(l10n.footerUniversityLogoSemantics),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(l10n.footerCampusImageSemantics),
            findsOneWidget,
          );
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets(
      'kulüp bilgisinde contactEmail null/boş veya okuma hatasında bağlantı '
      'görünmez ve yer kaplamaz',
      (tester) async {
        // null / boş.
        await registerClubInfo(
          const FirebaseSuccess(ClubInfoModel(contactEmail: '   ')),
        );
        await tester.pumpApp(
          const Scaffold(
            body: SingleChildScrollView(
              child: LandingFooter(
                year: 2026,
                address: '',
                note: '',
                universityLogo: null,
                campusImage: null,
              ),
            ),
          ),
        );
        final heightBefore = tester.getSize(find.byType(LandingFooter)).height;
        await fetchClubInfo(tester);
        expect(find.byType(TfExternalLink), findsNothing);
        expect(tester.getSize(find.byType(LandingFooter)).height, heightBefore);

        // Okuma hatası.
        await registerClubInfo(
          const FirebaseFailure(FirestoreError.unavailable),
        );
        await tester.pumpApp(
          const Scaffold(
            body: SingleChildScrollView(
              child: LandingFooter(
                year: 2026,
                address: '',
                note: '',
                universityLogo: null,
                campusImage: null,
              ),
            ),
          ),
        );
        await fetchClubInfo(tester);
        expect(find.byType(TfExternalLink), findsNothing);
        expect(tester.getSize(find.byType(LandingFooter)).height, heightBefore);
      },
    );

    testWidgets(
      'contactEmail parametresi verildiğinde kulüp bilgisinin yerine kullanılır',
      (tester) async {
        await registerClubInfo(
          const FirebaseSuccess(
            ClubInfoModel(contactEmail: 'kulup@example.com'),
          ),
        );
        await tester.pumpApp(
          const Scaffold(
            body: SingleChildScrollView(
              child: LandingFooter(
                year: 2026,
                address: '',
                contactEmail: _sampleEmail,
                note: '',
                universityLogo: null,
                campusImage: null,
              ),
            ),
          ),
        );
        await fetchClubInfo(tester);

        expect(find.text(_sampleEmail), findsOneWidget);
        expect(find.text('kulup@example.com'), findsNothing);
      },
    );

    testWidgets(
      'boş alanlar verildiğinde yalnızca logo, ad ve telif görünür',
      (tester) async {
        await tester.pumpApp(
          const Scaffold(
            body: SingleChildScrollView(
              child: LandingFooter(
                year: 2026,
                address: '',
                contactEmail: '',
                note: '',
                universityLogo: null,
                campusImage: null,
              ),
            ),
          ),
        );

        expect(find.byType(TfLogo), findsOneWidget);
        expect(
          find.text(l10n.footerBrandFull),
          findsOneWidget,
        );
        expect(find.text(l10n.footerCopyright('2026')), findsOneWidget);
        expect(find.byType(TfExternalLink), findsNothing);
        // Yalnızca "Sayfanın başına git" okunun ikonu vardır.
        final icon = tester.widget<TfIcon>(find.byType(TfIcon));
        expect(icon.icon, TfIcons.arrowForward);
        expect(find.text(l10n.navHome), findsOneWidget);
        // Menü sütunu yalnız onSectionSelected verilince çizilir.
        expect(find.text(l10n.navMenuTitle.trUpper()), findsNothing);
        // Yalnızca TfLogo içindeki görsel vardır; ek görsel çizilmez.
        expect(find.byType(Image), findsOneWidget);
      },
    );

    testWidgets('yıl verilmezse uygulama saatinin Türkiye yılı kullanılır', (
      tester,
    ) async {
      // 31 Aralık 2029 22:00 UTC, Türkiye'de 1 Ocak 2030.
      await setUpTestDependencies(
        clock: FakeAppClock(DateTime.utc(2029, 12, 31, 22)),
      );
      await tester.pumpApp(
        const Scaffold(body: SingleChildScrollView(child: LandingFooter())),
      );

      expect(find.text(l10n.footerCopyright('2030')), findsOneWidget);
    });

    testWidgets('verilen yıl telif satırında gösterilir', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: SingleChildScrollView(child: LandingFooter(year: 2030)),
        ),
      );

      expect(find.text(l10n.footerCopyright('2030')), findsOneWidget);
    });

    testWidgets('adres verildiğinde metin ve konum ikonu görünür', (
      tester,
    ) async {
      await tester.pumpApp(
        const Scaffold(
          body: SingleChildScrollView(
            child: LandingFooter(
              year: 2026,
              address: _sampleAddress,
              contactEmail: '',
              note: '',
              universityLogo: null,
              campusImage: null,
            ),
          ),
        ),
      );

      expect(find.text(_sampleAddress), findsOneWidget);
      final icons = tester
          .widgetList<TfIcon>(find.byType(TfIcon))
          .map((icon) => icon.icon);
      expect(icons, containsAll([TfIcons.location, TfIcons.arrowForward]));
      expect(find.byType(TfExternalLink), findsNothing);
      // Görsel bloğu çizilmez (yalnızca TfLogo'nun görseli).
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('e-posta verildiğinde TfExternalLink görünür', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: SingleChildScrollView(
            child: LandingFooter(
              year: 2026,
              address: '',
              contactEmail: _sampleEmail,
              note: '',
              universityLogo: null,
              campusImage: null,
            ),
          ),
        ),
      );

      final link = tester.widget<TfExternalLink>(find.byType(TfExternalLink));
      expect(link.label, _sampleEmail);
      expect(link.onBrand, isTrue);
      expect(find.text(_sampleEmail), findsOneWidget);
    });

    testWidgets('bilgilendirme notu verildiğinde görünür', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: SingleChildScrollView(
            child: LandingFooter(
              year: 2026,
              address: '',
              contactEmail: '',
              note: _sampleNote,
              universityLogo: null,
              campusImage: null,
            ),
          ),
        ),
      );

      expect(find.text(_sampleNote), findsOneWidget);
    });

    testWidgets(
      'üniversite logosu ve kampüs görseli ARB Semantics etiketleriyle çizilir',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            const Scaffold(
              body: SingleChildScrollView(
                child: LandingFooter(
                  year: 2026,
                  address: '',
                  contactEmail: '',
                  note: '',
                ),
              ),
            ),
          );

          // TfLogo + üniversite logosu + kampüs görseli = 3 Image.
          expect(find.byType(Image), findsNWidgets(3));
          expect(
            find.bySemanticsLabel(l10n.footerUniversityLogoSemantics),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(l10n.footerCampusImageSemantics),
            findsOneWidget,
          );
        } finally {
          semantics.dispose();
        }
      },
    );

    for (final size in const [TfTestSizes.desktop, TfTestSizes.wide]) {
      testWidgets('hepsi doluyken masaüstünde dört sütun yan yana — $size', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(_fullFooter(), size: size);

          final identity = tester.getTopLeft(find.byType(TfLogo));
          final menu = tester.getTopLeft(
            find.text(l10n.navMenuTitle.trUpper()),
          );
          final contact = tester.getTopLeft(find.text(_sampleAddress));
          final media = tester.getTopLeft(
            find.bySemanticsLabel(l10n.footerUniversityLogoSemantics),
          );

          // Sütunlar soldan sağa sıralı ve aynı satırda başlar.
          expect(menu.dx, greaterThan(identity.dx));
          expect(contact.dx, greaterThan(menu.dx));
          expect(media.dx, greaterThan(contact.dx));
          for (final top in [menu.dy, contact.dy, media.dy]) {
            expect((top - identity.dy).abs(), lessThan(TfSizes.footerPlate));
          }
        } finally {
          semantics.dispose();
        }
      });
    }

    testWidgets('tablette iki sütun: kimlik + menü, iletişim + görseller', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(_fullFooter(), size: TfTestSizes.tablet);

        final identity = tester.getTopLeft(find.byType(TfLogo));
        final menu = tester.getTopLeft(find.text(l10n.navMenuTitle.trUpper()));
        final contact = tester.getTopLeft(find.text(_sampleAddress));
        final media = tester.getTopLeft(
          find.bySemanticsLabel(l10n.footerUniversityLogoSemantics),
        );

        final menuColumn = tester.getTopLeft(
          find.byKey(const ValueKey('landing-footer-heading-bar')),
        );
        final contactColumn = tester.getTopLeft(
          find.byWidgetPredicate(
            (widget) => widget is TfIcon && widget.icon == TfIcons.location,
          ),
        );

        // İlk satır: kimlik solda, menü sağda.
        expect(menuColumn.dx, greaterThan(identity.dx));
        expect(menu.dy, lessThan(identity.dy + TfSizes.footerPlate));
        // İkinci satır: iletişim kimliğin, görseller menünün altında.
        expect(contactColumn.dx, closeTo(identity.dx, 1));
        expect(contact.dy, greaterThan(identity.dy + TfSizes.footerPlate));
        expect(media.dx, closeTo(menuColumn.dx, 1));
        expect(media.dy, closeTo(contactColumn.dy, TfSizes.iconSm));
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('telefonda sütunlar alt alta', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(_fullFooter(), size: TfTestSizes.mobile);

        final identityBottom = tester.getBottomLeft(find.byType(TfLogo)).dy;
        final menuTop = tester
            .getTopLeft(find.text(l10n.navMenuTitle.trUpper()))
            .dy;
        final menuBottom = tester.getBottomLeft(find.text(l10n.navSocials)).dy;
        final contactTop = tester.getTopLeft(find.text(_sampleAddress)).dy;
        final contactBottom = tester
            .getBottomLeft(find.byType(TfExternalLink))
            .dy;
        final mediaTop = tester
            .getTopLeft(
              find.bySemanticsLabel(l10n.footerUniversityLogoSemantics),
            )
            .dy;

        expect(menuTop, greaterThan(identityBottom));
        expect(contactTop, greaterThan(menuBottom));
        expect(mediaTop, greaterThanOrEqualTo(contactBottom));
      } finally {
        semantics.dispose();
      }
    });

    for (final size in TfTestSizes.all) {
      testWidgets('uzun adres ve notla taşma yok — $size', (tester) async {
        const longAddress =
            'Bağlarbaşı Mahallesi, Gümüşhane Üniversitesi Merkez Kampüsü, '
            'Mühendislik ve Doğa Bilimleri Fakültesi, 29100 Merkez / Gümüşhane';
        const longNote =
            'Bu site Gümüşhane Üniversitesi Teknofest Kulübü öğrencileri '
            'tarafından hazırlanmıştır; kulübün etkinlik, proje ve başvuru '
            'duyurularını tek yerden paylaşmayı amaçlar.';

        await tester.pumpApp(
          const Scaffold(
            body: SingleChildScrollView(
              child: LandingFooter(
                year: 2026,
                address: longAddress,
                contactEmail: 'uzun.iletisim.adresi@example.com',
                note: longNote,
                onSectionSelected: _ignoreSection,
              ),
            ),
          ),
          size: size,
        );

        expect(find.text(longAddress), findsOneWidget);
        expect(find.text(longNote), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('LandingFooter · uzay görünümü', () {
    testWidgets('üstte ışık çizgisi ve brandDark zemin', (tester) async {
      await tester.pumpApp(_fullFooter());

      final line = find.byKey(const ValueKey('landing-footer-light-line'));
      expect(line, findsOneWidget);
      expect(tester.getSize(line).height, TfSizes.accentBarThickness);
      expect(
        tester.getTopLeft(line).dy,
        tester.getTopLeft(find.byType(LandingFooter)).dy,
      );
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(LandingFooter),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final context = tester.element(find.byType(LandingFooter));
      expect(
        (box.decoration as BoxDecoration).color,
        context.tf.colors.brandDark,
      );
    });

    testWidgets('menü başlığı kırmızı çizgiyle ve altı link sırayla görünür', (
      tester,
    ) async {
      await tester.pumpApp(_fullFooter());

      expect(find.text(l10n.navMenuTitle.trUpper()), findsOneWidget);
      expect(
        find.byKey(const ValueKey('landing-footer-heading-bar')),
        findsOneWidget,
      );
      double? previous;
      for (final id in LandingSectionId.menu) {
        final link = find.byKey(ValueKey('landing-footer-link-${id.name}'));
        expect(link, findsOneWidget);
        expect(
          find.descendant(of: link, matching: find.text(id.label(l10n))),
          findsOneWidget,
        );
        final top = tester.getTopLeft(link).dy;
        if (previous != null) expect(top, greaterThan(previous));
        previous = top;
      }
    });

    testWidgets('menü linkine basınca ilgili bölüm bildirilir', (tester) async {
      final selected = <LandingSectionId>[];
      await tester.pumpApp(_fullFooter(onSectionSelected: selected.add));

      await tester.tap(find.text(l10n.navGallery));
      await tester.tap(find.text(l10n.navSocials));
      await tester.pump();

      expect(selected, [LandingSectionId.gallery, LandingSectionId.socials]);
    });

    testWidgets('menü linki klavyeyle odaklanır, çerçeve alır, Enter çalışır', (
      tester,
    ) async {
      final selected = <LandingSectionId>[];
      await tester.pumpApp(_fullFooter(onSectionSelected: selected.add));
      final focusRing = find.byKey(
        const ValueKey('landing-footer-link-focus'),
      );
      expect(focusRing, findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusRing, findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('landing-footer-link-about')),
          matching: focusRing,
        ),
        findsOneWidget,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(selected, [LandingSectionId.about, LandingSectionId.about]);
    });

    testWidgets('menü linki üzerine gelince beyazlaşır', (tester) async {
      await tester.pumpApp(_fullFooter());
      final context = tester.element(find.byType(LandingFooter));
      final colors = context.tf.colors;

      Color? colorOf(String label) => tester
          .widget<AnimatedDefaultTextStyle>(
            find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(AnimatedDefaultTextStyle),
                )
                .first,
          )
          .style
          .color;

      expect(colorOf(l10n.navAbout), colors.onBrandMuted);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.text(l10n.navAbout)));
      await tester.pumpAndSettle();

      expect(colorOf(l10n.navAbout), colors.onBrand);
    });

    testWidgets('ekran okuyucu menü linklerini etiketli buton, menü '
        'başlığını başlık olarak duyurur', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(_fullFooter());

        expect(
          tester.getSemantics(
            find.byKey(const ValueKey('landing-footer-link-team')),
          ),
          matchesSemantics(
            label: l10n.navTeam,
            isButton: true,
            hasTapAction: true,
            isFocusable: true,
            hasFocusAction: true,
          ),
        );
        expect(
          tester.getSemantics(find.text(l10n.navMenuTitle.trUpper())),
          matchesSemantics(label: l10n.navMenuTitle.trUpper(), isHeader: true),
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('"Sayfanın başına git" onBackToTop çağırır', (tester) async {
      var calls = 0;
      await tester.pumpApp(_fullFooter(onBackToTop: () => calls++));

      final link = find.byKey(const ValueKey('landing-footer-back-to-top'));
      expect(
        tester.getSize(link).height,
        greaterThanOrEqualTo(TfSizes.tapTarget),
      );
      await tester.tap(find.text(l10n.navHome));
      await tester.pump();

      expect(calls, 1);
    });

    testWidgets(
      '"Sayfanın başına git" geri çağrı yokken kaydırma alanını başa alır',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await tester.pumpApp(
          Scaffold(
            body: SingleChildScrollView(
              controller: controller,
              child: const Column(
                children: [
                  SizedBox(height: TfSizes.drawerWidth * 4),
                  LandingFooter(year: 2026),
                ],
              ),
            ),
          ),
        );
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(controller.offset, greaterThan(0));

        await tester.tap(find.text(l10n.navHome));
        await tester.pumpAndSettle();

        expect(controller.offset, 0);
      },
    );

    testWidgets('"Sayfanın başına git" üzerine gelince altı çizilir', (
      tester,
    ) async {
      await tester.pumpApp(_fullFooter());
      final context = tester.element(find.byType(LandingFooter));

      TextStyle styleOf() => tester
          .widget<AnimatedDefaultTextStyle>(
            find
                .ancestor(
                  of: find.text(l10n.navHome),
                  matching: find.byType(AnimatedDefaultTextStyle),
                )
                .first,
          )
          .style;

      expect(styleOf().decoration, TextDecoration.none);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.text(l10n.navHome)));
      await tester.pumpAndSettle();

      expect(styleOf().decoration, TextDecoration.underline);
      expect(styleOf().decorationColor, context.tf.colors.accent);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('menüyle birlikte taşma yok — $size', (tester) async {
        await tester.pumpApp(_fullFooter(), size: size);

        expect(find.text(l10n.navSocials), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('LandingFooter · göz kırpan yıldızlar (D-52)', () {
    testWidgets('arkada seyrek yıldızlar var ve yalnız göz kırpar', (
      tester,
    ) async {
      allowSpaceMotion();
      await tester.pumpApp(_fullFooter(), settle: false);
      await tester.pump();

      final field = tester.widget<TfStarField>(find.byType(TfStarField));
      expect(field.density, TfStarDensity.sparse);
      expect(field.seed, LandingFooter.starSeed);
      // Bölümlerin tohumlarından (bölüm sırası) farklı.
      expect(
        LandingSectionId.values.map((id) => id.index),
        isNot(contains(LandingFooter.starSeed)),
      );
      await expectTwinkleOnly(tester, find.byType(LandingFooter));
    });

    testWidgets('hareket azaltma açıkken yıldız yok (önceki görüntü)', (
      tester,
    ) async {
      allowSpaceMotion();
      await tester.pumpApp(reduceMotion(_fullFooter()));

      expectNoStarsWithoutMotion(tester, find.byType(LandingFooter));
    });

    testWidgets('ekrandan çıkınca saat durur', (tester) async {
      allowSpaceMotion();
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            controller: controller,
            child: const Column(
              children: [
                SizedBox(height: 3000),
                LandingFooter(year: 2026, address: _sampleAddress),
              ],
            ),
          ),
        ),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isFalse);

      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);

      controller.jumpTo(0);
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('$size: göz kırparken taşma yok', (tester) async {
        allowSpaceMotion();
        await tester.pumpApp(_fullFooter(), size: size, settle: false);
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 250));
        }

        expect(tester.takeException(), isNull);
      });
    }
  });
}
