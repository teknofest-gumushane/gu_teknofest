import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:tf_data/tf_data.dart';

/// Etkinlikler bölümündeki tek etkinlik kartı: tarih, ad, bilgi satırı,
/// isteğe bağlı açıklama ve geçmiş etkinlik görselleri butonu.
class EventTile extends StatelessWidget {
  /// Etkinlik kartı oluşturur. [onViewImages] verilmezse görsel butonu
  /// çizilmez.
  const EventTile({required this.event, this.onViewImages, super.key});

  /// Gösterilecek etkinlik.
  final EventModel event;

  /// Verilirse kartın altında görsel penceresini açan buton gösterilir.
  final VoidCallback? onViewImages;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final description = event.description.trim();
    return TfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            event.eventTime.trLongDate,
            style: tf.text.caption.copyWith(color: colors.accent),
          ),
          TfGap.h4,
          Text(
            event.name,
            style: tf.text.title.copyWith(color: colors.deep),
          ),
          TfGap.h8,
          Text(
            _metaText(l10n),
            style: tf.text.bodySmall.copyWith(color: colors.textMuted),
          ),
          if (description.isNotEmpty) ...[
            TfGap.h8,
            Text(
              description,
              style: tf.text.body.copyWith(color: colors.text),
            ),
          ],
          if (onViewImages case final openImages?) ...[
            TfGap.h16,
            TfButton(
              variant: TfButtonVariant.secondary,
              icon: TfIcons.imagePlaceholder,
              label: l10n.eventsViewImages(event.images.length),
              onPressed: openImages,
            ),
          ],
        ],
      ),
    );
  }

  String _metaText(AppLocalizations l10n) {
    final time = event.eventTime.trTime;
    final location = event.location.trim();
    final place = event.place.trim();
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
