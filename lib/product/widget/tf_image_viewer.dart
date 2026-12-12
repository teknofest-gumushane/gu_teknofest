import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Görsel penceresinde gösterilecek tek görsel öğesi.
///
/// Ortak widget `tf_data` modellerine bağlanmaz; çağıran taraf kendi modelini
/// bu sınıfa çevirir.
final class TfViewerImage {
  /// Görsel öğesi oluşturur.
  const TfViewerImage({required this.path, this.title, this.description});

  /// Depolama yolu; `null` ya da boşsa yer tutucu gösterilir.
  final String? path;

  /// Görselin başlığı; `null` ya da boşsa başlık satırı çizilmez.
  final String? title;

  /// Görselin açıklaması; `null` ya da boşsa açıklama satırı çizilmez.
  final String? description;
}

/// Ortak görsel penceresini açar.
///
/// Pencereyi [showTfDialog] kabuğuyla açar; [initialIndex] sırasındaki
/// görselle başlar. [images] boşsa pencere açılmaz ve hemen döner.
///
/// Uçlarda başa sarmaz: ilk görselde "önceki", son görselde "sonraki" butonu
/// devre dışıdır. Tek görsel varsa gezinme butonları ve sayaç çizilmez.
/// Sol ve sağ ok tuşları görseller arasında gezinir; Esc ve kapat butonu
/// pencereyi kapatır.
Future<void> showTfImageViewer({
  required BuildContext context,
  required String title,
  required List<TfViewerImage> images,
  int initialIndex = 0,
  Widget? header,
  bool showCounter = true,
}) async {
  if (images.isEmpty) return;
  final clampedIndex = initialIndex.clamp(0, images.length - 1);
  await showTfDialog<void>(
    context: context,
    title: title,
    builder: (_) => _TfImageViewerBody(
      windowTitle: title,
      images: images,
      initialIndex: clampedIndex,
      header: header,
      showCounter: showCounter,
    ),
  );
}

class _TfImageViewerBody extends StatefulWidget {
  const _TfImageViewerBody({
    required this.windowTitle,
    required this.images,
    required this.initialIndex,
    required this.showCounter,
    this.header,
  });

  final String windowTitle;
  final List<TfViewerImage> images;
  final int initialIndex;
  final Widget? header;
  final bool showCounter;

  @override
  State<_TfImageViewerBody> createState() => _TfImageViewerBodyState();
}

class _TfImageViewerBodyState extends State<_TfImageViewerBody> {
  late int _index = widget.initialIndex;

  bool get _hasPrevious => _index > 0;
  bool get _hasNext => _index < widget.images.length - 1;

  void _previous() {
    if (!_hasPrevious) return;
    setState(() => _index--);
  }

  void _next() {
    if (!_hasNext) return;
    setState(() => _index++);
  }

  String? _nonEmpty(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final current = widget.images[_index];
    final imageTitle = _nonEmpty(current.title);
    final imageDescription = _nonEmpty(current.description);
    final placeholderLabel = imageTitle ?? widget.windowTitle;
    final hasNavigation = widget.images.length > 1;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): _previous,
        const SingleActivator(LogicalKeyboardKey.arrowRight): _next,
      },
      child: Focus(
        autofocus: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.header case final header?) ...[
              header,
              TfGap.h16,
            ],
            ClipRRect(
              borderRadius: TfRadius.mdAll,
              child: ColoredBox(
                color: colors.surface,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Görsel alanı genişliğe göre 16:9; alçak ekranda
                    // yükseklik ekranın belli bir oranıyla sınırlanır ve
                    // görsel ortada, oranı korunarak küçülür.
                    final height = math.min(
                      constraints.maxWidth / TfSizes.viewerAspectRatio,
                      MediaQuery.sizeOf(context).height *
                          TfSizes.viewerImageMaxHeightFactor,
                    );
                    return SizedBox(
                      key: const ValueKey('tf-image-viewer-stage'),
                      height: height,
                      child: Center(
                        child: TfNetworkImage(
                          path: current.path,
                          placeholderLabel: placeholderLabel,
                          fit: BoxFit.contain,
                          aspectRatio: TfSizes.viewerAspectRatio,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (imageTitle != null || imageDescription != null) ...[
              TfGap.h16,
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (imageTitle != null)
                      Text(
                        imageTitle,
                        style: tf.text.title.copyWith(color: colors.deep),
                      ),
                    if (imageTitle != null && imageDescription != null)
                      TfGap.h4,
                    if (imageDescription != null)
                      Text(
                        imageDescription,
                        style: tf.text.bodySmall.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (hasNavigation) ...[
              TfGap.h16,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TfIconButton(
                    icon: TfIcons.arrowBack,
                    label: l10n.viewerPrevious,
                    onPressed: _hasPrevious ? _previous : null,
                  ),
                  if (widget.showCounter) ...[
                    TfGap.w16,
                    Flexible(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          l10n.viewerCounter(_index + 1, widget.images.length),
                          style: tf.text.label.copyWith(color: colors.deep),
                        ),
                      ),
                    ),
                    TfGap.w16,
                  ] else
                    TfGap.w16,
                  TfIconButton(
                    icon: TfIcons.arrowForward,
                    label: l10n.viewerNext,
                    onPressed: _hasNext ? _next : null,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
