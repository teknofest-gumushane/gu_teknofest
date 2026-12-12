import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/theme/tf_typography.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';

/// Tüm testlerden önce çalışır: gömülü Inter yazı tipini yükler. Böylece metin
/// ölçüleri tarayıcıdakiyle aynıdır ve taşma testleri gerçeği yansıtır
/// (varsayılan test yazı tipinde her harf kare genişliğindedir).
///
/// Hero'nun hareketli arka planı (D-52) testlerde varsayılan olarak kapalıdır:
/// sonsuz animasyon `pumpAndSettle`'ı takardı. Hareketi deneyen testler
/// `allowSpaceMotion()` (`test/helpers/pump_app.dart`) ile açar.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  TfSpaceBackdrop.debugDisableMotion = true;
  final loader = FontLoader(TfTypography.fontFamily);
  for (final weight in const ['Regular', 'Medium', 'SemiBold']) {
    final bytes = await File('assets/fonts/Inter-$weight.ttf').readAsBytes();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
  await testMain();
}
