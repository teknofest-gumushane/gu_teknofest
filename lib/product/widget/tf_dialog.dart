import 'package:flutter/services.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// Ortak pencere kabuğuyla bir pencere açar.
///
/// [builder] pencerenin gövdesini verir; başlık satırını ve kapat butonunu
/// [TfDialog] çizer. Pencere arkasında bulanıklık yoktur (D-33); yalnızca
/// `colors.scrim` renkli karartma kullanılır.
///
/// Kapanma yolları: kapat butonu, Esc tuşu ve dışarı tıklama.
/// [barrierDismissible] `false` verilirse dışarı tıklama pencereyi kapatmaz;
/// kapat butonu ve Esc yine çalışır. İçerikten sonuç döndürmek için
/// `Navigator.of(context).pop(sonuç)` çağrılır.
Future<T?> showTfDialog<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final tf = context.tf;
  final l10n = context.l10n;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: l10n.commonClose,
    barrierColor: tf.colors.scrim,
    transitionDuration: tf.duration(TfMotion.base),
    pageBuilder: (dialogContext, _, _) => TfDialog(
      title: title,
      child: builder(dialogContext),
    ),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation.drive(CurveTween(curve: TfMotion.standard)),
      child: child,
    ),
  );
}

/// Ortak pencere kabuğu: sabit başlık satırı, kapat butonu ve kaydırılabilir
/// gövde.
///
/// Genelde doğrudan değil, [showTfDialog] üzerinden kullanılır.
class TfDialog extends StatelessWidget {
  /// Pencere kabuğunu oluşturur.
  const TfDialog({required this.title, required this.child, super.key});

  /// Pencerenin başlığı (üst satırda ve ekran okuyucuda görünür).
  final String title;

  /// Kaydırılabilir gövde içeriği.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final gutter = context.pageGutter;

    void close() => Navigator.of(context).maybePop();

    return CallbackShortcuts(
      bindings: {
        // barrierDismissible: false iken ModalRoute'un varsayılan Esc
        // eylemi devre dışı kalır; Esc bu kabukta her zaman kapatır.
        const SingleActivator(LogicalKeyboardKey.escape): close,
      },
      child: FocusScope(
        autofocus: true,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(gutter),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: TfSizes.dialogMaxWidth,
                ),
                child: Semantics(
                  scopesRoute: true,
                  namesRoute: true,
                  explicitChildNodes: true,
                  label: title,
                  child: Material(
                    color: colors.card,
                    borderRadius: TfRadius.xlAll,
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: TfSpacing.s24,
                            vertical: TfSpacing.s16,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    title,
                                    style: tf.text.title.copyWith(
                                      color: colors.deep,
                                    ),
                                  ),
                                ),
                              ),
                              TfGap.w12,
                              TfIconButton(
                                icon: TfIcons.close,
                                label: l10n.commonClose,
                                onPressed: close,
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          height: TfSizes.borderThin,
                          color: colors.divider,
                        ),
                        Flexible(
                          child: SingleChildScrollView(
                            padding: TfInsets.all24,
                            child: child,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
