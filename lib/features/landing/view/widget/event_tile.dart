import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// [EventTile] görünümü.
enum EventTileVariant {
  /// Öne çıkan yaklaşan etkinlik: gradyanlı kart, büyük tarih bloğu,
  /// yıldızlar ve yörünge halkaları.
  featured,

  /// İkinci ve sonraki yaklaşan etkinlikler: koyu bant üstünde sade kart.
  compact,

  /// Geçmiş etkinlik zaman çizelgesi kartı: küçük görseller ve
  /// "n görseli gör" butonu.
  timeline,
}

/// Etkinlikler bölümündeki tek etkinlik kartı (koyu bant üstünde): tarih,
/// ad, bilgi satırı, isteğe bağlı açıklama ve geçmiş etkinliklerde görseller.
class EventTile extends ConsumerStatefulWidget {
  /// Etkinlik kartı oluşturur. [onViewImages] verilmezse ya da etkinliğin
  /// görseli yoksa küçük görseller ve görsel butonu çizilmez (yalnız
  /// [EventTileVariant.timeline] görünümünde çizilir).
  const EventTile({
    required this.event,
    this.variant = EventTileVariant.timeline,
    this.onViewImages,
    super.key,
  });

  /// Kartta en fazla gösterilen küçük görsel sayısı.
  static const int maxThumbnails = 3;

  /// Gösterilecek etkinlik.
  final EventModel event;

  /// Kartın görünümü.
  final EventTileVariant variant;

  /// Görsel penceresini verilen sıradaki görselden açar. Buton ilk görselden
  /// (0), küçük görseller kendi sıralarından açar.
  final ValueChanged<int>? onViewImages;

  @override
  ConsumerState<EventTile> createState() => _EventTileState();
}

class _EventTileState extends ConsumerState<EventTile> {
  bool _hovered = false;

  EventModel get _event => widget.event;

  @override
  Widget build(BuildContext context) => switch (widget.variant) {
    EventTileVariant.featured => _buildFeatured(context),
    EventTileVariant.compact || EventTileVariant.timeline => _buildCard(
      context,
    ),
  };

