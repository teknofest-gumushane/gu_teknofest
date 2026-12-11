import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/applications/view/admin_application_detail_view.dart';
import 'package:gu_teknofest/features/admin/applications/view/admin_applications_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_join_application_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

final _sampleApp = JoinApplicationModel(
  id: 'app-1',
  firstName: 'Örnek',
  lastName: 'Başvuran',
  classYear: '2. sınıf',
  department: 'Bilgisayar Mühendisliği',
  email: 'ornek@ornek.test',
  phone: '+905550000000',
  about: 'Otonom araç ekibinde çalışmak istiyorum.',
  kvkkAccepted: true,
  kvkkVersion: 'taslak',
  createdAt: DateTime.utc(2026, 12, 1, 11, 30),
);

const _legacyNoAboutApp = JoinApplicationModel(
  id: 'app-legacy',
  firstName: 'Eski',
  lastName: 'Kayıt',
  classYear: '1. sınıf',
  department: 'Makine Mühendisliği',
  email: 'eski@ornek.test',
  phone: '+905550000002',
);

const _deletedApp = JoinApplicationModel(
  id: 'app-deleted',
  firstName: 'Silinmiş',
  lastName: 'Kayıt',
  classYear: '4. sınıf',
  department: 'Yazılım Mühendisliği',
  email: 'silinmis@ornek.test',
  phone: '+905550000003',
  isDeleted: true,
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
      ..fetchResult = FirebaseSuccess([_sampleApp, _legacyNoAboutApp])
      ..deletedResult = const FirebaseSuccess([_deletedApp]);
    await GetIt.I.unregister<JoinApplicationRepository>();
    GetIt.I.registerSingleton<JoinApplicationRepository>(repository);
  });

  testWidgets(
    'yedi alan, tarih, KVKK onayı görünür; silme düğmesi yoktur; çiftler tek parça okunur',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(
          const Scaffold(body: AdminApplicationDetailView(id: 'app-1')),
        );

        expect(find.text(l10n.adminApplicationDetailTitle), findsOneWidget);
        expect(find.text(_sampleApp.firstName), findsOneWidget);
        expect(find.text(_sampleApp.lastName), findsOneWidget);
        expect(find.text(_sampleApp.classYear), findsOneWidget);
        expect(find.text(_sampleApp.department), findsOneWidget);
        expect(find.text(_sampleApp.email), findsOneWidget);
        expect(find.text(_sampleApp.phone), findsOneWidget);
        expect(find.text(_sampleApp.about!), findsOneWidget);

        final dateText = l10n.adminApplicationSubmittedAtValue(
          _sampleApp.createdAt!.trLongDate,
          _sampleApp.createdAt!.trTime,
        );
        expect(find.text(dateText), findsOneWidget);
        expect(
          find.text(l10n.adminApplicationKvkkAccepted('taslak')),
          findsOneWidget,
        );

        // Silme düğmesi yoktur.
        expect(
          find.byWidgetPredicate(
            (w) => w is TfIcon && w.icon == TfIcons.delete,
          ),
          findsNothing,
        );

        // Her çift ekran okuyucuda tek parça okunur.
        expect(
          find.bySemanticsLabel(
            l10n.adminApplicationFieldSemantics(
              l10n.joinFormEmail,
              _sampleApp.email,
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(
            l10n.adminApplicationFieldSemantics(
              l10n.joinFormPhone,
              _sampleApp.phone,
            ),
          ),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'about null ise Belirtilmemiş, kvkkAccepted false ise Kayıtlı onay yok görünür',
    (tester) async {
      await tester.pumpApp(
        const Scaffold(body: AdminApplicationDetailView(id: 'app-legacy')),
      );

      expect(find.text(l10n.adminApplicationNoAbout), findsOneWidget);
      expect(find.text(l10n.adminApplicationKvkkMissing), findsOneWidget);
      expect(find.text(l10n.adminApplicationSubmittedAt), findsNothing);
    },
  );

  testWidgets('silinmiş başvuruda Silindi rozeti görünür', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: AdminApplicationDetailView(id: 'app-deleted')),
    );

    expect(find.text(l10n.commonDeletedBadge), findsOneWidget);
    expect(find.text(_deletedApp.firstName), findsOneWidget);
  });

  testWidgets('bilinmeyen kimlikte kayıt bulunamadı görünür', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: AdminApplicationDetailView(id: 'yok')),
    );

    expect(find.byType(TfEmptyState), findsOneWidget);
    expect(find.text(l10n.commonRecordNotFound), findsOneWidget);
    expect(find.text(l10n.commonBackToList), findsOneWidget);
  });

  testWidgets('yükleniyor ve yükleme hatası + tekrar dene durumları çalışır', (
    tester,
  ) async {
    final pending = Completer<FirestoreResult<List<JoinApplicationModel>>>();
    repository.pendingFetch = pending;

    await tester.pumpApp(
      const Scaffold(body: AdminApplicationDetailView(id: 'app-1')),
      settle: false,
    );
    await tester.pump();

    expect(find.byType(TfLoadingState), findsOneWidget);

    pending.complete(const FirebaseFailure(FirestoreError.unavailable));
    await tester.pumpAndSettle();

    expect(find.byType(TfErrorState), findsOneWidget);
    expect(find.text(l10n.commonLoadFailed), findsOneWidget);

    repository.fetchResult = FirebaseSuccess([_sampleApp]);
    await tester.tap(find.text(l10n.commonRetry));
    await tester.pumpAndSettle();

    expect(find.text(_sampleApp.email), findsOneWidget);
  });

  testWidgets(
    'Listeye dön düğmesi /admin/applications adresine gider ve Tab ulaşır',
    (
      tester,
    ) async {
      final session = ValueNotifier<SessionState>(_adminSession);
      final router = AppRouter.create(
        initialLocation: '/admin/applications/app-1',
        session: session,
      );
      addTearDown(() {
        router.dispose();
        session.dispose();
      });

      await tester.pumpRouter(router);

      final backButton = find.byWidgetPredicate(
        (w) => w is TfButton && w.label == l10n.commonBackToList,
      );
      expect(backButton, findsOneWidget);

      bool isBackFocused() {
        final focusContext = FocusManager.instance.primaryFocus?.context;
        if (focusContext == null) return false;
        final target = tester.element(backButton);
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

      for (var i = 0; i < 20 && !isBackFocused(); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(isBackFocused(), isTrue);

      await tester.ensureVisible(backButton);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(AdminApplicationsView), findsOneWidget);
    },
  );

  group('taşma denetimi (1000 karakterlik about ile)', () {
    final longAboutApp = _sampleApp.copyWith(
      department: 'Çok Uzun Bölüm Adı Elektrik Elektronik ve Otonom Sistemler Mühendisliği',
      about: List.filled(
        20,
        'Otonom sistemler ve gömülü yazılım geliştirme deneyimi.',
      ).join(' '),
    );

    for (final size in TfTestSizes.all) {
      testWidgets('taşma yok: ${size.width.toInt()} px', (tester) async {
        repository.fetchResult = FirebaseSuccess([longAboutApp]);

        await tester.pumpApp(
          const Scaffold(body: AdminApplicationDetailView(id: 'app-1')),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
