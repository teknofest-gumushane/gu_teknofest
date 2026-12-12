import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:tf_data/tf_data.dart';

/// Etkinlik görsel penceresinde görselin üstünde duran bilgi alanı:
/// tarih · konum ve isteğe bağlı açıklama.
///
/// Etkinlik adı burada yazılmaz; pencerenin başlığı olarak gösterilir.
class EventViewerHeader extends StatelessWidget {
  /// Üst bilgi alanını oluşturur.
  const EventViewerHeader({required this.event, super.key});

  /// Bilgisi gösterilecek etkinlik.
  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final date = event.eventTime.trLongDate;
    final location = event.location.trim();
    final description = event.description.trim();
    final meta = location.isEmpty
        ? date
        : l10n.eventsViewerMeta(date, location);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          meta,
          // Açık pencere zemininde küçük metin kırmızı değil deep (kontrast).
          style: tf.text.caption.copyWith(color: colors.deep),
        ),
        if (description.isNotEmpty) ...[
          TfGap.h8,
          Text(
            description,
            style: tf.text.body.copyWith(color: colors.textMuted),
          ),
        ],
      ],
    );
  }
}
