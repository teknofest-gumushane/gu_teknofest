import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:tf_data/tf_data.dart';

/// Galeri ızgarasındaki tek görsel karosu.
///
/// Masaüstünde (`context.isDesktop`) başlık şeridi yalnızca fareyle üzerine
/// gelindiğinde ya da klavye odağı karodayken belirir; daha dar ekranlarda
/// her zaman görünür.
class GalleryTile extends ConsumerStatefulWidget {
  /// Galeri karosu oluşturur.
  const GalleryTile({required this.item, required this.onOpen, super.key});

  /// Gösterilecek galeri kaydı.
  final GalleryItemModel item;

  /// Karoya dokunulunca ya da Enter / Space ile etkinleştirilince çağrılır.
  final VoidCallback onOpen;

  @override
  ConsumerState<GalleryTile> createState() => _GalleryTileState();
}

class _GalleryTileState extends ConsumerState<GalleryTile> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final title = widget.item.title.trim();
    final showCaption =
        title.isNotEmpty && (!context.isDesktop || _hovered || _focused);

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) {
        if (_focused != focused) setState(() => _focused = focused);
      },
      child: MouseRegion(
        onEnter: (_) {
          if (!_hovered) setState(() => _hovered = true);
        },
        onExit: (_) {
          if (_hovered) setState(() => _hovered = false);
        },
        child: TfCard(
          padding: EdgeInsets.zero,
          onTap: widget.onOpen,
          semanticLabel: widget.item.title,
          child: Stack(
            children: [
              TfNetworkImage(
                path: widget.item.imagePath,
                placeholderLabel: widget.item.title,
                aspectRatio: TfSizes.galleryAspectRatio,
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedSwitcher(
                  duration: tf.duration(TfMotion.fast),
                  switchInCurve: TfMotion.standard,
                  switchOutCurve: TfMotion.standard,
                  child: showCaption
                      ? SizedBox(
                          key: const ValueKey('gallery_caption'),
                          width: double.infinity,
                          child: ColoredBox(
                            color: colors.scrim,
                            child: Padding(
                              padding: TfInsets.all12,
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tf.text.label.copyWith(
                                  color: colors.onBrand,
                                ),
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
