import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/members/view/admin_member_form_view.dart';
import 'package:gu_teknofest/features/admin/members/view/admin_members_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_list_row.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_member_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

const _liveMembers = [
  MemberModel(
    id: 'm1',
    name: 'Ayşe Yılmaz',
    title: 'Kulüp Başkanı',
    displayOrder: 1,
  ),
  MemberModel(id: 'm2', name: 'Mehmet Kaya', displayOrder: 2, isActive: false),
];

const _deletedMembers = [
  MemberModel(
    id: 'm4',
    name: 'Silinmiş Üye',
    displayOrder: 4,
    isDeleted: true,
  ),
];

Finder _addButton(AppLocalizations l10n) =>
    find.widgetWithText(TfButton, l10n.adminMembersAdd);

void main() {
  late AppLocalizations l10n;
  late FakeMemberRepository fake;

  setUpAll(() async {
    await preloadAdminRoutes();
    l10n = await loadL10n();
  });

  setUp(() async {
    await setUpTestDependencies();
    fake = FakeMemberRepository(const FirebaseSuccess(_liveMembers))
      ..deletedResult = const FirebaseSuccess(_deletedMembers);
    await GetIt.I.unregister<MemberRepository>();
    GetIt.I.registerSingleton<MemberRepository>(fake);
  });

  Future<void> pumpMembersRoute(WidgetTester tester) async {
    final session = ValueNotifier<SessionState>(
      const SessionState(
        status: AuthStatus.signedIn,
        uid: 'admin-1',
        email: 'yonetici@ornek.test',
        isAdmin: true,
      ),
    );
    final router = AppRouter.create(
      initialLocation: '${AppPaths.admin}/members',
      session: session,
    );
    addTearDown(() {
      router.dispose();
      session.dispose();
    });
    await tester.pumpRouter(router);
  }

  bool isFocusedAncestor(WidgetTester tester, Finder finder) {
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

  group('AdminMembersView · durumlar', () {
    testWidgets('dolu listede satırlar, sıra ve Pasif rozeti görünür', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminMembersView()));

      expect(fake.includeInactiveCalls, [true]);
      expect(find.byType(TfListRow), findsNWidgets(2));
      expect(find.text('Ayşe Yılmaz'), findsOneWidget);
      expect(find.text('Kulüp Başkanı'), findsOneWidget);
      expect(find.text(l10n.formDisplayOrderBadge(1)), findsOneWidget);
      expect(find.text(l10n.formDisplayOrderBadge(2)), findsOneWidget);
      expect(find.text(l10n.adminMembersInactiveBadge), findsOneWidget);

      final secondRow = tester.widget<TfListRow>(find.byType(TfListRow).at(1));
      expect(secondRow.subtitle, isNull);
    });

    testWidgets('okuma sürerken TfLoadingState görünür', (tester) async {
      final completer = Completer<FirestoreResult<List<MemberModel>>>();
      fake.pending = completer;

      await tester.pumpApp(
        const Scaffold(body: AdminMembersView()),
        settle: false,
      );
      await tester.pump();
      expect(find.byType(TfLoadingState), findsOneWidget);
      expect(find.byType(TfListRow), findsNothing);

      completer.complete(const FirebaseSuccess(_liveMembers));
      await tester.pumpAndSettle();
      expect(find.byType(TfListRow), findsNWidgets(2));
    });

    testWidgets('hata durumunda mesaj görünür ve Tekrar dene okur', (
      tester,
    ) async {
      fake.result = const FirebaseFailure(FirestoreError.unavailable);

      await tester.pumpApp(const Scaffold(body: AdminMembersView()));
      expect(find.byType(TfErrorState), findsOneWidget);
      expect(find.text(l10n.adminMembersErrorMessage), findsOneWidget);

      fake.result = const FirebaseSuccess(_liveMembers);
      await tester.tap(find.widgetWithText(TfButton, l10n.commonRetry));
      await tester.pumpAndSettle();

      expect(find.byType(TfErrorState), findsNothing);
      expect(find.byType(TfListRow), findsNWidgets(2));
    });

    testWidgets('boş canlı ve boş silinenler listesi kendi mesajını gösterir', (
      tester,
    ) async {
      fake
        ..result = const FirebaseSuccess([])
        ..deletedResult = const FirebaseSuccess([]);

      await tester.pumpApp(const Scaffold(body: AdminMembersView()));
      expect(find.text(l10n.adminMembersEmptyTitle), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TfEmptyState),
          matching: find.text(l10n.adminMembersAdd),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text(l10n.commonShowDeleted));
      await tester.pumpAndSettle();
      expect(find.text(l10n.adminMembersDeletedEmptyTitle), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TfEmptyState),
          matching: find.text(l10n.adminMembersAdd),
        ),
        findsNothing,
      );
    });
  });

  group('AdminMembersView · silme, silinenler ve geri alma', () {
    testWidgets(
      'sil: Vazgeç çağırmaz; hata kaydı korur; onay kaydı kaldırır',
      (tester) async {
        await tester.pumpApp(const Scaffold(body: AdminMembersView()));
        final deleteButton = find.byTooltip(
          l10n.commonDeleteSemantics('Ayşe Yılmaz'),
        );

        // Vazgeç → çağrı yok.
        await tester.tap(deleteButton);
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsOneWidget);
        expect(
          find.text(l10n.commonDeleteConfirmTitle('Ayşe Yılmaz')),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(TfButton, l10n.commonCancel));
        await tester.pumpAndSettle();
        expect(fake.softDeletedIds, isEmpty);

        // Onay + hata → satır kalır, hata bildirimi.
        fake.softDeleteResult = const FirebaseFailure(
          FirestoreError.unavailable,
        );
        await tester.tap(deleteButton);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TfButton, l10n.commonDelete));
        await tester.pumpAndSettle();
        expect(find.text(l10n.commonActionFailed), findsOneWidget);
        expect(find.byType(TfListRow), findsNWidgets(2));

        // Onay + başarı → satır gider, bildirim.
        fake.softDeleteResult = const FirebaseSuccess(null);
        await tester.tap(deleteButton);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TfButton, l10n.commonDelete));
        await tester.pumpAndSettle();
        expect(fake.softDeletedIds, ['m1', 'm1']);
        expect(find.text(l10n.commonDeletedMessage), findsOneWidget);
        expect(find.text('Ayşe Yılmaz'), findsNothing);
        expect(find.byType(TfListRow), findsOneWidget);
      },
    );

    testWidgets('Silinenleri göster soluk satır gösterir; geri al çalışır', (
      tester,
    ) async {
      await tester.pumpApp(const Scaffold(body: AdminMembersView()));

      await tester.tap(find.text(l10n.commonShowDeleted));
      await tester.pumpAndSettle();
      expect(fake.fetchDeletedCount, 1);
      final row = tester.widget<TfListRow>(find.byType(TfListRow));
      expect(row.isMuted, isTrue);
      expect(find.text(l10n.commonDeletedBadge), findsOneWidget);
      expect(
        find.byTooltip(l10n.commonEditSemantics('Silinmiş Üye')),
        findsNothing,
      );

      // Hata → bildirim, satır kalır, onay sorulmaz.
      fake.restoreResult = const FirebaseFailure(FirestoreError.unavailable);
      await tester.tap(
        find.byTooltip(l10n.commonRestoreSemantics('Silinmiş Üye')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TfDialog), findsNothing);
      expect(find.text(l10n.commonActionFailed), findsOneWidget);
      expect(find.byType(TfListRow), findsOneWidget);

      // Başarı → satır silinenlerden çıkar.
      fake.restoreResult = const FirebaseSuccess(null);
      await tester.tap(
        find.byTooltip(l10n.commonRestoreSemantics('Silinmiş Üye')),
      );
      await tester.pumpAndSettle();
      expect(fake.restoredIds, ['m4', 'm4']);
      expect(find.text(l10n.commonRestoredMessage), findsOneWidget);
      expect(find.text(l10n.adminMembersDeletedEmptyTitle), findsOneWidget);
    });
  });

  group('AdminMembersView · gezinme, klavye ve genişlikler', () {
    testWidgets('Yeni üye /new, düzenle /:id/edit sayfasına gider', (
      tester,
    ) async {
      await pumpMembersRoute(tester);

      await tester.tap(_addButton(l10n));
      await tester.pumpAndSettle();
      final createForm = tester.widget<AdminMemberFormView>(
        find.byType(AdminMemberFormView),
      );
      expect(createForm.id, isNull);

      await tester.ensureVisible(
        find.widgetWithText(TfButton, l10n.commonCancel),
      );
      await tester.tap(find.widgetWithText(TfButton, l10n.commonCancel));
      await tester.pumpAndSettle();
      expect(find.byType(AdminMembersView), findsOneWidget);

      await tester.tap(find.byTooltip(l10n.commonEditSemantics('Ayşe Yılmaz')));
      await tester.pumpAndSettle();
      final editForm = tester.widget<AdminMemberFormView>(
        find.byType(AdminMemberFormView),
      );
      expect(editForm.id, 'm1');
    });

    testWidgets('Tab ile Yeni üye, Silinenleri göster ve satır düğmelerine '
        'ulaşılır; etiketler üyenin adını içerir', (tester) async {
      await tester.pumpApp(const Scaffold(body: AdminMembersView()));

      Finder iconButton(String label) => find.byWidgetPredicate(
        (w) => w is TfIconButton && w.label == label,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(isFocusedAncestor(tester, _addButton(l10n)), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(isFocusedAncestor(tester, find.byType(TfSwitch)), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        isFocusedAncestor(
          tester,
          iconButton(l10n.commonEditSemantics('Ayşe Yılmaz')),
        ),
        isTrue,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        isFocusedAncestor(
          tester,
          iconButton(l10n.commonDeleteSemantics('Ayşe Yılmaz')),
        ),
        isTrue,
      );
    });

    for (final size in TfTestSizes.all) {
      testWidgets('uzun ad ve ünvanla taşma yok — ${size.width.toInt()} px', (
        tester,
      ) async {
        fake.result = const FirebaseSuccess([
          MemberModel(
            id: 'm-long',
            name:
                'Abdurrahman Muhammed Emin Gümüşhaneli Karadenizli '
                'Uzunsoyadlıoğlu',
            title:
                'Yazılım, Elektronik ve Mekanik Ekiplerinin Ortak Koordinatörü '
                've Teknofest Takım Kaptanı',
            displayOrder: 9999,
            isActive: false,
          ),
        ]);

        await tester.pumpApp(
          const Scaffold(body: AdminMembersView()),
          size: size,
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(TfListRow), findsOneWidget);
      });
    }
  });
}
