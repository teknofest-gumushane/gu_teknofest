import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gu_teknofest/core/bootstrap/tf_app.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_theme.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../fakes/fake_app_clock.dart';
import 'tf_test_sizes.dart';

/// Türkçe metinler (testte beklenen metni ARB'den almak için).
Future<AppLocalizations> loadL10n() =>
    AppLocalizations.delegate.load(AppLocalizations.supportedLocales.first);

/// GetIt kayıtlarını `assets/mock` dosyalarıyla kurar ve test bitince
/// sıfırlar. Veri okuyan ekran testlerinin `setUp`'ında çağrılır.
///
/// Dosyalar burada **eşzamanlı** okunur ve yükleyiciye bellekteki metin
/// verilir. Böylece `testWidgets` içinde bir repository okuması, `runAsync`
/// gerekmeden bir `pump()` ile tamamlanır (gerçek dosya okuması sahte zamanda
/// hiç bitmez). Saat verilmezse [FakeAppClock] kullanılır.
Future<void> setUpTestDependencies({AppClock? clock}) async {
  // `assets/mock` altındaki her `.json` dosyası; yeni dosya eklenince bu
  // yardımcı değişmez.
  final files = {
    for (final file in Directory('assets/mock').listSync().whereType<File>())
      if (file.path.endsWith('.json'))
        file.uri.pathSegments.last.replaceAll('.json', ''): file
            .readAsStringSync(),
  };
  await ProjectDependency.reset();
  await ProjectDependency.setup(
    mockAssetLoader: (name) async {
      final text = files[name];
      if (text == null) throw StateError('Sahte veri dosyası yok: $name');
      return text;
    },
    clock: clock ?? FakeAppClock(),
  );
  addTearDown(ProjectDependency.reset);
}

/// Hero'nun hareketli arka planını (D-52) bu test için açar; test bitince
/// yeniden kapatır (`test/flutter_test_config.dart` varsayılanı). Hareket
/// açıkken hero görünürken `pumpAndSettle` bitmez: `pump(süre)` kullanın.
void allowSpaceMotion() {
  TfSpaceBackdrop.debugDisableMotion = false;
  addTearDown(() => TfSpaceBackdrop.debugDisableMotion = true);
}

/// Widget'ı uygulamanın teması, dili ve `ProviderScope` ile çizen yardımcılar.
extension PumpApp on WidgetTester {
  /// Ekranı [size] ölçüsüne getirir (test bitince geri alınır).
  void setScreenSize(Size size) {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
  }

  /// [child]'ı tek başına çizer.
  ///
  /// [settle] `false` ise animasyonların bitmesi beklenmez, tek kare çizilir
  /// (sonsuz animasyon, ör. bekleme göstergesi, içeren widget'lar için).
  Future<void> pumpApp(
    Widget child, {
    Size size = TfTestSizes.desktop,
    bool settle = true,
  }) async {
    setScreenSize(size);
    await pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: TfTheme.light(),
          locale: AppLocalizations.supportedLocales.first,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: TfApp.localizationsDelegates,
          home: child,
        ),
      ),
    );
    await _settle(settle);
  }

  /// Uygulamayı [router] ile çizer (rota testleri). [settle] için bkz.
  /// [pumpApp].
  Future<void> pumpRouter(
    GoRouter router, {
    Size size = TfTestSizes.desktop,
    bool settle = true,
  }) async {
    setScreenSize(size);
    await pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          theme: TfTheme.light(),
          locale: AppLocalizations.supportedLocales.first,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: TfApp.localizationsDelegates,
        ),
      ),
    );
    await _settle(settle);
  }

  Future<void> _settle(bool settle) => settle ? pumpAndSettle() : pump();
}
