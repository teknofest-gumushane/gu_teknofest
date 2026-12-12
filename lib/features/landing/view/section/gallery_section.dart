import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/gallery_state.dart';
import 'package:gu_teknofest/features/landing/provider/gallery_view_model.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/gallery_tile.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_image_viewer.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_reveal.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:tf_data/tf_data.dart';

/// Galeri bölümü: koyu bantta görsel mozaiği ve büyük görünüm penceresi
/// (`docs/analiz.md` §1 "Galeri", §2 "Galeri penceresi").
///
/// Mozaik altı görsellik gruplar halinde tekrar eder; her grubun ilk görseli
/// büyük (2 × 2) karodur. Tablet ve masaüstünde üç, mobilde iki sütun vardır
/// (bkz. [GalleryMosaicLayout]).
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
      tone: TfSectionTone.dark,
      number: LandingSectionId.gallery.number,
      pattern: TfSectionPattern.starsSparse,
      patternSeed: LandingSectionId.gallery.index,
      backdrop: [TfDecor.galleryRing.positioned(TfOrbitRings.ring())],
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
        onBrand: true,
      );
    }
    if (state.isFetching) {
      return const TfLoadingState(onBrand: true);
    }
    if (state.items.isEmpty) {
      return TfEmptyState(title: l10n.galleryEmptyTitle, onBrand: true);
    }
    return _GalleryMosaic(
      items: state.items,
      onOpen: (index) => _openViewer(context, state.items, index),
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

/// Galeri karolarını [GalleryMosaicLayout] yerleşimiyle çizer.
class _GalleryMosaic extends StatelessWidget {
  const _GalleryMosaic({required this.items, required this.onOpen});

  final List<GalleryItemModel> items;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final screenWidth = context.screenWidth;
    final layout = GalleryMosaicLayout(
      columns: isMobile ? 2 : 3,
      gap: isMobile ? TfSpacing.s12 : TfSpacing.s16,
      rowHeight: isMobile
          ? (screenWidth * TfSizes.galleryRowFactorMobile).clamp(
              TfSizes.galleryRowMinMobile,
              TfSizes.galleryRowMaxMobile,
            )
          : (screenWidth * TfSizes.galleryRowFactor).clamp(
              TfSizes.galleryRowMin,
              TfSizes.galleryRowMax,
            ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final rects = layout.place(items.length, constraints.maxWidth);
        return SizedBox(
          height: layout.heightOf(rects),
          // Karolar ekrandaki konumlarına göre değil, galeri sırasıyla
          // gezilir (Tab ve ekran okuyucu).
          child: FocusTraversalGroup(
            policy: WidgetOrderTraversalPolicy(),
            child: Stack(
              // Üzerine gelme ışıması karonun dışına taşar.
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < items.length; i++)
                  Positioned.fromRect(
                    rect: rects[i],
                    child: Semantics(
                      sortKey: OrdinalSortKey(i.toDouble()),
                      child: TfReveal(
                        child: GalleryTile(
                          item: items[i],
                          featured: layout.isFeatured(i),
                          onOpen: () => onOpen(i),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Galeri mozaiğinin yerleşim hesabı (saf; widget içermez).
///
/// Görseller altışar gruplanır ve her grup kendi satırlarını kullanır:
///
/// - Üç sütun (tablet ve masaüstü): `[1 1 2] [1 1 3] [4 5 6]`. Grupta iki
///   görsel varsa ikincisi sağ sütunu boydan boya kaplar; tek görsel tüm
///   genişliği iki satır boyunca kaplar; alt satırdaki görseller (1–3 adet)
///   genişliği eşit paylaşır.
/// - İki sütun (mobil): `[1 1] [1 1] [2 3] [4 5] [6 6]`. Büyük karodan sonra
///   görseller ikişer satıra dizilir; tek kalan son görsel tüm genişliği alır.
///
/// Böylece görsel sayısı ne olursa olsun mozaikte boşluk kalmaz.
@immutable
final class GalleryMosaicLayout {
  /// Yerleşim oluşturur.
  const GalleryMosaicLayout({
    required this.columns,
    required this.gap,
    required this.rowHeight,
  }) : assert(columns == 2 || columns == 3, 'Mozaik 2 ya da 3 sütunludur.');

  /// Bir gruptaki en fazla görsel sayısı.
  static const int groupSize = 6;

  /// Sütun sayısı (2 ya da 3).
  final int columns;

  /// Karolar arası boşluk.
  final double gap;

  /// Bir satırın yüksekliği.
  final double rowHeight;

  /// [index] sıradaki görsel grubunun büyük karosu mu.
  bool isFeatured(int index) => index % groupSize == 0;

  /// [count] görselin [width] genişliğindeki dikdörtgenleri, görsel sırasıyla.
  List<Rect> place(int count, double width) {
    final rects = <Rect>[];
    var row = 0;
    for (var start = 0; start < count; start += groupSize) {
      final size = math.min(groupSize, count - start);
      row += columns == 3
          ? _placeWide(rects, size, row, width)
          : _placeNarrow(rects, size, row, width);
    }
    return rects;
  }

  /// [rects] dikdörtgenlerini kapsayan toplam yükseklik.
  double heightOf(List<Rect> rects) =>
      rects.fold<double>(0, (bottom, rect) => math.max(bottom, rect.bottom));

  int _placeWide(List<Rect> rects, int size, int row, double width) {
    final column = _span(width, 3, 1);
    final big = _span(width, 3, 2);
    final rightX = big + gap;
    if (size == 1) {
      rects.add(_rect(0, row, width, 2));
      return 2;
    }
    rects.add(_rect(0, row, big, 2));
    if (size == 2) {
      rects.add(_rect(rightX, row, column, 2));
      return 2;
    }
    rects
      ..add(_rect(rightX, row, column, 1))
      ..add(_rect(rightX, row + 1, column, 1));
    final rest = size - 3;
    if (rest == 0) return 2;
    final share = _span(width, rest, 1);
    for (var i = 0; i < rest; i++) {
      rects.add(_rect(i * (share + gap), row + 2, share, 1));
    }
    return 3;
  }

  int _placeNarrow(List<Rect> rects, int size, int row, double width) {
    rects.add(_rect(0, row, width, 2));
    var current = row + 2;
    final half = _span(width, 2, 1);
    for (var i = 1; i < size; i += 2) {
      if (i + 1 < size) {
        rects
          ..add(_rect(0, current, half, 1))
          ..add(_rect(half + gap, current, half, 1));
      } else {
        rects.add(_rect(0, current, width, 1));
      }
      current++;
    }
    return current - row;
  }

  /// [parts] eşit parçaya bölünmüş [width] içinde [span] parçalık genişlik.
  double _span(double width, int parts, int span) {
    final unit = (width - (parts - 1) * gap) / parts;
    return unit * span + (span - 1) * gap;
  }

  Rect _rect(double x, int row, double width, int rowSpan) => Rect.fromLTWH(
    x,
    row * (rowHeight + gap),
    width,
    rowSpan * rowHeight + (rowSpan - 1) * gap,
  );
}
