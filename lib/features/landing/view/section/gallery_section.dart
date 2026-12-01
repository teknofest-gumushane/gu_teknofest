import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/gallery_state.dart';
import 'package:gu_teknofest/features/landing/provider/gallery_view_model.dart';
import 'package:gu_teknofest/features/landing/view/widget/gallery_tile.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_image_viewer.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_responsive_grid.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:tf_data/tf_data.dart';

/// Galeri bölümü: üç sütunlu görsel ızgarası ve büyük görünüm penceresi
/// (`docs/analiz.md` §1 "Galeri", §2 "Galeri penceresi").
class GallerySection extends ConsumerStatefulWidget {
  /// Galeri bölümünü oluşturur.
  const GallerySection({super.key});

  @override
  ConsumerState<GallerySection> createState() => _GallerySectionState();
}

class _GallerySectionState extends ConsumerState<GallerySection> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future.microtask(() async {
        if (!mounted) return;
        await ref.read(galleryViewModelProvider.notifier).fetch();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(galleryViewModelProvider);
    return TfSectionFrame(
      eyebrow: l10n.galleryEyebrow,
      title: l10n.galleryTitle,
      alternate: true,
      child: _buildBody(context, l10n, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    GalleryState state,
  ) {
    if (state.isError) {
      return TfErrorState(
        message: l10n.galleryErrorMessage,
        onRetry: () => ref.read(galleryViewModelProvider.notifier).fetch(),
      );
    }
    if (state.isFetching) {
      return const TfLoadingState();
    }
    if (state.items.isEmpty) {
      return TfEmptyState(title: l10n.galleryEmptyTitle);
    }
    return TfResponsiveGrid(
      children: [
        for (var i = 0; i < state.items.length; i++)
          GalleryTile(
            item: state.items[i],
            onOpen: () => _openViewer(context, state.items, i),
          ),
      ],
    );
  }

  void _openViewer(
    BuildContext context,
    List<GalleryItemModel> items,
    int initialIndex,
  ) {
    unawaited(
      showTfImageViewer(
        context: context,
        title: context.l10n.galleryViewerTitle,
        images: [
          for (final item in items)
            TfViewerImage(
              path: item.imagePath,
              title: item.title,
              description: item.description,
            ),
        ],
        initialIndex: initialIndex,
      ),
    );
  }
}
