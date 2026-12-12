import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// Projeler bölümündeki tek proje kartı (koyu bant, tıklanamaz).
///
/// Üstte alttan kararan 16:9 görsel (veya yer tutucu) ve sol altında sıra
/// numarası ([number], "01"), altında mavi hap etiketler (`completed` ise en
/// başta "Tamamlandı"), en çok iki satır ad ve en çok dört satır açıklama.
///
/// Üzerine gelince [TfSizes.cardLift] kadar yükselir, çerçevesi `primary`
/// olur ve mavi ışır; görsel [TfSizes.imageHoverScale] oranında yakınlaşır.
/// Hareket azaltılmışsa geçişler anında olur.
class ProjectCard extends ConsumerStatefulWidget {
  /// Proje kartı oluşturur.
  const ProjectCard({required this.project, this.number, super.key});

  /// Gösterilecek proje.
  final ProjectModel project;

  /// Görselin üstündeki sıra numarası (1 → "01"); `null` ise gösterilmez.
  /// Ekran okuyucudan gizlenir.
  final int? number;

  @override
  ConsumerState<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends ConsumerState<ProjectCard> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final hovered = _hovered;
    final duration = tf.duration(TfMotion.base);

    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: AnimatedContainer(
        duration: duration,
        curve: TfMotion.standard,
        transform: Matrix4.translationValues(
          0,
          hovered ? -TfSizes.cardLift : 0,
          0,
        ),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.bandCard,
          borderRadius: TfRadius.cardAll,
          boxShadow: hovered ? TfShadows.bandCardHover : const <BoxShadow>[],
        ),
        // Kenarlık görselin üstüne çizilir: görsel kenarlığı örtmez.
        foregroundDecoration: BoxDecoration(
          borderRadius: TfRadius.cardAll,
          border: Border.all(
            color: hovered ? colors.primary : colors.bandLine,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _ProjectCardMedia(
              project: widget.project,
              number: widget.number,
              hovered: hovered,
            ),
            _ProjectCardBody(project: widget.project),
          ],
        ),
      ),
    );
  }
}

class _ProjectCardMedia extends StatelessWidget {
  const _ProjectCardMedia({
    required this.project,
    required this.number,
    required this.hovered,
  });

  final ProjectModel project;
  final int? number;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final number = this.number;
    return AspectRatio(
      aspectRatio: TfSizes.cardImageAspectRatio,
      child: ClipRect(
        child: ColoredBox(
          color: colors.deep,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedScale(
                key: const ValueKey('project-card-image-scale'),
                scale: hovered ? TfSizes.imageHoverScale : 1,
                duration: tf.duration(TfMotion.slow),
                curve: TfMotion.standard,
                child: TfNetworkImage(
                  path: project.imagePath,
                  placeholderLabel: project.name,
                ),
              ),
              const IgnorePointer(
                child: DecoratedBox(
                  key: ValueKey('project-card-scrim'),
                  decoration: BoxDecoration(
                    gradient: TfGradients.cardImageScrim,
                  ),
                ),
              ),
              if (number != null)
                Positioned(
                  left: TfSpacing.s16,
                  bottom: TfSpacing.s12,
                  child: ExcludeSemantics(
                    child: Text(
                      TfSectionFrame.formatNumber(number),
                      key: const ValueKey('project-card-number'),
                      style: tf.text.eyebrowNumber.copyWith(
                        color: colors.onBrand,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectCardBody extends StatelessWidget {
  const _ProjectCardBody({required this.project});

  final ProjectModel project;

  static const EdgeInsets _padding = EdgeInsets.fromLTRB(
    TfSpacing.s22,
    TfSpacing.s20,
    TfSpacing.s22,
    TfSpacing.s24,
  );

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final isCompleted = project.status == ProjectStatus.completed;
    final hasTags = isCompleted || project.tags.isNotEmpty;
    final description = project.description.trim();

    return Padding(
      padding: _padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasTags) ...[
            Wrap(
              spacing: TfSpacing.s6,
              runSpacing: TfSpacing.s6,
              children: [
                if (isCompleted)
                  TfTag(
                    label: l10n.projectsStatusCompleted,
                    tone: TfTagTone.band,
                  ),
                for (final tag in project.tags)
                  TfTag(label: tag, tone: TfTagTone.band),
              ],
            ),
            TfGap.h12,
          ],
          Text(
            project.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tf.text.title.copyWith(color: colors.onBrand),
          ),
          if (description.isNotEmpty) ...[
            TfGap.h12,
            Text(
              description,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: tf.text.bodySmall.copyWith(color: colors.onBrandMuted),
            ),
          ],
        ],
      ),
    );
  }
}
