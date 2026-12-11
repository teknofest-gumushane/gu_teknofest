import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/num_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:gu_teknofest/product/image/image_upload_error_x.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// Toplu görsel yüklemenin satır satır ilerleme listesi (galeri ve etkinlik
/// toplu yüklemeleri).
///
/// Her satırda dosya adı ve durum (sırada, yükleniyor, yüklendi, hata)
/// gösterilir; liste ekran okuyucuya canlı bölge olarak bildirilir.
/// [onClose] verilirse sağ üstte kapatma düğmesi çıkar.
class TfImageBatchProgress extends StatelessWidget {
  /// İlerleme listesini oluşturur.
  const TfImageBatchProgress({required this.entries, this.onClose, super.key});

  /// Satırlar, seçim sırasıyla.
  final List<ImageBatchEntry> entries;

  /// Verilirse kapatma düğmesine basılınca çalışır.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final close = onClose;
    final list = Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, entry) in entries.indexed) ...[
            if (index > 0) TfGap.h8,
            _EntryRow(entry: entry),
          ],
        ],
      ),
    );
    if (close == null) return list;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: list),
        TfGap.w8,
        TfIconButton(
          icon: TfIcons.close,
          label: context.l10n.commonClose,
          onPressed: close,
        ),
      ],
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final ImageBatchEntry entry;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final isUploading = entry.status == ImageBatchStatus.uploading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                entry.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tf.text.bodySmall.copyWith(color: tf.colors.text),
              ),
            ),
            TfGap.w8,
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: _EntryStatus(entry: entry),
              ),
            ),
          ],
        ),
        if (isUploading) ...[
          TfGap.h4,
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: entry.progress,
              color: tf.colors.primary,
              backgroundColor: tf.colors.surface,
            ),
          ),
        ],
      ],
    );
  }
}

class _EntryStatus extends StatelessWidget {
  const _EntryStatus({required this.entry});

  final ImageBatchEntry entry;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final caption = tf.text.caption;
    return switch (entry.status) {
      ImageBatchStatus.pending => Text(
        l10n.imageBatchPending,
        textAlign: TextAlign.end,
        style: caption.copyWith(color: colors.textMuted),
      ),
      ImageBatchStatus.uploading => Text(
        l10n.imageUploadProgress(entry.progress.trPercent),
        textAlign: TextAlign.end,
        style: caption.copyWith(color: colors.textMuted),
      ),
      ImageBatchStatus.done => _IconText(
        icon: TfIcons.check,
        text: l10n.imageBatchDone,
        color: colors.success,
      ),
      ImageBatchStatus.failed => _IconText(
        icon: TfIcons.error,
        text: (entry.error ?? ImageUploadError.failed).message(l10n),
        color: colors.danger,
      ),
    };
  }
}

class _IconText extends StatelessWidget {
  const _IconText({
    required this.icon,
    required this.text,
    required this.color,
  });

  final TfIconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TfIcon(icon, size: TfSizes.iconSm, color: color),
      TfGap.w4,
      Flexible(
        child: Text(
          text,
          style: context.tf.text.caption.copyWith(color: color),
        ),
      ),
    ],
  );
}
