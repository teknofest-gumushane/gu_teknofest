import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/constants/kvkk_constants.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/widget/join_form_dialog.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_checkbox.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_club_info_repository.dart';
import '../../../fakes/fake_join_application_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

const _openClubInfo = ClubInfoModel(
  memberCount: 48,
  activeMemberCount: 21,
  projectCount: 3,
  isApplicationOpen: true,
);

const _closedClubInfo = ClubInfoModel(
  memberCount: 48,
  activeMemberCount: 21,
  projectCount: 3,
);

Widget _launcher(AppLocalizations l10n) => Scaffold(
  body: Center(
    child: Builder(
      builder: (context) => TfButton(
        label: l10n.navJoin,
        onPressed: () => unawaited(
          showTfDialog<void>(
            context: context,
            title: l10n.joinFormTitle,
            builder: (_) => const JoinFormDialog(),
          ),
        ),
      ),
    ),
  ),
);

Finder _fieldByLabel(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is TfTextField && w.label == label),
  matching: find.byType(TextField),
);

void main() {
  late AppLocalizations l10n;
  late FakeClubInfoRepository clubInfoRepo;
  late FakeJoinApplicationRepository applicationRepo;

  setUpAll(() async => l10n = await loadL10n());

  setUp(() async {
    await ProjectDependency.reset();
    clubInfoRepo = FakeClubInfoRepository(const FirebaseSuccess(_openClubInfo));
    applicationRepo = FakeJoinApplicationRepository();
    GetIt.I
      ..registerSingleton<ClubInfoRepository>(clubInfoRepo)
      ..registerSingleton<JoinApplicationRepository>(applicationRepo);
    addTearDown(ProjectDependency.reset);
  });

  Future<void> openDialog(
    WidgetTester tester, {
    Size size = TfTestSizes.desktop,
    bool settle = true,
  }) async {
    await tester.pumpApp(_launcher(l10n), size: size, settle: settle);
    await tester.tap(find.text(l10n.navJoin));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump();
    }
  }

  Future<void> fillValidForm(
    WidgetTester tester, {
    bool acceptKvkk = true,
  }) async {
    await tester.enterText(_fieldByLabel(l10n.joinFormFirstName), 'Ayşe');
    await tester.enterText(_fieldByLabel(l10n.joinFormLastName), 'Yılmaz');
    await tester.enterText(_fieldByLabel(l10n.joinFormClassYear), '2. sınıf');
    await tester.enterText(
      _fieldByLabel(l10n.joinFormDepartment),
      'Bilgisayar Mühendisliği',
    );
    await tester.enterText(
      _fieldByLabel(l10n.joinFormEmail),
      'ayse@example.com',
    );
    await tester.enterText(
      _fieldByLabel(l10n.joinFormPhone),
      '0555 000 00 00',
    );
    await tester.enterText(
      _fieldByLabel(l10n.joinFormAbout),
      'Otonom araçlara ilgim var.',
    );
    if (acceptKvkk) {
      await tester.ensureVisible(find.byType(TfCheckbox));
      await tester.tap(find.byType(TfCheckbox));
      await tester.pump();
    }
  }

  group('JoinFormDialog · kulüp bilgisi durumları', () {
    testWidgets(
      'başvurular açıkken yedi alan, KVKK düğmesi, onay kutusu ve gönder '
      'butonu görünür',
      (tester) async {
        await openDialog(tester);

        expect(find.byType(TfDialog), findsOneWidget);
        expect(find.byType(TfTextField), findsNWidgets(7));
        expect(find.text(l10n.joinFormFirstName), findsOneWidget);
        expect(find.text(l10n.joinFormLastName), findsOneWidget);
        expect(find.text(l10n.joinFormClassYear), findsOneWidget);
        expect(find.text(l10n.joinFormDepartment), findsOneWidget);
        expect(find.text(l10n.joinFormEmail), findsOneWidget);
        expect(find.text(l10n.joinFormPhone), findsOneWidget);
        expect(find.text(l10n.joinFormAbout), findsOneWidget);
        expect(find.text(l10n.kvkkNoticeOpen), findsOneWidget);
        expect(find.byType(TfCheckbox), findsOneWidget);
        expect(find.text(l10n.kvkkConsentLabel), findsOneWidget);
        expect(find.text(l10n.joinFormSubmit), findsOneWidget);
        expect(clubInfoRepo.fetchCount, 1);
      },
    );

    testWidgets('başvuru durumu henüz okunurken TfLoadingState görünür', (
      tester,
    ) async {
      final completer = Completer<FirestoreResult<ClubInfoModel>>();
      clubInfoRepo.pending = completer;

      await openDialog(tester, settle: false);
      expect(find.byType(TfLoadingState), findsOneWidget);
      expect(find.byType(TfTextField), findsNothing);

      completer.complete(const FirebaseSuccess(_openClubInfo));
      await tester.pumpAndSettle();
      expect(find.byType(TfTextField), findsNWidgets(7));
    });

    testWidgets(
      'başvurular kapalıysa bilgi görünür, form alanları ve KVKK yoktur',
      (tester) async {
        clubInfoRepo.result = const FirebaseSuccess(_closedClubInfo);

        await openDialog(tester);

        expect(find.byType(TfEmptyState), findsOneWidget);
        expect(find.text(l10n.joinFormClosedTitle), findsOneWidget);
        expect(find.byType(TfTextField), findsNothing);
        expect(find.byType(TfCheckbox), findsNothing);
        expect(find.text(l10n.kvkkNoticeOpen), findsNothing);
      },
    );

    testWidgets(
      'kulüp bilgisi okunamazsa TfErrorState görünür; Tekrar dene yeniden okur',
      (tester) async {
        clubInfoRepo.result = const FirebaseFailure(FirestoreError.unavailable);

        await openDialog(tester);

        expect(find.byType(TfErrorState), findsOneWidget);
        expect(find.text(l10n.commonRetry), findsOneWidget);
        expect(clubInfoRepo.fetchCount, 1);

        clubInfoRepo.result = const FirebaseSuccess(_openClubInfo);
        await tester.tap(find.text(l10n.commonRetry));
        await tester.pumpAndSettle();

        expect(clubInfoRepo.fetchCount, 2);
        expect(find.byType(TfTextField), findsNWidgets(7));
      },
    );
  });

  group('JoinFormDialog · doğrulama ve gönderim', () {
    testWidgets(
      'boş gönderimde altı hata çıkar, odak Ad alanına gider ve düzenleyince '
      'o alanın hatası kalkar',
      (tester) async {
        await openDialog(tester);

        await tester.ensureVisible(find.text(l10n.joinFormSubmit));
        await tester.tap(find.text(l10n.joinFormSubmit));
        await tester.pump();

        expect(find.text(l10n.formErrorRequired), findsNWidgets(6));
        expect(find.text(l10n.kvkkConsentRequired), findsOneWidget);
        expect(applicationRepo.submitCount, 0);

        final firstNameField = tester.widget<TfTextField>(
          find.byWidgetPredicate(
            (w) => w is TfTextField && w.label == l10n.joinFormFirstName,
          ),
        );
        expect(firstNameField.focusNode?.hasFocus, isTrue);

        await tester.enterText(_fieldByLabel(l10n.joinFormFirstName), 'Ayşe');
        await tester.pump();
        expect(find.text(l10n.formErrorRequired), findsNWidgets(5));

        // Ad ve Soyad doluyken tekrar gönderimde odak Sınıf alanına gider.
        await tester.enterText(_fieldByLabel(l10n.joinFormLastName), 'Yılmaz');
        await tester.ensureVisible(find.text(l10n.joinFormSubmit));
        await tester.tap(find.text(l10n.joinFormSubmit));
        await tester.pump();

        final classYearField = tester.widget<TfTextField>(
          find.byWidgetPredicate(
            (w) => w is TfTextField && w.label == l10n.joinFormClassYear,
          ),
        );
        expect(classYearField.focusNode?.hasFocus, isTrue);
      },
    );

    testWidgets(
      'gönderim sürerken alanlar kilitlenir, pencere kapanmaz; başarıda '
      'teşekkür görünür ve Kapat pencereyi kapatır',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final completer = Completer<FirestoreResult<JoinApplicationModel>>();
        applicationRepo.pending = completer;

        await openDialog(tester);
        await fillValidForm(tester);

        await tester.ensureVisible(find.text(l10n.joinFormSubmit));
        await tester.tap(find.text(l10n.joinFormSubmit));
        await tester.pump();

        // Gönderim sürerken tüm alanlar devre dışı ve buton yükleniyor.
        final fields = tester.widgetList<TfTextField>(find.byType(TfTextField));
        expect(fields.every((f) => !f.enabled), isTrue);
        expect(
          tester.widget<TfCheckbox>(find.byType(TfCheckbox)).onChanged,
          isNull,
        );
        final noticeButton = tester.widget<TfButton>(
          find.byWidgetPredicate(
            (w) => w is TfButton && w.label == l10n.kvkkNoticeOpen,
          ),
        );
        expect(noticeButton.onPressed, isNull);
        final submitButton = tester.widget<TfButton>(
          find.byWidgetPredicate(
            (w) => w is TfButton && w.label == l10n.joinFormSubmit,
          ),
        );
        expect(submitButton.isLoading, isTrue);

        // Gönderim sürerken Esc, kapat butonu ve dışarı tıklama kapatmaz.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(find.byType(TfDialog), findsOneWidget);
        await tester.tap(find.byTooltip(l10n.commonClose));
        await tester.pump();
        expect(find.byType(TfDialog), findsOneWidget);
        await tester.tapAt(const Offset(5, 5));
        await tester.pump();
        expect(find.byType(TfDialog), findsOneWidget);

        // Tamamlanınca başarı görünümü gelir.
        completer.complete(FirebaseSuccess(applicationRepo.lastSubmitted!));
        await tester.pumpAndSettle();

        expect(find.text(l10n.joinFormSuccessTitle), findsOneWidget);
        expect(
          tester.getSemantics(find.text(l10n.joinFormSuccessTitle)),
          isSemantics(label: l10n.joinFormSuccessTitle, isLiveRegion: true),
        );
        expect(find.text(l10n.joinFormSuccessBody), findsOneWidget);
        expect(find.byType(TfTextField), findsNothing);
        expect(applicationRepo.lastSubmitted?.phone, '+905550000000');
        expect(applicationRepo.lastSubmitted?.kvkkAccepted, isTrue);
        expect(
          applicationRepo.lastSubmitted?.kvkkVersion,
          KvkkConstants.noticeVersion,
        );

        await tester.tap(
          find.descendant(
            of: find.byType(JoinFormDialog),
            matching: find.text(l10n.commonClose),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsNothing);
        semantics.dispose();
      },
    );

    testWidgets(
      'repository hatasında mesaj görünür, girilen değerler korunur ve '
      'yeniden gönderilebilir',
      (tester) async {
        final semantics = tester.ensureSemantics();
        applicationRepo.result = const FirebaseFailure(
          FirestoreError.unavailable,
        );

        await openDialog(tester);
        await fillValidForm(tester);

        await tester.ensureVisible(find.text(l10n.joinFormSubmit));
        await tester.tap(find.text(l10n.joinFormSubmit));
        await tester.pumpAndSettle();

        expect(find.text(l10n.joinFormErrorMessage), findsOneWidget);
        expect(
          tester.getSemantics(find.text(l10n.joinFormErrorMessage)),
          isSemantics(label: l10n.joinFormErrorMessage, isLiveRegion: true),
        );
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.joinFormFirstName))
              .controller
              ?.text,
          'Ayşe',
        );
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.joinFormEmail))
              .controller
              ?.text,
          'ayse@example.com',
        );

        // Yeniden gönderim başarılı olur.
        applicationRepo.result = null;
        await tester.ensureVisible(find.text(l10n.joinFormSubmit));
        await tester.tap(find.text(l10n.joinFormSubmit));
        await tester.pumpAndSettle();

        expect(applicationRepo.submitCount, 2);
        expect(find.text(l10n.joinFormSuccessTitle), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets('Tab sırası alan sırasıyla aynıdır ve Esc pencereyi kapatır', (
      tester,
    ) async {
      await openDialog(tester);

      final expectedOrder = [
        l10n.joinFormFirstName,
        l10n.joinFormLastName,
        l10n.joinFormClassYear,
        l10n.joinFormDepartment,
        l10n.joinFormEmail,
        l10n.joinFormPhone,
        l10n.joinFormAbout,
      ];

      // Pencere içindeki kapat butonundan sonra ilk Tab Ad alanına gider.
      await tester.tap(_fieldByLabel(expectedOrder.first));
      await tester.pump();

      for (final label in expectedOrder) {
        final tfField = tester.widget<TfTextField>(
          find.byWidgetPredicate((w) => w is TfTextField && w.label == label),
        );
        expect(tfField.focusNode?.hasFocus, isTrue, reason: label);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(TfDialog), findsNothing);
    });
  });

  group('JoinFormDialog · KVKK aydınlatma ve onay', () {
    testWidgets(
      'kutu işaretsiz gönderimde özel hata görünür, odak kutuya gider, '
      'gönderim yapılmaz; işaretlenince hata kalkar',
      (tester) async {
        await openDialog(tester);
        await fillValidForm(tester, acceptKvkk: false);

        await tester.ensureVisible(find.text(l10n.joinFormSubmit));
        await tester.tap(find.text(l10n.joinFormSubmit));
        await tester.pump();

        expect(find.text(l10n.kvkkConsentRequired), findsOneWidget);
        expect(find.text(l10n.formErrorRequired), findsNothing);
        expect(applicationRepo.submitCount, 0);

        final checkbox = tester.widget<TfCheckbox>(find.byType(TfCheckbox));
        expect(checkbox.focusNode?.hasFocus, isTrue);

        await tester.ensureVisible(find.byType(TfCheckbox));
        await tester.tap(find.byType(TfCheckbox));
        await tester.pump();

        expect(find.text(l10n.kvkkConsentRequired), findsNothing);
      },
    );

    testWidgets(
      'Aydınlatma metnini oku pencereyi açar; kapatınca değerler korunur ve '
      'onay kutusu işaretsiz kalır',
      (tester) async {
        await openDialog(tester);
        await tester.enterText(_fieldByLabel(l10n.joinFormFirstName), 'Ayşe');
        await tester.enterText(
          _fieldByLabel(l10n.joinFormEmail),
          'ayse@example.com',
        );

        await tester.ensureVisible(find.text(l10n.kvkkNoticeOpen));
        await tester.tap(find.text(l10n.kvkkNoticeOpen));
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsNWidgets(2));
        expect(find.text(l10n.kvkkNoticeTitle), findsOneWidget);
        expect(find.text(l10n.kvkkNoticeBody), findsOneWidget);

        await tester.tap(find.text(l10n.commonClose));
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsOneWidget);
        expect(find.text(l10n.kvkkNoticeTitle), findsNothing);
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.joinFormFirstName))
              .controller
              ?.text,
          'Ayşe',
        );
        expect(
          tester
              .widget<TextField>(_fieldByLabel(l10n.joinFormEmail))
              .controller
              ?.text,
          'ayse@example.com',
        );
        expect(
          tester.widget<TfCheckbox>(find.byType(TfCheckbox)).value,
          isFalse,
        );
      },
    );
  });

  group('JoinFormDialog · genişlikler ve düzen', () {
    for (final size in TfTestSizes.all) {
      testWidgets(
        '${size.width.toInt()} px genişliğinde taşma yok ve düzen doğru',
        (tester) async {
          await openDialog(tester, size: size);

          expect(tester.takeException(), isNull);

          final firstNameTopLeft = tester.getTopLeft(
            find.text(l10n.joinFormFirstName),
          );
          final lastNameTopLeft = tester.getTopLeft(
            find.text(l10n.joinFormLastName),
          );
          final classYearTopLeft = tester.getTopLeft(
            find.text(l10n.joinFormClassYear),
          );
          final departmentTopLeft = tester.getTopLeft(
            find.text(l10n.joinFormDepartment),
          );
          if (size == TfTestSizes.mobile) {
            expect(lastNameTopLeft.dy, greaterThan(firstNameTopLeft.dy));
            expect(departmentTopLeft.dy, greaterThan(classYearTopLeft.dy));
          } else {
            expect(lastNameTopLeft.dy, firstNameTopLeft.dy);
            expect(lastNameTopLeft.dx, greaterThan(firstNameTopLeft.dx));
            expect(departmentTopLeft.dy, classYearTopLeft.dy);
            expect(departmentTopLeft.dx, greaterThan(classYearTopLeft.dx));
          }
        },
      );
    }
  });
}
