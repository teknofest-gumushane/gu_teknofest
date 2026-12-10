import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/auth/view/admin_login_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_app_clock.dart';
import '../../../fakes/fake_auth_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;
  late FakeAuthRepository authRepository;

  setUpAll(() async => l10n = await loadL10n());

  Future<void> registerFakes({bool emitInitial = true}) async {
    await ProjectDependency.reset();
    authRepository = FakeAuthRepository(emitInitial: emitInitial);
    GetIt.I
      ..registerSingleton<AuthRepository>(authRepository)
      ..registerSingleton<LoginThrottle>(LoginThrottle(FakeAppClock()));
    addTearDown(() async {
      await authRepository.dispose();
      await ProjectDependency.reset();
    });
  }

  testWidgets(
    'başlık, alanlar, butonlar görünür; şifre göster/gizle düğmesi değiştirir',
    (tester) async {
      await registerFakes();
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(const AdminLoginView());

        expect(find.text(l10n.adminLoginTitle), findsOneWidget);
        expect(find.text(l10n.adminLoginSubtitle), findsOneWidget);
        expect(find.text(l10n.adminLoginEmail), findsOneWidget);
        expect(find.text(l10n.adminLoginPassword), findsOneWidget);
        expect(find.text(l10n.adminLoginSubmit), findsOneWidget);
        expect(find.text(l10n.adminLoginBackToSite), findsOneWidget);

        TextField passwordField() =>
            tester.widgetList<TextField>(find.byType(TextField)).elementAt(1);
        expect(passwordField().obscureText, isTrue);
        expect(
          find.bySemanticsLabel(l10n.adminLoginShowPassword),
          findsOneWidget,
        );

        await tester.tap(find.byType(TfIconButton));
        await tester.pump();

        expect(passwordField().obscureText, isFalse);
        expect(
          find.bySemanticsLabel(l10n.adminLoginHidePassword),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('boş gönderimde iki hata görünür ve odak e-posta alanına gider', (
    tester,
  ) async {
    await registerFakes();
    await tester.pumpApp(const AdminLoginView());

    await tester.tap(find.text(l10n.adminLoginSubmit));
    await tester.pumpAndSettle();

    expect(find.text(l10n.formErrorRequired), findsNWidgets(2));
    final emailField = tester
        .widgetList<TextField>(find.byType(TextField))
        .first;
    expect(emailField.focusNode?.hasFocus, isTrue);
  });

  testWidgets(
    'hatalı girişte hata metni görünür, e-posta korunur ve şifre temizlenir',
    (tester) async {
      await registerFakes();
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(const AdminLoginView());

        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'yonetici@ornek.test');
        await tester.enterText(fields.at(1), 'yanlis-sifre');
        await tester.tap(find.text(l10n.adminLoginSubmit));
        await tester.pumpAndSettle();

        expect(find.text(l10n.adminLoginErrorInvalid), findsOneWidget);
        expect(
          tester.getSemantics(find.text(l10n.adminLoginErrorInvalid)),
          isSemantics(label: l10n.adminLoginErrorInvalid, isLiveRegion: true),
        );

        final textFields = tester
            .widgetList<TextField>(find.byType(TextField))
            .toList();
        expect(textFields[0].controller?.text, 'yonetici@ornek.test');
        expect(textFields[1].controller?.text, isEmpty);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('gönderim sürerken alanlar kilitli ve buton yükleniyor', (
    tester,
  ) async {
    await registerFakes();
    final pending = Completer<AuthResult<AdminSession>>();
    authRepository.pendingSignIn = pending;

    await tester.pumpApp(const AdminLoginView());

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'yonetici@ornek.test');
    await tester.enterText(fields.at(1), 'sifre');
    await tester.tap(find.text(l10n.adminLoginSubmit));
    await tester.pump();

    final textFields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(textFields[0].enabled, isFalse);
    expect(textFields[1].enabled, isFalse);

    final submitButton = tester.widget<TfButton>(
      find.byWidgetPredicate(
        (w) => w is TfButton && w.label == l10n.adminLoginSubmit,
      ),
    );
    expect(submitButton.isLoading, isTrue);

    pending.complete(const FirebaseFailure(AuthError.invalidCredentials));
    await tester.pumpAndSettle();
  });

  testWidgets('oturum unknown iken TfLoadingState gösterilir', (tester) async {
    await registerFakes(emitInitial: false);

    await tester.pumpApp(const AdminLoginView(), settle: false);

    expect(find.byType(TfLoadingState), findsOneWidget);
    expect(find.text(l10n.adminLoginTitle), findsNothing);
  });

  testWidgets('şifre alanında Enter gönderir', (tester) async {
    await registerFakes();
    await tester.pumpApp(const AdminLoginView());

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'yonetici@ornek.test');
    await tester.enterText(fields.at(1), 'sifre');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(authRepository.signInCount, 1);
  });

  testWidgets(
    'Tab sırası: e-posta → şifre → göster/gizle → Giriş yap → Siteye dön',
    (
      tester,
    ) async {
      await registerFakes();
      await tester.pumpApp(const AdminLoginView());

      final textFields = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      final emailFocus = textFields[0].focusNode!;
      final passwordFocus = textFields[1].focusNode!;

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
      expect(emailFocus.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(passwordFocus.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(isFocusedInside(find.byType(TfIconButton)), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        isFocusedInside(
          find.byWidgetPredicate(
            (w) => w is TfButton && w.label == l10n.adminLoginSubmit,
          ),
        ),
        isTrue,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        isFocusedInside(
          find.byWidgetPredicate(
            (w) => w is TfButton && w.label == l10n.adminLoginBackToSite,
          ),
        ),
        isTrue,
      );
    },
  );

  group('AdminLoginView genişlik denetimi', () {
    for (final size in TfTestSizes.all) {
      testWidgets('taşma yok: ${size.width.toInt()} px', (tester) async {
        await registerFakes();
        await tester.pumpApp(const AdminLoginView(), size: size);

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.adminLoginTitle), findsOneWidget);
      });
    }
  });
}
