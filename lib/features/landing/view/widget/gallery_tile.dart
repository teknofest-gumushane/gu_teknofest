import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:tf_data/tf_data.dart';

/// Galeri mozaiğindeki tek görsel karosu (koyu bant).
///
/// Karo ebeveyninin verdiği alanı doldurur; görsel kutuya `cover` ile oturur.
/// Masaüstünde (`context.isDesktop`) alttan gradyanla kararan başlık şeridi
/// yalnızca fareyle üzerine gelindiğinde ya da klavye odağı karodayken belirir
/// (hafif yukarı kayarak); aynı anda görsel [TfSizes.imageHoverScale] kadar
/// yakınlaşır ve karo [TfShadows.tileHover] ışımasını alır. Daha dar ekranlarda
/// şerit her zaman görünür ve büyütme ikonu çizilmez.
///
/// Karo ekran okuyucuya tek bir buton olarak, başlığıyla bildirilir; Enter ve
/// Space ile çalışır, odakta beyaz çerçeve alır.
class GalleryTile extends ConsumerStatefulWidget {
  /// Galeri karosu oluşturur. [featured] mozaiğin büyük (2 × 2) karosudur:
  /// başlığı daha büyük yazılır ve birden çok satıra sarılabilir.
  const GalleryTile({
    required this.item,
    required this.onOpen,
    this.featured = false,
    super.key,
  });

  /// Gösterilecek galeri kaydı.
  final GalleryItemModel item;

  /// Karoya dokunulunca ya da Enter / Space ile etkinleştirilince çağrılır.
  final VoidCallback onOpen;

  /// Mozaiğin büyük karosu mu.
  final bool featured;

  @override
  ConsumerState<GalleryTile> createState() => _GalleryTileState();
}

class _GalleryTileState extends ConsumerState<GalleryTile> {
  bool _hovered = false;
  bool _focused = false;

  void _activate() => widget.onOpen();

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  void _setFocused(bool value) {
    if (_focused != value) setState(() => _focused = value);
  }

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final isDesktop = context.isDesktop;
    final title = widget.item.title.trim();
    final active = _hovered || _focused;
    final showCaption = title.isNotEmpty && (!isDesktop || active);

    final tile = AnimatedContainer(
      duration: tf.duration(TfMotion.base),
      curve: TfMotion.standard,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.deep,
        borderRadius: TfRadius.lgAll,
        boxShadow: active ? TfShadows.tileHover : null,
      ),
      foregroundDecoration: _focused
          ? BoxDecoration(
              borderRadius: TfRadius.lgAll,
              border: Border.all(
                color: colors.onBrand,
                width: TfSizes.focusRing,
              ),
            )
          : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedScale(
            scale: active ? TfSizes.imageHoverScale : 1,
            duration: tf.duration(TfMotion.slow),
            curve: TfMotion.standard,
            child: TfNetworkImage(
              path: widget.item.imagePath,
              placeholderLabel: widget.item.title,
            ),
          ),
          IgnorePointer(
            child: AnimatedOpacity(
              key: const ValueKey('gallery_scrim'),
              opacity: showCaption ? 1 : 0,
              duration: tf.duration(TfMotion.base),
              curve: TfMotion.standard,
              child: const DecoratedBox(
                decoration: BoxDecoration(gradient: TfGradients.tileScrim),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedSwitcher(
              duration: tf.duration(TfMotion.base),
              switchInCurve: TfMotion.standard,
              switchOutCurve: TfMotion.standard,
              transitionBuilder: _captionTransition,
              child: showCaption
                  ? _Caption(
                      key: const ValueKey('gallery_caption'),
                      title: title,
                      featured: widget.featured,
                      showAction: isDesktop,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      button: true,
      label: widget.item.title,
      onTap: _activate,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        // Odak çerçevesi yalnız klavye kipinde (CSS `:focus-visible`).
        // Vurgu kipi odak alındıktan sonra değişirse ikinci geri çağrı
        // günceller.
        onFocusChange: (focused) => _setFocused(
          focused &&
              FocusManager.instance.highlightMode ==
                  FocusHighlightMode.traditional,
        ),
        onShowFocusHighlight: _setFocused,
        // Space ve masaüstü Enter `ActivateIntent`; web'de Enter
        // `ButtonActivateIntent` gönderir. İkisi de bağlanır.
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        // Üzerine gelme, odak vurgusu kipinden bağımsız izlenir.
        child: MouseRegion(
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Dokunma eylemi yukarıdaki Semantics düğümünde; ikinci bir
            // dokunulabilir düğüm oluşmasın.
            excludeFromSemantics: true,
            onTap: _activate,
            // Karo tek bir buton olarak bildirilir; içi ayrıca okunmaz.
            child: ExcludeSemantics(child: tile),
          ),
        ),
      ),
    );
  }

  /// Başlık şeridi belirirken soluklaşarak açılır ve [TfSpacing.s8] aşağıdan
  /// yerine kayar.
  static Widget _captionTransition(Widget child, Animation<double> animation) {
    return FadeTransition(
      opacity: animation,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, (1 - animation.value) * TfSpacing.s8),
          child: child,
        ),
        child: child,
      ),
    );
  }
}

/// Karonun alt başlık şeridi: başlık ve (masaüstünde) büyütme rozeti.
class _Caption extends StatelessWidget {
  const _Caption({
    required this.title,
    required this.featured,
    required this.showAction,
    super.key,
  });

  final String title;
  final bool featured;
  final bool showAction;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final style = featured ? tf.text.title : tf.text.labelLarge;
    return Padding(
      padding: TfInsets.all16,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: featured ? 3 : 1,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(color: colors.onBrand),
            ),
          ),
          if (showAction) ...[
            TfGap.w12,
            Container(
              key: const ValueKey('gallery_caption_action'),
              width: TfSizes.tileActionSize,
              height: TfSizes.tileActionSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.bandLine,
                shape: BoxShape.circle,
                border: Border.all(color: colors.bandLineStrong),
              ),
              child: TfIcon(
                TfIcons.expand,
                size: TfSizes.iconSm,
                color: colors.onBrand,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
