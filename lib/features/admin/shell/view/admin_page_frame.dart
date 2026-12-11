import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_max_width_box.dart';
import 'package:material_ui/material_ui.dart';

/// Admin paneli ekranlarının ortak sayfa çerçevesi.
///
/// Dikey kaydırılabilir alan, en fazla `TfSizes.contentMaxWidth` genişlik,
/// üstte başlık + isteğe bağlı eylem düğmeleri ve altında sayfa içeriği sunar.
/// 640 px altında eylem düğmeleri başlığın altına sarılır.
class AdminPageFrame extends StatelessWidget {
  /// Admin sayfa çerçevesi oluşturur.
  const AdminPageFrame({
    required this.title,
    required this.child,
    this.actions = const [],
    super.key,
  });

  /// Sayfa başlığı.
  final String title;

  /// Başlığın sağında (mobilde altında) gösterilen eylem düğmeleri.
  final List<Widget> actions;

  /// Sayfanın ana içeriği.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final header = Semantics(
      header: true,
      child: Text(
        title,
        style: tf.text.headline.copyWith(color: tf.colors.deep),
      ),
    );

    final actionWrap = Wrap(
      spacing: TfSpacing.s12,
      runSpacing: TfSpacing.s12,
      children: actions,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: TfSpacing.s24),
      child: TfMaxWidthBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (actions.isEmpty)
              header
            else if (context.isMobile) ...[
              header,
              TfGap.h12,
              actionWrap,
            ] else
              Row(
                children: [
                  Expanded(child: header),
                  TfGap.w16,
                  actionWrap,
                ],
              ),
            TfGap.h24,
            child,
          ],
        ),
      ),
    );
  }
}
