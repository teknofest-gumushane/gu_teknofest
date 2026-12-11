import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/num_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/image/image_upload_error_x.dart';
import 'package:gu_teknofest/product/image/image_upload_state.dart';
import 'package:gu_teknofest/product/image/image_upload_view_model.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// Admin formlarının ortak görsel alanı: önizleme, seçme / değiştirme,
/// isteğe bağlı kaldırma, yükleme ilerlemesi ve hata (D-46).
///
/// Görsel seçilince hemen [owner] klasörüne yüklenir ve yeni yol
/// [onChanged] ile verilir; kayda yazmak formun "Kaydet"idir. "Görseli
/// kaldır" yalnız `onChanged(null)` çağırır, dosya Storage'da kalır.
class TfImageUploadField extends ConsumerStatefulWidget {
  /// Görsel alanını oluşturur.
  const TfImageUploadField({
    required this.owner,
    required this.path,
    required this.label,
    required this.placeholderLabel,
    required this.onChanged,
    this.aspectRatio = TfSizes.galleryAspectRatio,
    this.circular = false,
    this.allowRemove = false,
    this.enabled = true,
    this.pickEnabled = true,
    super.key,
  });

  /// Görselin yükleneceği kayıt.
  final ImageOwner owner;

  /// Şu anki depolama yolu; `null` ise görsel yok.
  final String? path;

  /// Alan etiketi (ekran okuyucu etiketi de budur).
  final String label;

  /// Sahte veri kipindeki renkli kutunun üstünde gösterilecek başlık.
  final String placeholderLabel;

  /// Yeni yol; `null` = kaldır.
  final ValueChanged<String?> onChanged;

  /// Önizlemenin en/boy oranı ([circular] ise yok sayılır).
  final double aspectRatio;

  /// Önizleme [TfSizes.memberAvatar] çaplı daire mi (üye fotoğrafı).
  final bool circular;

  /// "Görseli kaldır" düğmesi gösterilsin mi.
  final bool allowRemove;

  /// `false` ise düğmeler devre dışıdır.
  final bool enabled;

  /// `false` ise yalnız "Görsel seç / değiştir" devre dışıdır; "Görseli
  /// kaldır" [enabled]'a bağlı kalır (üye fotoğrafında açık rıza onayı,
  /// D-47).
  final bool pickEnabled;

  @override
  ConsumerState<TfImageUploadField> createState() => _TfImageUploadFieldState();
}

class _TfImageUploadFieldState extends ConsumerState<TfImageUploadField> {
  Future<void> _pickAndUpload() async {
    final path = await ref
        .read(imageUploadViewModelProvider(widget.owner).notifier)
        .pickAndUpload();
    if (!mounted || path == null) return;
    widget.onChanged(path);
  }

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final state = ref.watch(imageUploadViewModelProvider(widget.owner));
    final path = widget.path;
    final hasImage = path != null && path.trim().isNotEmpty;
    final canAct = widget.enabled && !state.isBusy;
    final error = state.error;

    return Semantics(
      container: true,
      label: widget.label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(widget.label, style: tf.text.label),
          ),
          TfGap.h8,
          _Preview(
            path: hasImage ? path : null,
            label: widget.label,
            placeholderLabel: widget.placeholderLabel,
            aspectRatio: widget.aspectRatio,
            circular: widget.circular,
          ),
          TfGap.h12,
          Wrap(
            spacing: TfSpacing.s8,
            runSpacing: TfSpacing.s8,
            children: [
              TfButton(
                label: hasImage ? l10n.imageUploadChange : l10n.imageUploadPick,
                variant: TfButtonVariant.secondary,
                icon: TfIcons.addPhoto,
                isLoading: state.isUploading,
                onPressed: canAct && widget.pickEnabled ? _pickAndUpload : null,
              ),
              if (widget.allowRemove && hasImage)
                TfButton(
                  label: l10n.imageUploadRemove,
                  variant: TfButtonVariant.secondary,
                  icon: TfIcons.close,
                  onPressed: canAct ? () => widget.onChanged(null) : null,
                ),
            ],
          ),
          if (state.isUploading) ...[
            TfGap.h12,
            _UploadProgress(state: state),
          ],
          if (error != null) ...[
            TfGap.h8,
            Semantics(
              liveRegion: true,
              child: Text(
                error.message(l10n),
                style: tf.text.bodySmall.copyWith(color: colors.danger),
              ),
            ),
          ],
          TfGap.h8,
          Text(
            l10n.imageUploadHint(Limits.imageMaxMegabytes),
            style: tf.text.caption.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.path,
    required this.label,
    required this.placeholderLabel,
    required this.aspectRatio,
    required this.circular,
  });

  final String? path;
  final String label;
  final String placeholderLabel;
  final double aspectRatio;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    final radius = circular ? TfRadius.pillAll : TfRadius.mdAll;
    final ratio = circular ? 1.0 : aspectRatio;
    final current = path;
    final content = current == null
        ? AspectRatio(
            aspectRatio: ratio,
            child: _EmptyPreview(borderRadius: radius),
          )
        : TfNetworkImage(
            path: current,
            placeholderLabel: placeholderLabel,
            aspectRatio: ratio,
            borderRadius: radius,
            semanticLabel: label,
          );

    if (circular) {
      return SizedBox.square(dimension: TfSizes.memberAvatar, child: content);
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: TfSizes.stateMaxWidth),
      child: content,
    );
  }
}

class _EmptyPreview extends StatelessWidget {
  const _EmptyPreview({required this.borderRadius});

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: borderRadius,
        border: Border.all(color: colors.border),
      ),
      child: Padding(
        padding: TfInsets.all8,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TfIcon(
                TfIcons.imagePlaceholder,
                size: TfSizes.iconLg,
                color: colors.textSubtle,
              ),
              TfGap.h4,
              Flexible(
                child: Text(
                  context.l10n.imageUploadEmpty,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tf.text.caption.copyWith(color: colors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadProgress extends StatelessWidget {
  const _UploadProgress({required this.state});

  final ImageUploadState state;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: TfSizes.stateMaxWidth),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: state.progress,
                color: colors.primary,
                backgroundColor: colors.surface,
              ),
            ),
            TfGap.h4,
            Text(
              context.l10n.imageUploadProgress(state.progress.trPercent),
              style: tf.text.caption.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
