import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/settings/view/admin_settings_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_image_upload_field.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_club_info_repository.dart';
import '../../../../fakes/fake_image_file_picker.dart';
import '../../../../fakes/fake_image_upload_repository.dart';
import '../../../../fakes/fake_image_url_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

final _sampleUpdatedAt = DateTime.utc(2026, 12, 1, 9);

final _fullInfo = ClubInfoModel(
  memberCount: 48,
  activeMemberCount: 21,
  projectCount: 3,
  isApplicationOpen: true,
  updatedAt: _sampleUpdatedAt,
  contactEmail: 'iletisim@ornek.edu.tr',
  instagramUrl: 'https://instagram.com/ornek',
  whatsappUrl: 'https://wa.me/905550000000',
  youtubeUrl: 'https://youtube.com/@ornek',
  linkedinUrl: 'https://linkedin.com/company/ornek',
  nsosyalUrl: 'https://nsosyal.com/ornek',
);

Finder _fieldByLabel(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is TfTextField && w.label == label),
  matching: find.byType(TextField),
);

TfTextField _tfField(WidgetTester tester, String label) => tester.widget(
  find.byWidgetPredicate((w) => w is TfTextField && w.label == label),
);

TfButton _button(WidgetTester tester, String label) => tester.widget<TfButton>(
  find.byWidgetPredicate((w) => w is TfButton && w.label == label),
);

