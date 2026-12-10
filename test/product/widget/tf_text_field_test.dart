import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

Widget _wrap(Widget child) => Scaffold(
  body: Padding(padding: TfInsets.all16, child: child),
);

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('TfTextField, etiket ve erişilebilirlik', () {
    testWidgets(
      'etiket görünür; hideLabel: true iken gizlenir ama ekran okuyucuda bulunur',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpApp(_wrap(TfTextField(label: l10n.navProjects)));

        expect(find.text(l10n.navProjects), findsOneWidget);
        expect(find.bySemanticsLabel(l10n.navProjects), findsOneWidget);

        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpApp(
          _wrap(
            TfTextField(
              label: l10n.navProjects,
              hint: l10n.projectsTitle,
              controller: controller,
              hideLabel: true,
            ),
          ),
        );

        expect(find.text(l10n.navProjects), findsNothing);
        // Alanın düğümü: etiket, ardından ipucu.
        final field = find.bySemanticsLabel(
          RegExp('^${RegExp.escape(l10n.navProjects)}'),
        );
        expect(field, findsOneWidget);
        await tester.enterText(field, 'otonom');
        expect(controller.text, 'otonom');
        semantics.dispose();
      },
    );

    testWidgets(
      'etiket metin alanının kendi düğümündedir (ekran okuyucu alanı adıyla okur)',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpApp(
          _wrap(
            Column(
              children: [
                TfTextField(label: l10n.navProjects),
                TfTextField(label: l10n.navTeam, hint: l10n.teamTitle),
                TfTextField(label: l10n.navEvents, hideLabel: true),
              ],
            ),
          ),
        );

        final fields = find.byType(EditableText);
        expect(fields, findsNWidgets(3));
        final labels = [
          for (final field in fields.evaluate())
            tester
                .getSemantics(find.byWidget(field.widget))
                .getSemanticsData()
                .label,
        ];
        expect(labels[0], l10n.navProjects);
        // İpucu etiketin arkasından okunur.
        expect(labels[1], startsWith(l10n.navTeam));
        expect(labels[1], contains(l10n.teamTitle));
        // Görünmeyen etiket de alanın düğümündedir.
        expect(labels[2], l10n.navEvents);
        for (final field in fields.evaluate()) {
          expect(
            tester.getSemantics(find.byWidget(field.widget)),
            isSemantics(isTextField: true),
          );
        }
        semantics.dispose();
      },
    );

    testWidgets('Tab tuşu ile odaklanır', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await tester.pumpApp(
        _wrap(TfTextField(label: l10n.navProjects, focusNode: focusNode)),
      );

      expect(focusNode.hasFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
    });
  });

  group('TfTextField, giriş ve durumlar', () {
    testWidgets('yazınca onChanged çağrılır ve controller.text güncellenir', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? lastChanged;

      await tester.pumpApp(
        _wrap(
          TfTextField(
            label: l10n.navProjects,
            controller: controller,
            onChanged: (value) => lastChanged = value,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'roket');
      await tester.pump();

      expect(controller.text, 'roket');
      expect(lastChanged, 'roket');
    });

    testWidgets(
      'ipucu, klavye türü, otomatik doldurma ve onSubmitted iletilir',
      (tester) async {
        String? submitted;
        await tester.pumpApp(
          _wrap(
            TfTextField(
              label: l10n.navProjects,
              hint: l10n.projectsTitle,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.send,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (value) => submitted = value,
            ),
          ),
        );

        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.decoration?.hintText, l10n.projectsTitle);
        expect(field.keyboardType, TextInputType.emailAddress);
        expect(field.textInputAction, TextInputAction.send);
        expect(field.autofillHints, const [AutofillHints.email]);

        await tester.enterText(find.byType(TextField), 'a@b.com');
        await tester.testTextInput.receiveAction(TextInputAction.send);
        await tester.pump();
        expect(submitted, 'a@b.com');
      },
    );

    testWidgets(
      'errorText verilince liveRegion olarak görünür ve kenarlık danger olur; '
      'verilmezse yer kaplamaz',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpApp(_wrap(TfTextField(label: l10n.navProjects)));

        final heightWithoutError = tester
            .getSize(find.byType(TfTextField))
            .height;
        final normalDecoration = tester
            .widget<TextField>(find.byType(TextField))
            .decoration!;
        expect(normalDecoration.fillColor, colors.card);
        final enabledBorder =
            normalDecoration.enabledBorder! as OutlineInputBorder;
        final focusedBorder =
            normalDecoration.focusedBorder! as OutlineInputBorder;
        expect(enabledBorder.borderRadius, TfRadius.mdAll);
        expect(enabledBorder.borderSide.color, colors.border);
        expect(focusedBorder.borderSide.color, colors.primary);
        expect(focusedBorder.borderSide.width, TfSizes.focusRing);

        await tester.pumpApp(
          _wrap(
            TfTextField(
              label: l10n.navProjects,
              errorText: l10n.formErrorInvalidEmail,
            ),
          ),
        );

        expect(find.text(l10n.formErrorInvalidEmail), findsOneWidget);
        expect(
          tester.getSize(find.byType(TfTextField)).height,
          greaterThan(heightWithoutError),
        );
        expect(
          tester.getSemantics(find.text(l10n.formErrorInvalidEmail)),
          isSemantics(label: l10n.formErrorInvalidEmail, isLiveRegion: true),
        );

        final errorDecoration = tester
            .widget<TextField>(find.byType(TextField))
            .decoration!;
        final errEnabled = errorDecoration.enabledBorder! as OutlineInputBorder;
        final errFocused = errorDecoration.focusedBorder! as OutlineInputBorder;
        expect(errEnabled.borderSide.color, colors.danger);
        expect(errFocused.borderSide.color, colors.danger);
        expect(errFocused.borderSide.width, TfSizes.focusRing);
        semantics.dispose();
      },
    );

    testWidgets('enabled: false iken yazılamaz ve metin soluk çizilir', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'ilk');
      addTearDown(controller.dispose);

      await tester.pumpApp(
        _wrap(
          TfTextField(
            label: l10n.navProjects,
            controller: controller,
            enabled: false,
          ),
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.enabled, isFalse);
      expect(field.style?.color, colors.textSubtle);

      await tester.enterText(find.byType(TextField), 'yeni');
      await tester.pump();
      expect(controller.text, 'ilk');
    });

    testWidgets('maxLines: 4 ile çok satırlı açılır', (tester) async {
      await tester.pumpApp(_wrap(TfTextField(label: l10n.navProjects)));
      final singleHeight = tester.getSize(find.byType(TextField)).height;

      await tester.pumpApp(
        _wrap(TfTextField(label: l10n.navProjects, maxLines: 4)),
      );
      final multiField = tester.widget<TextField>(find.byType(TextField));
      final multiHeight = tester.getSize(find.byType(TextField)).height;

      expect(multiField.maxLines, 4);
      expect(multiHeight, greaterThan(singleHeight));
    });

    testWidgets('maxLength girişi sınırlar ama sayaç göstermez', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpApp(
        _wrap(
          TfTextField(
            label: l10n.navProjects,
            controller: controller,
            maxLength: 5,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), '123456789');
      await tester.pump();

      expect(controller.text, '12345');
      expect(find.text('5/5'), findsNothing);
    });
  });

  group('TfTextField, arama ikonu ve temizle butonu', () {
    testWidgets('prefixIcon verilince öndeki ikon çizilir', (tester) async {
      await tester.pumpApp(
        _wrap(
          TfTextField(label: l10n.navProjects, prefixIcon: TfIcons.search),
        ),
      );

      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.icon, TfIcons.search);
    });

    testWidgets(
      'temizle butonu yalnızca controller + onClear ve metin varken görünür; '
      'basınca alanı boşaltır ve onClear çağrılır',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        var clearCount = 0;

        // onClear verilmediyse metin olsa da buton görünmez.
        await tester.pumpApp(
          _wrap(TfTextField(label: l10n.navProjects, controller: controller)),
        );
        await tester.enterText(find.byType(TextField), 'otonom');
        await tester.pump();
        expect(find.byTooltip(l10n.commonClear), findsNothing);

        // controller + onClear birlikte; başta boşken buton yok.
        controller.clear();
        await tester.pumpApp(
          _wrap(
            TfTextField(
              label: l10n.navProjects,
              controller: controller,
              prefixIcon: TfIcons.search,
              onClear: () => clearCount++,
            ),
          ),
        );
        expect(find.byTooltip(l10n.commonClear), findsNothing);

        // Metin girilince buton görünür.
        await tester.enterText(find.byType(TextField), 'otonom');
        await tester.pump();
        expect(find.byTooltip(l10n.commonClear), findsOneWidget);

        // Basınca alan boşalır, onClear bir kez çağrılır, buton kaybolur.
        await tester.tap(find.byTooltip(l10n.commonClear));
        await tester.pump();
        expect(controller.text, isEmpty);
        expect(clearCount, 1);
        expect(find.byTooltip(l10n.commonClear), findsNothing);
      },
    );
  });

  group('TfTextField, şifre gizleme ve suffixAction', () {
    testWidgets('obscureText: true metni gizler, varsayılan false olur', (
      tester,
    ) async {
      await tester.pumpApp(_wrap(TfTextField(label: l10n.adminLoginPassword)));
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isFalse,
      );

      await tester.pumpApp(
        _wrap(TfTextField(label: l10n.adminLoginPassword, obscureText: true)),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue,
      );
    });

    test('obscureText: true iken maxLines > 1 assertion hatası verir', () {
      expect(
        () => TfTextField(
          label: l10n.adminLoginPassword,
          obscureText: true,
          maxLines: 2,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('suffixAction sağda çizilir ve tıklanabilir', (tester) async {
      var tapped = false;
      await tester.pumpApp(
        _wrap(
          TfTextField(
            label: l10n.adminLoginPassword,
            obscureText: true,
            suffixAction: TfIconButton(
              icon: TfIcons.visibility,
              label: l10n.adminLoginShowPassword,
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.byTooltip(l10n.adminLoginShowPassword), findsOneWidget);
      await tester.tap(find.byTooltip(l10n.adminLoginShowPassword));
      await tester.pump();
      expect(tapped, isTrue);
    });

    test('onClear ve suffixAction birlikte assertion hatası verir', () {
      expect(
        () => TfTextField(
          label: l10n.adminLoginPassword,
          onClear: () {},
          suffixAction: const SizedBox.shrink(),
        ),
        throwsAssertionError,
      );
    });
  });

  group('TfTextField, genişlikler ve sarma', () {
    for (final size in TfTestSizes.all) {
      testWidgets(
        'uzun etiket ve uzun hata metni taşmadan sarar: ${size.width.toInt()} px',
        (tester) async {
          final controller = TextEditingController(text: 'otonom');
          addTearDown(controller.dispose);
          final longLabel =
              '${l10n.notFoundTitle} ${l10n.notFoundBody} ${l10n.notFoundTitle}';
          final longError =
              '${l10n.formErrorInvalidEmail} ${l10n.notFoundBody}';

          await tester.pumpApp(
            _wrap(
              TfTextField(
                label: longLabel,
                controller: controller,
                prefixIcon: TfIcons.search,
                onClear: () {},
                errorText: longError,
              ),
            ),
            size: size,
          );

          expect(tester.takeException(), isNull);
          expect(find.text(longLabel), findsOneWidget);
          expect(find.text(longError), findsOneWidget);
        },
      );
    }
  });
}
