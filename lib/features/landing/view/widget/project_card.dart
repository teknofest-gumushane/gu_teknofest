import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:tf_data/tf_data.dart';

/// Projeler bölümündeki tek proje kartı (tıklanamaz).
///
/// Üstte 16:9 görsel (veya yer tutucu), altında etiketler (`completed` ise
/// en başta "Tamamlandı" etiketi), en çok iki satır ad ve en çok dört satır
/// açıklama gösterir.
class ProjectCard extends StatelessWidget {
  /// Proje kartı oluşturur.
  const ProjectCard({required this.project, super.key});

  /// Gösterilecek proje.
  final ProjectModel project;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final isCompleted = project.status == ProjectStatus.completed;
    final hasTags = isCompleted || project.tags.isNotEmpty;
    final description = project.description.trim();

    return TfCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TfNetworkImage(
            path: project.imagePath,
            placeholderLabel: project.name,
            aspectRatio: TfSizes.cardImageAspectRatio,
          ),
          Padding(
            padding: TfInsets.all16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasTags) ...[
                  Wrap(
                    spacing: TfSpacing.s8,
                    runSpacing: TfSpacing.s8,
                    children: [
                      if (isCompleted)
                        TfTag(label: l10n.projectsStatusCompleted),
                      for (final tag in project.tags) TfTag(label: tag),
                    ],
                  ),
                  TfGap.h12,
                ],
                Text(
                  project.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tf.text.title.copyWith(color: colors.deep),
                ),
                if (description.isNotEmpty) ...[
                  TfGap.h8,
                  Text(
                    description,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: tf.text.bodySmall.copyWith(color: colors.textMuted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
