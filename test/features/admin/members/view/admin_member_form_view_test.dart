import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/members/view/admin_member_form_view.dart';
import 'package:gu_teknofest/features/admin/members/view/admin_members_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_member_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

const _members = [
  MemberModel(
    id: 'm1',
    name: 'Ayşe Yılmaz',
    title: 'Kulüp Başkanı',
    description: 'Bilgisayar Mühendisliği',
    imagePath: 'members/m1/foto.jpg',
    displayOrder: 1,
  ),
  MemberModel(id: 'm2', name: 'Mehmet Kaya', displayOrder: 3, isActive: false),
];

Finder _fieldByLabel(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is TfTextField && w.label == label),
  matching: find.byType(TextField),
);

void main() {
  late AppLocalizations l10n;
  late FakeMemberRepository fake;

  setUpAll(() async {
    await preloadAdminRoutes();
    l10n = await loadL10n();
  });

  setUp(() async {
    await setUpTestDependencies();
    fake = FakeMemberRepository(const FirebaseSuccess(_members));
    await GetIt.I.unregister<MemberRepository>();
    GetIt.I.registerSingleton<MemberRepository>(fake);
  });

  String fieldText(WidgetTester tester, String label) =>
      tester.widget<TextField>(_fieldByLabel(label)).controller!.text;

  bool switchValue(WidgetTester tester) =>
      tester.widget<TfSwitch>(find.byType(TfSwitch)).value;

  Future<void> tapButton(WidgetTester tester, String label) async {
    final button = find.widgetWithText(TfButton, label);
    await tester.ensureVisible(button);
    await tester.tap(button);
  }

  Future<GoRouter> pumpRoute(WidgetTester tester, String location) async {
    final session = ValueNotifier<SessionState>(
      const SessionState(
        status: AuthStatus.signedIn,
        uid: 'admin-1',
        email: 'yonetici@ornek.test',
        isAdmin: true,
      ),
    );
    final router = AppRouter.create(
      initialLocation: location,
      session: session,
    );
    addTearDown(() {
      router.dispose();
      session.dispose();
    });
    await tester.pumpRouter(router);
    return router;
  }

  String currentPath(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.path;

  group('AdminMemberFormView · yükleme durumları', () {
    testWidgets('yüklenirken TfLoadingState, hatada Tekrar dene çalışır', (
      tester,
    ) async {
      final completer = Completer<FirestoreResult<List<MemberModel>>>();
      fake.pending = completer;

      await tester.pumpApp(
        const Scaffold(body: AdminMemberFormView()),
        settle: false,
      );
      await tester.pump();
      expect(find.byType(TfLoadingState), findsOneWidget);

      completer.complete(const FirebaseFailure(FirestoreError.unavailable));
      await tester.pumpAndSettle();
      expect(find.byType(TfErrorState), findsOneWidget);
      expect(find.text(l10n.commonLoadFailed), findsOneWidget);

      fake.result = const FirebaseSuccess(_members);
      await tester.tap(find.widgetWithText(TfButton, l10n.commonRetry));
      await tester.pumpAndSettle();
      expect(find.byType(TfErrorState), findsNothing);
      expect(fieldText(tester, l10n.formDisplayOrder), '4');
      expect(fake.includeInactiveCalls, [true, true]);
    });

    testWidgets('bilinmeyen kimlikte Kayıt bulunamadı ve Listeye dön çalışır', (
      tester,
    ) async {
      final router = await pumpRoute(
        tester,
        '${AppPaths.admin}/members/yok/edit',
      );

      expect(find.byType(TfEmptyState), findsOneWidget);
      expect(find.text(l10n.commonRecordNotFound), findsOneWidget);

      await tester.tap(find.widgetWithText(TfButton, l10n.commonBackToList));
      await tester.pumpAndSettle();
      expect(find.byType(AdminMembersView), findsOneWidget);
      expect(currentPath(router), '${AppPaths.admin}/members');
    });
  });

  group('AdminMemberFormView · ekleme ve düzenleme', () {
    testWidgets('eklemede sıra önerilen değerle, anahtar açık başlar', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminMemberFormView()));

      expect(find.text(l10n.adminMemberFormCreateTitle), findsOneWidget);
      expect(fieldText(tester, l10n.formDisplayOrder), '4');
      expect(fieldText(tester, l10n.adminMemberFormName), isEmpty);
      expect(switchValue(tester), isTrue);
      expect(find.byType(TfNetworkImage), findsNothing);
    });

    testWidgets('düzenlemede alanlar dolar ve fotoğraf önizlemesi görünür', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminMemberFormView(id: 'm1')));

      expect(find.text(l10n.adminMemberFormEditTitle), findsOneWidget);
      expect(fieldText(tester, l10n.adminMemberFormName), 'Ayşe Yılmaz');
      expect(fieldText(tester, l10n.adminMemberFormTitle), 'Kulüp Başkanı');
      expect(
        fieldText(tester, l10n.formDescription),
        'Bilgisayar Mühendisliği',
      );
      expect(fieldText(tester, l10n.formDisplayOrder), '1');
      expect(switchValue(tester), isTrue);
      final preview = tester.widget<TfNetworkImage>(
        find.byType(TfNetworkImage),
      );
      expect(preview.path, 'members/m1/foto.jpg');
      expect(preview.aspectRatio, 1);
    });

    testWidgets('pasif üyede anahtar kapalı başlar, önizleme yok', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminMemberFormView(id: 'm2')));

      expect(switchValue(tester), isFalse);
      expect(find.byType(TfNetworkImage), findsNothing);
    });
  });

  group('AdminMemberFormView · kaydetme', () {
    testWidgets('boş kaydet hata gösterir ve odak ad alanına gider', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminMemberFormView()));

      await tapButton(tester, l10n.commonSave);
      await tester.pump();

      expect(find.text(l10n.formErrorRequired), findsOneWidget);
      expect(fake.savedItems, isEmpty);
      final nameField = tester.widget<TfTextField>(
        find.byWidgetPredicate(
          (w) => w is TfTextField && w.label == l10n.adminMemberFormName,
        ),
      );
      expect(nameField.focusNode?.hasFocus, isTrue);

      // Alan değişince hatası kalkar.
      await tester.enterText(_fieldByLabel(l10n.adminMemberFormName), 'A');
      await tester.pump();
      expect(find.text(l10n.formErrorRequired), findsNothing);
    });

    testWidgets(
      'geçerli kaydet savedItems yazar, listeye döner, listeyi yeniden okur '
      've Kaydedildi gösterir',
      (tester) async {
        final router = await pumpRoute(
          tester,
          '${AppPaths.admin}/members/new',
        );
        final fetchesBefore = fake.fetchCount;

        await tester.enterText(
          _fieldByLabel(l10n.adminMemberFormName),
          'Yeni Üye',
        );
        await tester.enterText(
          _fieldByLabel(l10n.adminMemberFormTitle),
          'Yazılım ekibi',
        );
        await tapButton(tester, l10n.commonSave);
        await tester.pumpAndSettle();

        final sent = fake.savedItems.single;
        expect(sent.name, 'Yeni Üye');
        expect(sent.title, 'Yazılım ekibi');
        expect(sent.displayOrder, 4);
        expect(sent.isActive, isTrue);
        expect(currentPath(router), '${AppPaths.admin}/members');
        expect(find.byType(AdminMembersView), findsOneWidget);
        expect(fake.fetchCount, greaterThan(fetchesBefore));
        expect(find.text(l10n.commonSaved), findsOneWidget);
      },
    );

    testWidgets('kayıt hatasında sayfada kalınır ve değerler korunur', (
      tester,
    ) async {
      fake.saveResult = const FirebaseFailure(FirestoreError.unavailable);
      final router = await pumpRoute(tester, '${AppPaths.admin}/members/new');

      await tester.enterText(
        _fieldByLabel(l10n.adminMemberFormName),
        'Yeni Üye',
      );
      await tapButton(tester, l10n.commonSave);
      await tester.pumpAndSettle();

      expect(find.byType(AdminMemberFormView), findsOneWidget);
      expect(currentPath(router), '${AppPaths.admin}/members/new');
      expect(find.text(l10n.commonSaveFailed), findsOneWidget);
      expect(fieldText(tester, l10n.adminMemberFormName), 'Yeni Üye');
    });

    testWidgets('Vazgeç kaydetmeden /admin/members listesine döner', (
      tester,
    ) async {
      final router = await pumpRoute(tester, '${AppPaths.admin}/members/new');

      await tapButton(tester, l10n.commonCancel);
      await tester.pumpAndSettle();

      expect(fake.savedItems, isEmpty);
      expect(currentPath(router), '${AppPaths.admin}/members');
      expect(find.byType(AdminMembersView), findsOneWidget);
    });
  });

  group('AdminMemberFormView · klavye ve genişlikler', () {
    testWidgets(
      'Tab sırası tablo sırası, anahtar Space ile değişir, ardından Vazgeç ve '
      'Kaydet gelir',
      (tester) async {
        await tester.pumpApp(const Scaffold(body: AdminMemberFormView()));

        bool isFocusedField(String label) => tester
            .widget<TfTextField>(
              find.byWidgetPredicate(
                (w) => w is TfTextField && w.label == label,
              ),
            )
            .focusNode!
            .hasFocus;

        bool isFocusedAncestor(Finder finder) {
          final focused = primaryFocus?.context;
          if (focused == null) return false;
          final target = tester.element(finder);
          if (focused == target) return true;
          var found = false;
          focused.visitAncestorElements((ancestor) {
            if (ancestor == target) {
              found = true;
              return false;
            }
            return true;
          });
          return found;
        }

        await tester.tap(_fieldByLabel(l10n.adminMemberFormName));
        await tester.pump();

        for (final label in [
          l10n.adminMemberFormName,
          l10n.adminMemberFormTitle,
          l10n.formDescription,
          l10n.formDisplayOrder,
        ]) {
          expect(isFocusedField(label), isTrue, reason: label);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }

        expect(isFocusedAncestor(find.byType(TfSwitch)), isTrue);
        expect(switchValue(tester), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(switchValue(tester), isFalse);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(
          isFocusedAncestor(find.widgetWithText(TfButton, l10n.commonCancel)),
          isTrue,
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(
          isFocusedAncestor(find.widgetWithText(TfButton, l10n.commonSave)),
          isTrue,
        );
      },
    );

    for (final size in TfTestSizes.all) {
      testWidgets(
        'uzun ad, ünvan ve fotoğrafla taşma yok — ${size.width.toInt()} px',
        (tester) async {
          fake.result = const FirebaseSuccess([
            MemberModel(
              id: 'm-long',
              name:
                  'Abdurrahman Muhammed Emin Gümüşhaneli Karadenizli '
                  'Uzunsoyadlıoğlu',
              title:
                  'Yazılım, Elektronik ve Mekanik Ekiplerinin Ortak '
                  'Koordinatörü ve Teknofest Takım Kaptanı',
              description:
                  'Uzun üye açıklaması satırı. Uzun üye açıklaması satırı. '
                  'Uzun üye açıklaması satırı. Uzun üye açıklaması satırı.',
              imagePath: 'members/m-long/foto.jpg',
              displayOrder: 9999,
            ),
          ]);

          await tester.pumpApp(
            const Scaffold(body: AdminMemberFormView(id: 'm-long')),
            size: size,
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(TfNetworkImage), findsOneWidget);
        },
      );
    }
  });
}
