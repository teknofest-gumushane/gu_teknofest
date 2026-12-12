import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/widget/member_card.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

const _member = MemberModel(
  id: 'm1',
  name: 'Ayşe Demir',
  title: 'Kulüp Başkanı',
  description: 'Bilgisayar Mühendisliği, 4. sınıf',
  displayOrder: 1,
);

const _photoMember = MemberModel(
  id: 'm2',
  name: 'Mehmet Yılmaz',
  title: 'Yazılım Sorumlusu',
  imagePath: 'members/m2/20261001T100001Z_0000000000000001.jpg',
  displayOrder: 2,
);

Widget _host(MemberModel member) => Scaffold(
  body: Center(
    child: SizedBox(
      width: TfSizes.memberCardMaxWidth,
      child: MemberCard(member: member),
    ),
  ),
);

BoxDecoration _surface(WidgetTester tester) {
  final container = tester.widget<AnimatedContainer>(
    find.byKey(const ValueKey('member-card-surface')),
  );
  return container.decoration! as BoxDecoration;
}

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  setUp(() async {
    await ProjectDependency.reset();
    GetIt.I.registerSingleton<ImageUrlRepository>(
      const MockImageUrlRepository(),
    );
    addTearDown(ProjectDependency.reset);
  });

  group('MemberCard', () {
    testWidgets(
      'ad, ünvan, açıklama, baş harfler, şerit, yıldızlar ve yörünge çizilir',
      (tester) async {
        await tester.pumpApp(_host(_member));

        expect(find.text('Ayşe Demir'), findsOneWidget);
        expect(find.text('Kulüp Başkanı'), findsOneWidget);
        expect(find.text('Bilgisayar Mühendisliği, 4. sınıf'), findsOneWidget);
        expect(find.text('AD'), findsOneWidget);
        expect(find.byType(TfNetworkImage), findsNothing);

        expect(find.byKey(const ValueKey('member-card-band')), findsOneWidget);
        final band = tester.getSize(
          find.byKey(const ValueKey('member-card-band')),
        );
        expect(band.height, TfSizes.memberBandHeight);
        expect(find.byType(TfStarField), findsOneWidget);
        expect(find.byType(TfOrbitRings), findsOneWidget);
        expect(
          tester.getSize(find.byKey(const ValueKey('member-card-orbit'))),
          const Size.square(TfSizes.avatar + 2 * TfSizes.avatarOrbitInset),
        );
      },
    );

    testWidgets('görseli olan üyede TfNetworkImage çizilir', (
      tester,
    ) async {
      await tester.pumpApp(_host(_photoMember));

      expect(find.byType(TfNetworkImage), findsOneWidget);
      expect(find.text('Mehmet Yılmaz'), findsOneWidget);
      expect(find.text('Yazılım Sorumlusu'), findsOneWidget);
    });

    testWidgets('ekran okuyucu etiketi "ad, ünvan" tek düğümdür', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(_host(_member));

        expect(
          find.bySemanticsLabel(
            l10n.teamMemberSemantics(_member.name, _member.title),
          ),
          findsOneWidget,
        );
        // İç metinler ayrıca okunmaz.
        expect(find.bySemanticsLabel('Ayşe Demir'), findsNothing);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('üzerine gelince yükselir, çerçeve koyulaşır ve gölge alır', (
      tester,
    ) async {
      await tester.pumpApp(_host(_member));

      final band = find.byKey(const ValueKey('member-card-band'));
      final restTop = tester.getTopLeft(band).dy;
      final rest = _surface(tester);
      expect(rest.boxShadow, isEmpty);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.byType(MemberCard)));
      await tester.pumpAndSettle();

      final hovered = _surface(tester);
      expect(hovered.boxShadow, TfShadows.memberCardHover);
      expect(
        (hovered.border! as Border).top.color,
        isNot((rest.border! as Border).top.color),
      );
      expect(
        restTop - tester.getTopLeft(band).dy,
        moreOrLessEquals(TfSizes.cardLift),
      );

      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_surface(tester).boxShadow, isEmpty);
      expect(tester.getTopLeft(band).dy, moreOrLessEquals(restTop));
    });

    for (final size in TfTestSizes.all) {
      testWidgets('uzun metinlerle taşma yok — $size', (tester) async {
        await tester.pumpApp(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: TfSizes.memberCardBasis,
                child: MemberCard(
                  member: MemberModel(
                    id: 'l1',
                    name: 'Abdurrahman Mustafa Kılıçarslan',
                    title: 'Otonom Sistemler ve Yapay Zekâ Koordinatörü',
                    description: 'Gümüşhane Üniversitesi ' * 10,
                    displayOrder: 1,
                  ),
                ),
              ),
            ),
          ),
          size: size,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