void main() {
  late AppLocalizations l10n;
  late FakeClubInfoRepository clubInfoRepo;
  late FakeImageFilePicker picker;
  late FakeImageUploadRepository uploadRepo;

  setUpAll(() async => l10n = await loadL10n());

  setUp(() async {
    await ProjectDependency.reset();
    clubInfoRepo = FakeClubInfoRepository(FirebaseSuccess(_fullInfo));
    GetIt.I
      ..registerSingleton<ClubInfoRepository>(clubInfoRepo)
      ..registerSingleton<ImageUrlRepository>(
        FakeImageUrlRepository(const FirebaseSuccess(null)),
      )
      ..registerSingleton<ImageUploadRepository>(
        uploadRepo = FakeImageUploadRepository(),
      );
    picker = FakeImageFilePicker(image: samplePng());
    await registerFakeImageFilePicker(picker);
    addTearDown(ProjectDependency.reset);
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    Size size = TfTestSizes.desktop,
    bool settle = true,
  }) => tester.pumpApp(
    const Scaffold(body: AdminSettingsView()),
    size: size,
    settle: settle,
  );

  group('AdminSettingsView · okuma durumları ve başlangıç görünümü', () {
    testWidgets(
      'dolu durumda sayı ve adres alanları kayıtlı değerlerle, anahtar kayıtlı '
      'durumda, logo alanı, ipucu ve son güncelleme görünür',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await pumpSettings(tester);

          expect(find.byType(TfTextField), findsNWidgets(9));
          expect(
            _tfField(tester, l10n.adminSettingsMemberCount).controller?.text,
            '48',
          );
          expect(
            _tfField(
              tester,
              l10n.adminSettingsActiveMemberCount,
            ).controller?.text,
            '21',
          );
          expect(
            _tfField(tester, l10n.adminSettingsProjectCount).controller?.text,
            '3',
          );
          expect(
            _tfField(tester, l10n.adminSettingsContactEmail).controller?.text,
            'iletisim@ornek.edu.tr',
          );
          expect(
            _tfField(tester, l10n.adminSettingsInstagramUrl).controller?.text,
            'https://instagram.com/ornek',
          );
          expect(
            _tfField(tester, l10n.adminSettingsWhatsappUrl).controller?.text,
            'https://wa.me/905550000000',
          );
          expect(
            _tfField(tester, l10n.adminSettingsYoutubeUrl).controller?.text,
            'https://youtube.com/@ornek',
          );
          expect(
            _tfField(tester, l10n.adminSettingsLinkedinUrl).controller?.text,
            'https://linkedin.com/company/ornek',
          );
          expect(
            _tfField(tester, l10n.adminSettingsNsosyalUrl).controller?.text,
            'https://nsosyal.com/ornek',
          );

          final sw = tester.widget<TfSwitch>(find.byType(TfSwitch));
          expect(sw.value, isTrue);
          expect(
            tester.getSemantics(find.byType(TfSwitch)),
            isSemantics(hasToggledState: true, isToggled: true),
          );

          // Bölüm başlıkları header semantiği taşır.
          for (final title in [
            l10n.adminSettingsStatsTitle,
            l10n.adminSettingsApplicationsTitle,
            l10n.adminSettingsContactTitle,
          ]) {
            expect(
              tester.getSemantics(find.text(title)),
              isSemantics(label: title, isHeader: true),
              reason: title,
            );
          }

          // Logo alanı, ipucu ve son güncelleme metni.
          final logoField = tester.widget<TfImageUploadField>(
            find.byType(TfImageUploadField),
          );
          expect(logoField.owner, const ImageOwner.clubLogo());
          expect(logoField.path, isNull);
          expect(logoField.label, l10n.adminSettingsLogo);
          expect(find.text(l10n.adminSettingsLogoHint), findsOneWidget);
          expect(
            find.text(
              l10n.adminSettingsLastUpdated(
                _sampleUpdatedAt.trLongDate,
                _sampleUpdatedAt.trTime,
              ),
            ),
            findsOneWidget,
          );
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('okuma sürerken TfLoadingState görünür', (tester) async {
      final completer = Completer<FirestoreResult<ClubInfoModel>>();
      clubInfoRepo.pending = completer;

      await pumpSettings(tester, settle: false);
      await tester.pump();

      expect(find.byType(TfLoadingState), findsOneWidget);
      expect(find.byType(TfTextField), findsNothing);

      completer.complete(FirebaseSuccess(_fullInfo));
      await tester.pumpAndSettle();
      expect(find.byType(TfTextField), findsNWidgets(9));
    });

    testWidgets('okuma hatasında TfErrorState görünür ve Tekrar dene yeniler', (
      tester,
    ) async {
      clubInfoRepo.result = const FirebaseFailure(FirestoreError.unavailable);

      await pumpSettings(tester);

      expect(find.byType(TfErrorState), findsOneWidget);
      expect(find.text(l10n.adminSettingsErrorMessage), findsOneWidget);
      expect(clubInfoRepo.fetchCount, 1);

      clubInfoRepo.result = FirebaseSuccess(_fullInfo);
      await tester.tap(find.text(l10n.commonRetry));
      await tester.pumpAndSettle();

      expect(clubInfoRepo.fetchCount, 2);
      expect(find.byType(TfTextField), findsNWidgets(9));
      expect(
        _tfField(tester, l10n.adminSettingsMemberCount).controller?.text,
        '48',
      );
    });
  });

  group('AdminSettingsView · kaydetme, doğrulama ve vazgeç', () {
    testWidgets('değeri değiştirip Kaydet deyince bildirim görünür ve fake '
        'doğru değerle çağrılır', (tester) async {
      final nextUpdatedAt = DateTime.utc(2026, 12, 11, 10, 30);
      clubInfoRepo.saveResult = FirebaseSuccess(
        _fullInfo.copyWith(
          memberCount: 75,
          activeMemberCount: 35,
          isApplicationOpen: false,
          clearYoutubeUrl: true,
          updatedAt: nextUpdatedAt,
        ),
      );

      await pumpSettings(tester);

      await tester.enterText(
        _fieldByLabel(l10n.adminSettingsMemberCount),
        '75',
      );
      await tester.enterText(
        _fieldByLabel(l10n.adminSettingsActiveMemberCount),
        '35',
      );
      await tester.ensureVisible(find.byType(TfSwitch));
      await tester.tap(find.byType(TfSwitch));
      await tester.pump();
      await tester.enterText(
        _fieldByLabel(l10n.adminSettingsYoutubeUrl),
        '',
      );

      await tester.ensureVisible(find.text(l10n.commonSave));
      await tester.tap(find.text(l10n.commonSave));
      await tester.pumpAndSettle();

      expect(find.text(l10n.commonSaved), findsOneWidget);
      expect(clubInfoRepo.savedInfos, hasLength(1));
      final saved = clubInfoRepo.savedInfos.single;
      expect(saved.memberCount, 75);
      expect(saved.activeMemberCount, 35);
      expect(saved.isApplicationOpen, isFalse);
      expect(saved.youtubeUrl, isNull);
      expect(saved.nsosyalUrl, 'https://nsosyal.com/ornek');
      expect(
        find.text(
          l10n.adminSettingsLastUpdated(
            nextUpdatedAt.trLongDate,
            nextUpdatedAt.trTime,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('aktif üye > toplam üye iken hata görünür ve odak aktif üye '
        'alanına gider', (tester) async {
      await pumpSettings(tester);

      await tester.enterText(
        _fieldByLabel(l10n.adminSettingsActiveMemberCount),
        '60',
      );
      await tester.ensureVisible(find.text(l10n.commonSave));
      await tester.tap(find.text(l10n.commonSave));
      await tester.pump();

      expect(find.text(l10n.formErrorLimitExceeded), findsOneWidget);
      expect(clubInfoRepo.savedInfos, isEmpty);
      expect(
        _tfField(
          tester,
          l10n.adminSettingsActiveMemberCount,
        ).focusNode?.hasFocus,
        isTrue,
      );

      // Alan değişince hata kalkar.
      await tester.enterText(
        _fieldByLabel(l10n.adminSettingsActiveMemberCount),
        '20',
      );
      await tester.pump();
      expect(find.text(l10n.formErrorLimitExceeded), findsNothing);
    });

    testWidgets('yanlış sitedeki Instagram adresi hata verir ve odak o alana '
        'gider', (tester) async {
      await pumpSettings(tester);

      await tester.enterText(
        _fieldByLabel(l10n.adminSettingsInstagramUrl),
        'https://ornek.test/hesap',
      );
      await tester.ensureVisible(find.text(l10n.commonSave));
      await tester.tap(find.text(l10n.commonSave));
      await tester.pump();

      expect(find.text(l10n.formErrorInvalidFormat), findsOneWidget);
      expect(clubInfoRepo.savedInfos, isEmpty);
      expect(
        _tfField(tester, l10n.adminSettingsInstagramUrl).focusNode?.hasFocus,
        isTrue,
      );
    });

    testWidgets('kaydetme hatasında commonSaveFailed görünür ve girilen '
        'değerler korunur', (tester) async {
      clubInfoRepo.saveResult = const FirebaseFailure(
        FirestoreError.unavailable,
      );

      await pumpSettings(tester);

      await tester.enterText(
        _fieldByLabel(l10n.adminSettingsMemberCount),
        '99',
      );
      await tester.ensureVisible(find.text(l10n.commonSave));
      await tester.tap(find.text(l10n.commonSave));
      await tester.pumpAndSettle();

      expect(find.text(l10n.commonSaveFailed), findsOneWidget);
      expect(
        _tfField(tester, l10n.adminSettingsMemberCount).controller?.text,
        '99',
      );
    });

    testWidgets('Vazgeç değiştirilen alanları ve anahtarı kayıtlı değere '
        'döndürür ve hataları temizler', (tester) async {
      await pumpSettings(tester);

      await tester.enterText(
        _fieldByLabel(l10n.adminSettingsActiveMemberCount),
        '99',
      );
      await tester.ensureVisible(find.byType(TfSwitch));
      await tester.tap(find.byType(TfSwitch));
      await tester.pump();
      expect(tester.widget<TfSwitch>(find.byType(TfSwitch)).value, isFalse);

      await tester.ensureVisible(find.text(l10n.commonSave));
      await tester.tap(find.text(l10n.commonSave));
      await tester.pump();
      expect(find.text(l10n.formErrorLimitExceeded), findsOneWidget);

      await tester.ensureVisible(find.text(l10n.commonCancel));
      await tester.tap(find.text(l10n.commonCancel));
      await tester.pump();

      expect(
        _tfField(tester, l10n.adminSettingsActiveMemberCount).controller?.text,
        '21',
      );
      expect(tester.widget<TfSwitch>(find.byType(TfSwitch)).value, isTrue);
      expect(find.text(l10n.formErrorLimitExceeded), findsNothing);
      expect(clubInfoRepo.savedInfos, isEmpty);
    });
  });

  group('AdminSettingsView · kulüp logosu', () {
    testWidgets('logo seçilince önizleme gelir ve Kaydet yeni yolu yazar', (
      tester,
    ) async {
      await pumpSettings(tester);
      expect(find.byType(TfNetworkImage), findsNothing);

      await tester.ensureVisible(find.text(l10n.imageUploadPick));
      await tester.tap(find.text(l10n.imageUploadPick));
      await tester.pumpAndSettle();

      final expectedPath = const ImageOwner.clubLogo().pathFor(
        FakeImageUploadRepository.defaultFileName,
      );
      expect(picker.pickCount, 1);
      expect(uploadRepo.calls.single.owner, const ImageOwner.clubLogo());
      expect(find.byType(TfNetworkImage), findsOneWidget);
      expect(find.text(l10n.imageUploadChange), findsOneWidget);

      await tester.ensureVisible(find.text(l10n.commonSave));
      await tester.tap(find.text(l10n.commonSave));
      await tester.pumpAndSettle();

      expect(clubInfoRepo.savedInfos.single.logoPath, expectedPath);
    });

    testWidgets('Kaldır önizlemeyi kaldırır ve Kaydet logoPath alanını null '
        'yazar', (tester) async {
      clubInfoRepo.result = FirebaseSuccess(
        _fullInfo.copyWith(logoPath: 'club/main/logo.png'),
      );
      await pumpSettings(tester);
      expect(find.byType(TfNetworkImage), findsOneWidget);

      await tester.ensureVisible(find.text(l10n.imageUploadRemove));
      await tester.tap(find.text(l10n.imageUploadRemove));
      await tester.pumpAndSettle();

      expect(find.byType(TfNetworkImage), findsNothing);
      expect(find.text(l10n.imageUploadRemove), findsNothing);
      expect(picker.pickCount, 0);

      await tester.ensureVisible(find.text(l10n.commonSave));
      await tester.tap(find.text(l10n.commonSave));
      await tester.pumpAndSettle();

      expect(clubInfoRepo.savedInfos.single.logoPath, isNull);
    });

    testWidgets('logo yüklenirken Kaydet devre dışıdır', (tester) async {
      final upload = Completer<StorageResult<String>>();
      uploadRepo.pending = upload;
      await pumpSettings(tester);
      expect(_button(tester, l10n.commonSave).onPressed, isNotNull);

      await tester.ensureVisible(find.text(l10n.imageUploadPick));
      await tester.tap(find.text(l10n.imageUploadPick));
      await tester.pump();

      expect(_button(tester, l10n.commonSave).onPressed, isNull);

      upload.complete(
        FirebaseSuccess(
          const ImageOwner.clubLogo().pathFor(
            FakeImageUploadRepository.defaultFileName,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_button(tester, l10n.commonSave).onPressed, isNotNull);
      expect(clubInfoRepo.savedInfos, isEmpty);
    });
  });

  group('AdminSettingsView · genişlikler, düzen ve klavye', () {
    for (final size in TfTestSizes.all) {
      testWidgets('${size.width.toInt()} px genişliğinde taşma yok', (
        tester,
      ) async {
        await pumpSettings(tester, size: size);

        expect(tester.takeException(), isNull);

        final memberTopLeft = tester.getTopLeft(
          find.text(l10n.adminSettingsMemberCount),
        );
        final activeTopLeft = tester.getTopLeft(
          find.text(l10n.adminSettingsActiveMemberCount),
        );
        final projectTopLeft = tester.getTopLeft(
          find.text(l10n.adminSettingsProjectCount),
        );

        if (size.width >= 1024) {
          expect(activeTopLeft.dy, memberTopLeft.dy);
          expect(projectTopLeft.dy, memberTopLeft.dy);
          expect(activeTopLeft.dx, greaterThan(memberTopLeft.dx));
          expect(projectTopLeft.dx, greaterThan(activeTopLeft.dx));
        } else {
          expect(activeTopLeft.dy, greaterThan(memberTopLeft.dy));
          expect(projectTopLeft.dy, greaterThan(activeTopLeft.dy));
        }
      });
    }

    testWidgets('Tab sırası alan ve düğme sırasıyla uyumludur; anahtar Space '
        'ile değişir', (tester) async {
      await pumpSettings(tester);

      final statLabels = [
        l10n.adminSettingsMemberCount,
        l10n.adminSettingsActiveMemberCount,
        l10n.adminSettingsProjectCount,
      ];
      final contactLabels = [
        l10n.adminSettingsContactEmail,
        l10n.adminSettingsInstagramUrl,
        l10n.adminSettingsWhatsappUrl,
        l10n.adminSettingsYoutubeUrl,
        l10n.adminSettingsLinkedinUrl,
        l10n.adminSettingsNsosyalUrl,
      ];

      await tester.tap(_fieldByLabel(statLabels.first));
      await tester.pump();

      for (final label in statLabels) {
        expect(
          _tfField(tester, label).focusNode?.hasFocus,
          isTrue,
          reason: label,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }

      // Anahtar odakta: Space ile değişir.
      expect(tester.widget<TfSwitch>(find.byType(TfSwitch)).value, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(tester.widget<TfSwitch>(find.byType(TfSwitch)).value, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      for (final label in contactLabels) {
        expect(
          _tfField(tester, label).focusNode?.hasFocus,
          isTrue,
          reason: label,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }

      // Sıradaki odaklar: logo "Görsel seç" → Vazgeç → Kaydet.
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<TfButton>()
            ?.label,
        l10n.imageUploadPick,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      final cancelFocus = Focus.of(
        tester.element(find.text(l10n.commonCancel)),
      );
      expect(cancelFocus.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      final saveFocus = Focus.of(tester.element(find.text(l10n.commonSave)));
      expect(saveFocus.hasFocus, isTrue);
    });
  });
}