  Widget _buildFeatured(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final padding = context.isDesktop ? TfSpacing.s32 : TfSpacing.s24;
    final description = _event.description.trim();

    return Semantics(
      container: true,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: TfGradients.featureCard,
          borderRadius: TfRadius.xlAll,
          border: Border.all(color: colors.bandLine),
          boxShadow: TfShadows.featureCard,
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: TfStarField(density: TfStarDensity.sparse, seed: 3),
            ),
            TfDecor.featureRingOuter.positioned(
              TfOrbitRings.ring(tone: TfOrbitTone.line),
            ),
            TfDecor.featureRingInner.positioned(
              TfOrbitRings.ring(dashed: true, tone: TfOrbitTone.line),
            ),
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _EventDateBlock(eventTime: _event.eventTime),
                  TfGap.h20,
                  Text(
                    _event.name,
                    style: tf.text.featureTitle.copyWith(color: colors.onBrand),
                  ),
                  TfGap.h12,
                  _EventMeta(text: _metaText(context.l10n)),
                  if (description.isNotEmpty) ...[
                    TfGap.h16,
                    Text(
                      description,
                      style: tf.text.body.copyWith(color: colors.onBrand),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final description = _event.description.trim();
    final openImages = widget.onViewImages;
    final images = _event.images;
    final showImages =
        widget.variant == EventTileVariant.timeline &&
        openImages != null &&
        images.isNotEmpty;

    return MouseRegion(
      onEnter: (_) {
        if (!_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: Semantics(
        container: true,
        child: AnimatedContainer(
          duration: tf.duration(TfMotion.base),
          curve: TfMotion.standard,
          transform: Matrix4.translationValues(
            0,
            _hovered ? -TfSizes.timelineLift : 0,
            0,
          ),
          padding: const EdgeInsets.all(TfSpacing.s20),
          decoration: BoxDecoration(
            color: colors.bandCard,
            borderRadius: TfRadius.lgAll,
            border: Border.all(
              color: _hovered ? colors.glassBorder : colors.bandLine,
            ),
            boxShadow: _hovered ? TfShadows.timelineHover : const [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _event.eventTime.trLongDate.trUpper(),
                style: tf.text.overline.copyWith(color: colors.onBrandMuted),
              ),
              const SizedBox(height: TfSpacing.s6),
              Text(
                _event.name,
                style: tf.text.title.copyWith(color: colors.onBrand),
              ),
              const SizedBox(height: TfSpacing.s6),
              _EventMeta(text: _metaText(l10n)),
              if (description.isNotEmpty) ...[
                const SizedBox(height: TfSpacing.s10),
                Text(
                  description,
                  style: tf.text.bodyMedium.copyWith(color: colors.onBrand),
                ),
              ],
              if (showImages) ...[
                TfGap.h16,
                Row(
                  children: [
                    for (var i = 0; i < EventTile.maxThumbnails; i++) ...[
                      if (i > 0) TfGap.w8,
                      Expanded(
                        child: i < images.length
                            ? _EventThumbnail(
                                image: images[i],
                                label: _thumbnailLabel(l10n, images[i], i),
                                onTap: () => openImages(i),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: TfSpacing.s14),
                TfButton(
                  variant: TfButtonVariant.ghost,
                  icon: TfIcons.imagePlaceholder,
                  label: l10n.eventsViewImages(images.length),
                  onPressed: () => openImages(0),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _thumbnailLabel(
    AppLocalizations l10n,
    EventImageModel image,
    int index,
  ) {
    final title = image.title?.trim() ?? '';
    return title.isNotEmpty ? title : l10n.eventsImageThumbFallback(index + 1);
  }

  String _metaText(AppLocalizations l10n) {
    final time = _event.eventTime.trTime;
    final location = _event.location.trim();
    final place = _event.place.trim();
    if (location.isNotEmpty && place.isNotEmpty) {
      return l10n.eventsMetaFull(time, location, place);
    }
    if (location.isNotEmpty) {
      return l10n.eventsMetaLocation(time, location);
    }
    if (place.isNotEmpty) {
      return l10n.eventsMetaPlace(time, place);
    }
    return time;
  }
}

/// Öne çıkan kartın tarih bloğu: büyük gün rakamı, yanında ay ve yıl; altında
/// ince ayraç. Ekran okuyucuya tek parça uzun tarih ("18 Şubat 2027") okunur.
class _EventDateBlock extends StatelessWidget {
  const _EventDateBlock({required this.eventTime});

  final DateTime eventTime;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final local = eventTime.inIstanbul;
    final monthStyle = tf.text.eyebrow.copyWith(color: colors.onBrandMuted);

    return Semantics(
      container: true,
      label: eventTime.trLongDate,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.bandLine)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: TfSpacing.s20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DateFormat('d', 'tr').format(local),
                style: tf.text.dateDisplay.copyWith(color: colors.onBrand),
              ),
              const SizedBox(width: TfSpacing.s14),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: TfSpacing.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('MMMM', 'tr').format(local).trUpper(),
                        style: monthStyle,
                      ),
                      Text(
                        DateFormat('y', 'tr').format(local),
                        style: monthStyle,
                      ),
                    ],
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

/// Konum simgeli bilgi satırı: "16:00 · Konum - Salon".
class _EventMeta extends StatelessWidget {
  const _EventMeta({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: TfSpacing.s2),
          child: TfIcon(
            TfIcons.location,
            size: TfSizes.iconSmMd,
            color: colors.onBrandMuted,
          ),
        ),
        TfGap.w8,
        Expanded(
          child: Text(
            text,
            style: tf.text.bodySmall.copyWith(color: colors.onBrandMuted),
          ),
        ),
      ],
    );
  }
}

/// Geçmiş etkinlik kartındaki küçük görsel düğmesi (4:3). Üzerine gelince
/// görsel yakınlaşır; klavye odağında beyaz çerçeve çizilir; Enter / Space
/// ile açılır.
class _EventThumbnail extends ConsumerStatefulWidget {
  const _EventThumbnail({
    required this.image,
    required this.label,
    required this.onTap,
  });

  final EventImageModel image;
  final String label;
  final VoidCallback onTap;

  @override
  ConsumerState<_EventThumbnail> createState() => _EventThumbnailState();
}

class _EventThumbnailState extends ConsumerState<_EventThumbnail> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;

    return Semantics(
      button: true,
      label: widget.label,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (value) {
          if (_hovered != value) setState(() => _hovered = value);
        },
        onShowFocusHighlight: (value) {
          if (_focused != value) setState(() => _focused = value);
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onTap,
          child: AspectRatio(
            aspectRatio: TfSizes.galleryAspectRatio,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colors.deep,
                borderRadius: TfRadius.thumbAll,
              ),
              foregroundDecoration: _focused
                  ? BoxDecoration(
                      borderRadius: TfRadius.thumbAll,
                      border: Border.all(
                        color: colors.onBrand,
                        width: TfSizes.focusRing,
                      ),
                    )
                  : null,
              child: AnimatedScale(
                scale: _hovered ? TfSizes.thumbHoverScale : 1,
                duration: tf.duration(TfMotion.base),
                curve: TfMotion.standard,
                child: TfNetworkImage(
                  path: widget.image.path,
                  placeholderLabel: widget.label,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
