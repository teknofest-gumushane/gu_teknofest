import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:material_ui/material_ui.dart';

/// Admin listelerinde başlık, açıklama, rozet ve eylemleri ortaklaştıran satır.
class TfListRow extends StatelessWidget {
  const TfListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.badges = const [],
    this.actions = const [],
    this.isMuted = false,
    this.semanticLabel,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> badges;
  final List<Widget> actions;
  final bool isMuted;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final textColor = isMuted ? colors.textSubtle : colors.deep;
    final subtitleColor = isMuted ? colors.textSubtle : colors.textMuted;
    final text = Flexible(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tf.text.title.copyWith(color: textColor),
          ),
          if (subtitle case final value?) ...[
            TfGap.h4,
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: tf.text.bodySmall.copyWith(color: subtitleColor),
            ),
          ],
          if (badges.isNotEmpty) ...[
            TfGap.h8,
            Wrap(
              spacing: TfSpacing.s8,
              runSpacing: TfSpacing.s4,
              children: badges,
            ),
          ],
        ],
      ),
    );

    final actionsWrap = Wrap(
      alignment: WrapAlignment.end,
      spacing: TfSpacing.s8,
      runSpacing: TfSpacing.s4,
      children: actions,
    );

    final content = context.isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (leading != null) ...[leading!, TfGap.w12],
                  text,
                ],
              ),
              if (actions.isNotEmpty) ...[TfGap.h12, actionsWrap],
            ],
          )
        : Row(
            children: [
              if (leading != null) ...[leading!, TfGap.w12],
              text,
              if (actions.isNotEmpty) ...[
                TfGap.w16,
                Flexible(child: actionsWrap),
              ],
            ],
          );

    return Semantics(
      container: true,
      label: semanticLabel ?? title,
      child: TfCard(
        padding: const EdgeInsets.all(TfSpacing.s16),
        child: content,
      ),
    );
  }
}
