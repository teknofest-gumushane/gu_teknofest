import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/applications/view/admin_application_detail_view.dart';
import 'package:gu_teknofest/features/admin/applications/view/admin_applications_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_join_application_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

final _sampleActive = JoinApplicationModel(
  id: 'app-1',
  firstName: 'Örnek',
  lastName: 'Başvuran',
  classYear: '2. sınıf',
  department: 'Bilgisayar Mühendisliği',
  email: 'ornek@ornek.test',
  phone: '+905550000000',
  about: 'Kısa örnek açıklama.',
  kvkkAccepted: true,
  kvkkVersion: 'taslak',
  createdAt: DateTime.utc(2026, 12, 1, 11, 30),
);

final _sampleDeleted = JoinApplicationModel(
  id: 'app-2',
  firstName: 'Silinmiş',
  lastName: 'Aday',
  classYear: '3. sınıf',
  department: 'Yazılım Mühendisliği',
  email: 'silinmis@ornek.test',
  phone: '+905550000001',
  isDeleted: true,
  createdAt: DateTime.utc(2026, 11, 20, 9),
);

const _adminSession = SessionState(
  status: AuthStatus.signedIn,
  uid: 'admin-1',
  email: 'yonetici@ornek.test',
  isAdmin: true,
);

void main() {
  late AppLocalizations l10n;
  late FakeJoinApplicationRepository repository;

  setUpAll(() async {
    await preloadAdminRoutes();
    l10n = await loadL10n();
  });

  setUp(() async {
    await setUpTestDependencies();
    repository = FakeJoinApplicationRepository()
      ..fetchResult = FirebaseSuccess([_sampleActive])
      ..deletedResult = FirebaseSuccess([_sampleDeleted]);
    await GetIt.I.unregister<JoinApplicationRepository>();
    GetIt.I.registerSingleton<JoinApplicationRepository>(repository);
  });

  testWidgets(
    'dolu listede ad soyad, meta ve tarih rozeti görünür; e-posta ve telefon yok',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(const Scaffold(body: AdminApplicationsView()));

        final fullName = l10n.adminApplicationFullName(
          _sampleActive.firstName,
          _sampleActive.lastName,
        );
        expect(find.text(fullName), findsOneWidget);
        expect(
          find.text(
            l10n.adminApplicationMeta(
              _sampleActive.classYear,
              _sampleActive.department,
            ),
          ),
          findsOneWidget,
        );
        expect(find.text(_sampleActive.email), findsNothing);
        expect(find.text(_sampleActive.phone), findsNothing);
        expect(
          find.bySemanticsLabel(l10n.adminApplicationViewSemantics(fullName)),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('yükleniyor, hata + tekrar dene ve boş durumlar çalışır', (
    tester,
  ) async {
    final pending = Completer<FirestoreResult<List<JoinApplicationModel>>>();
    repository.pendingFetch = pending;

    await tester.pumpApp(
      const Scaffold(body: AdminApplicationsView()),
      settle: false,
    );
    await tester.pump();

    expect(find.byType(TfLoadingState), findsOneWidget);

    pending.complete(const FirebaseFailure(FirestoreError.unavailable));
    await tester.pumpAndSettle();

    expect(find.byType(TfErrorState), findsOneWidget);
    expect(find.text(l10n.adminApplicationsErrorMessage), findsOneWidget);

    repository.fetchResult = const FirebaseSuccess([]);
    await tester.tap(find.text(l10n.commonRetry));
    await tester.pumpAndSettle();

    expect(find.byType(TfEmptyState), findsOneWidget);
    expect(find.text(l10n.adminApplicationsEmptyTitle), findsOneWidget);

    repository.deletedResult = const FirebaseSuccess([]);
    await tester.tap(find.byType(TfSwitch));
    await tester.pumpAndSettle();

    expect(find.text(l10n.adminApplicationsDeletedEmptyTitle), findsOneWidget);
  });

  testWidgets('ayrıntı düğmesi yalnızca kimlik içeren adrese gider', (
    tester,
  ) async {
    final session = ValueNotifier<SessionState>(_adminSession);
    final router = AppRouter.create(
      initialLocation: AppPaths.adminApplications,
      session: session,
    );
    addTearDown(() {
      router.dispose();
      session.dispose();
    });

    await tester.pumpRouter(router);

    final fullName = l10n.adminApplicationFullName(
      _sampleActive.firstName,
      _sampleActive.lastName,
    );
    await tester.tap(
      find.byTooltip(l10n.adminApplicationViewSemantics(fullName)),
    );
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/admin/applications/${_sampleActive.id}',
    );
    expect(find.byType(AdminApplicationDetailView), findsOneWidget);
  });

  testWidgets(
    'silme onayı: vazgeç çağrı yapmaz, onay siler ve kişisel verisiz bildirir',
    (tester) async {
      await tester.pumpApp(const Scaffold(body: AdminApplicationsView()));

      final fullName = l10n.adminApplicationFullName(
        _sampleActive.firstName,
        _sampleActive.lastName,
      );
      await tester.tap(find.byTooltip(l10n.commonDeleteSemantics(fullName)));
      await tester.pumpAndSettle();

      // Vazgeç → silme çağrısı yok.
      await tester.tap(find.text(l10n.commonCancel));
      await tester.pumpAndSettle();
      expect(repository.softDeletedIds, isEmpty);
      expect(find.text(fullName), findsOneWidget);

      // Hata senaryosu → satır kalır, hata bildirimi çıkar.
      repository.softDeleteResult = const FirebaseFailure(
        FirestoreError.unavailable,
      );
      await tester.tap(find.byTooltip(l10n.commonDeleteSemantics(fullName)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.commonDelete));
      await tester.pumpAndSettle();

      expect(find.text(l10n.commonActionFailed), findsOneWidget);
      expect(find.text(fullName), findsOneWidget);

      // Başarı senaryosu → satır çıkar, "Silindi." bildirimi çıkar.
      repository.softDeleteResult = const FirebaseSuccess(null);
      await tester.tap(find.byTooltip(l10n.commonDeleteSemantics(fullName)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.commonDelete));
      await tester.pumpAndSettle();

      expect(repository.softDeletedIds, contains(_sampleActive.id));
      expect(find.text(fullName), findsNothing);
      expect(find.text(l10n.commonDeletedMessage), findsOneWidget);
    },
  );

  testWidgets('Silinenleri göster ve geri al onay sormadan çalışır', (
    tester,
  ) async {
    await tester.pumpApp(const Scaffold(body: AdminApplicationsView()));

    await tester.tap(find.byType(TfSwitch));
    await tester.pumpAndSettle();

    final deletedName = l10n.adminApplicationFullName(
      _sampleDeleted.firstName,
      _sampleDeleted.lastName,
    );
    expect(find.text(deletedName), findsOneWidget);
    expect(find.text(l10n.commonDeletedBadge), findsOneWidget);

    await tester.tap(find.byTooltip(l10n.commonRestoreSemantics(deletedName)));
    await tester.pumpAndSettle();

    expect(repository.restoredIds, [_sampleDeleted.id]);
    expect(find.text(deletedName), findsNothing);
    expect(find.text(l10n.commonRestoredMessage), findsOneWidget);
  });

  testWidgets('Tab sırası: Silinenleri göster → ayrıntı → sil', (tester) async {
    await tester.pumpApp(const Scaffold(body: AdminApplicationsView()));

    bool isFocusedInside(Finder finder) {
      final focusContext = FocusManager.instance.primaryFocus?.context;
      if (focusContext == null) return false;
      final target = tester.element(finder);
      if (focusContext == target) return true;
      var found = false;
      focusContext.visitAncestorElements((ancestor) {
        if (ancestor == target) {
          found = true;
          return false;
        }
        return true;
      });
      return found;
    }

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(isFocusedInside(find.byType(TfSwitch)), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(isFocusedInside(find.byType(TfIconButton).at(0)), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(isFocusedInside(find.byType(TfIconButton).at(1)), isTrue);
  });

  group('taşma denetimi (uzun bölüm adıyla)', () {
    final longApp = _sampleActive.copyWith(
      department: 'Çok Uzun Bölüm Adı Elektrik Elektronik ve Otonom Sistemler Mühendisliği Anabilim Dalı',
    );

    for (final size in TfTestSizes.all) {
      testWidgets('taşma yok: ${size.width.toInt()} px', (tester) async {
        repository.fetchResult = FirebaseSuccess([longApp]);

        await tester.pumpApp(
          const Scaffold(body: AdminApplicationsView()),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
