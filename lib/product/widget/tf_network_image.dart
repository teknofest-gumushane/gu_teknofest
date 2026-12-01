import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/image/image_source_view_model.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// Depolama yolunu adrese çözerek görseli ya da yer tutucusunu çizen ortak
/// widget (`D-12`, `D-28`, `D-29`).
///
/// Çağıran yalnızca depolama yolunu ([path]) verir; çözümleme [ImageSourceViewModel]
/// tarafından yapılır ve aynı yol sayfada birden çok kez gösterilse de bir kez
/// çözülür. Sahte veri kipinde adres `null` döndüğünde yoldan türetilen renkte
/// ve üstünde [placeholderLabel] yazan bir kutu gösterilir (`D-28`).
class TfNetworkImage extends ConsumerStatefulWidget {
  /// Görsel widget'ı oluşturur.
  const TfNetworkImage({
    required this.path,
    required this.placeholderLabel,
    this.aspectRatio,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.borderRadius,
    super.key,
  });

  /// Depolama yolu; `null` ya da boşsa görsel yer tutucusu gösterilir.
  final String? path;

  /// Sahte veri kipindeki renkli kutunun üstünde gösterilecek başlık.
  final String placeholderLabel;

  /// Verilirse widget bu en/boy oranında kutu olur; verilmezse ebeveynini
  /// doldurur.
  final double? aspectRatio;

  /// Görselin kutuya yerleşim biçimi.
  final BoxFit fit;

  /// Ekran okuyucu etiketi; verilmezse görsel süs sayılır.
  final String? semanticLabel;

  /// Verilirse köşeler bu yarıçapla kırpılır.
  final BorderRadius? borderRadius;

  @override
  ConsumerState<TfNetworkImage> createState() => _TfNetworkImageState();
}

class _TfNetworkImageState extends ConsumerState<TfNetworkImage> {
  String? get _effectivePath {
    final value = widget.path;
    if (value == null || value.trim().isEmpty) return null;
    return value;
  }

  @override
  void initState() {
    super.initState();
    _scheduleResolve();
  }

  @override
  void didUpdateWidget(covariant TfNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _scheduleResolve();
    }
  }

  void _scheduleResolve() {
    final path = _effectivePath;
    if (path == null) return;
    unawaited(
      Future.microtask(() async {
        if (!mounted) return;
        await ref.read(imageSourceViewModelProvider(path).notifier).resolve();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = _effectivePath;
    var content = _buildContent(context, path);

    if (widget.borderRadius case final radius?) {
      content = ClipRRect(borderRadius: radius, child: content);
    }
    if (widget.aspectRatio case final ratio?) {
      content = AspectRatio(aspectRatio: ratio, child: content);
    }

    if (widget.semanticLabel case final label?) {
      return Semantics(
        image: true,
        label: label,
        excludeSemantics: true,
        child: content,
      );
    }
    return ExcludeSemantics(child: content);
  }

  Widget _buildContent(BuildContext context, String? path) {
    final colors = context.tf.colors;
    if (path == null) {
      return const _IconPlaceholder(icon: TfIcons.imagePlaceholder);
    }

    final state = ref.watch(imageSourceViewModelProvider(path));
    if (state.isError) {
      return const _IconPlaceholder(icon: TfIcons.error);
    }
    if (!state.isResolved) {
      return ColoredBox(color: colors.surface);
    }
    final url = state.url;
    if (url == null) {
      return _LabeledPlaceholder(path: path, label: widget.placeholderLabel);
    }

    return _NetworkImageBody(url: url, fit: widget.fit);
  }
}

class _IconPlaceholder extends StatelessWidget {
  const _IconPlaceholder({required this.icon});

  final TfIconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.tf.colors;
    return ColoredBox(
      color: colors.surface,
      child: Center(
        child: TfIcon(
          icon,
          size: TfSizes.iconLg,
          color: colors.textSubtle,
        ),
      ),
    );
  }
}

class _LabeledPlaceholder extends StatelessWidget {
  const _LabeledPlaceholder({required this.path, required this.label});

  final String path;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final palette = [
      colors.brandPurple,
      colors.primary,
      colors.deep,
      colors.accent,
    ];
    final background = palette[fnv1a32(path) % palette.length];

    return ColoredBox(
      color: background,
      child: Center(
        child: Padding(
          padding: TfInsets.all12,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tf.text.label.copyWith(color: colors.onBrand),
          ),
        ),
      ),
    );
  }
}

class _NetworkImageBody extends StatelessWidget {
  const _NetworkImageBody({required this.url, required this.fit});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final duration = tf.duration(TfMotion.fast);

    return Image.network(
      url,
      fit: fit,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        if (frame == null) {
          return ColoredBox(color: context.tf.colors.surface);
        }
        if (duration == Duration.zero) return child;
        return _FadeInImage(duration: duration, child: child);
      },
      errorBuilder: (_, _, _) => const _IconPlaceholder(icon: TfIcons.error),
    );
  }
}

class _FadeInImage extends StatefulWidget {
  const _FadeInImage({required this.duration, required this.child});

  final Duration duration;
  final Widget child;

  @override
  State<_FadeInImage> createState() => _FadeInImageState();
}

class _FadeInImageState extends State<_FadeInImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();

  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: TfMotion.standard,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _opacity,
    child: widget.child,
  );
}
