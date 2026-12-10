import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/view/widget/landing_footer.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/widget/tf_external_link.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_app_clock.dart';
import '../../../fakes/fake_club_info_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

const _sampleAddress = 'Örnek adres, Gümüşhane';
const _sampleEmail = 'ornek@example.com';
const _sampleNote = 'Örnek bilgilendirme notu.';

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
            find.text('${l10n.brandUniversity} ${l10n.brandName}'),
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
          find.text('${l10n.brandUniversity} ${l10n.brandName}'),
          findsOneWidget,
        );
        expect(find.text(l10n.footerCopyright('2026')), findsOneWidget);
        expect(find.byType(TfExternalLink), findsNothing);
        expect(find.byType(TfIcon), findsNothing);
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
      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.icon, TfIcons.location);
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
      testWidgets('hepsi doluyken masaüstünde üç blok yan yana — $size', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            const Scaffold(
              body: SingleChildScrollView(
                child: LandingFooter(
                  year: 2026,
                  address: _sampleAddress,
                  contactEmail: _sampleEmail,
                  note: _sampleNote,
                ),
              ),
            ),
            size: size,
          );

          final brandText = '${l10n.brandUniversity} ${l10n.brandName}';
          final identityTop = math.min(
            tester.getTopLeft(find.byType(TfLogo)).dy,
            tester.getTopLeft(find.text(brandText)).dy,
          );
          final contactTop = tester.getTopLeft(find.text(_sampleAddress)).dy;
          final mediaTop = tester
              .getTopLeft(
                find.bySemanticsLabel(l10n.footerUniversityLogoSemantics),
              )
              .dy;

          expect(contactTop, identityTop);
          expect(mediaTop, identityTop);

          // Soldan sağa sıralıdırlar.
          expect(
            tester.getTopLeft(find.text(_sampleAddress)).dx,
            greaterThan(tester.getTopLeft(find.byType(TfLogo)).dx),
          );
          expect(
            tester
                .getTopLeft(
                  find.bySemanticsLabel(l10n.footerUniversityLogoSemantics),
                )
                .dx,
            greaterThan(tester.getTopLeft(find.text(_sampleAddress)).dx),
          );
        } finally {
          semantics.dispose();
        }
      });
    }

    for (final size in const [TfTestSizes.mobile, TfTestSizes.tablet]) {
      testWidgets('hepsi doluyken dar ekranda üç blok alt alta — $size', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            const Scaffold(
              body: SingleChildScrollView(
                child: LandingFooter(
                  year: 2026,
                  address: _sampleAddress,
                  contactEmail: _sampleEmail,
                  note: _sampleNote,
                ),
              ),
            ),
            size: size,
          );

          final identityBottom = tester.getBottomLeft(find.byType(TfLogo)).dy;
          final contactTop = tester.getTopLeft(find.text(_sampleAddress)).dy;
          final contactBottom = tester
              .getBottomLeft(find.byType(TfExternalLink))
              .dy;
          final mediaTop = tester
              .getTopLeft(
                find.bySemanticsLabel(l10n.footerUniversityLogoSemantics),
              )
              .dy;

          expect(contactTop, greaterThanOrEqualTo(identityBottom));
          expect(mediaTop, greaterThanOrEqualTo(contactBottom));
        } finally {
          semantics.dispose();
        }
      });
    }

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
}
