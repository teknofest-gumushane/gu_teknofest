import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/events_state.dart';
import 'package:gu_teknofest/features/landing/provider/events_view_model.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_tile.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_viewer_header.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dot.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_image_viewer.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_reveal.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// Etkinlikler bölümü (deep tonlu, ızgara desenli bant).
///
/// Solda yaklaşan etkinlikler: ilki büyük tarih bloklu öne çıkan kart,
/// sonrakiler sade kart. Sağda geçmiş etkinlikler noktalı dikey zaman
/// çizelgesinde; her kartta küçük görseller ve "n görseli gör" butonu. İlk
/// [EventsState.pastPreviewCount] geçmiş etkinlik gösterilir, kalanı
/// "Tümünü göster" ile açılır. Masaüstünde iki sütun (5 : 7), daha dar
/// ekranlarda alt alta.
class EventsSection extends ConsumerStatefulWidget {
  /// Etkinlikler bölümünü oluşturur.
  const EventsSection({super.key});

  @override
  ConsumerState<EventsSection> createState() => _EventsSectionState();
}

class _EventsSectionState extends ConsumerState<EventsSection> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future.microtask(() async {
        if (!mounted) return;
        await ref.read(eventsViewModelProvider.notifier).fetch();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(eventsViewModelProvider);
    return TfSectionFrame(
      eyebrow: l10n.eventsEyebrow,
      title: l10n.eventsTitle,
      tone: TfSectionTone.deep,
      number: LandingSectionId.events.number,
      pattern: TfSectionPattern.grid,
      child: _buildBody(context, l10n, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    EventsState state,
  ) {
    if (state.isError) {
      return TfErrorState(
        message: l10n.eventsErrorMessage,
        onBrand: true,
        onRetry: () => ref.read(eventsViewModelProvider.notifier).fetch(),
      );
    }
    if (!state.hasFetched || state.isFetching) {
      return const TfLoadingState(onBrand: true);
    }
    if (state.isEmpty) {
      return TfEmptyState(title: l10n.eventsEmptyTitle, onBrand: true);
    }

    final upcoming = TfReveal(
      child: _UpcomingColumn(events: state.upcoming),
    );
    final past = TfReveal(
      child: _PastColumn(
        events: state.visiblePast,
        hasHidden: state.hasHiddenPast,
        onShowAll: () =>
            ref.read(eventsViewModelProvider.notifier).showAllPast(),
        onViewImages: (event, index) => _openImages(context, event, index),
      ),
    );

    if (context.isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: upcoming),
          const SizedBox(width: TfSpacing.s56),
          Expanded(flex: 7, child: past),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [upcoming, TfGap.h48, past],
    );
  }

  void _openImages(BuildContext context, EventModel event, int index) {
    unawaited(
      showTfImageViewer(
        context: context,
        title: event.name,
        initialIndex: index,
        images: [
          for (final image in event.images)
            TfViewerImage(
              path: image.path,
              title: image.title,
              description: image.description,
            ),
        ],
        header: EventViewerHeader(event: event),
      ),
    );
  }
}

/// Sütun alt başlığı: kırmızı halkalı nokta + büyük harfli etiket. Ekran
/// okuyucuya başlık olarak, özgün yazımıyla okunur.
class _EventsSubheading extends StatelessWidget {
  const _EventsSubheading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: TfSpacing.s20),
      child: Row(
        children: [
          TfDot(
            size: TfSizes.pillDot,
            ring: colors.accent,
            ringWidth: TfSizes.accentBarThickness,
          ),
          const SizedBox(width: TfSpacing.s10),
          Flexible(
            child: Semantics(
              header: true,
              label: title,
              excludeSemantics: true,
              child: Text(
                title.trUpper(),
                style: tf.text.eyebrow.copyWith(color: colors.onBrandMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyListMessage extends StatelessWidget {
  const _EmptyListMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    return Text(
      message,
      style: tf.text.body.copyWith(color: tf.colors.onBrandMuted),
    );
  }
}

class _UpcomingColumn extends StatelessWidget {
  const _UpcomingColumn({required this.events});

  final List<EventModel> events;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _EventsSubheading(title: l10n.eventsUpcomingTitle),
        if (events.isEmpty)
          _EmptyListMessage(message: l10n.eventsUpcomingEmpty)
        else
          for (var i = 0; i < events.length; i++) ...[
            if (i > 0) TfGap.h16,
            EventTile(
              event: events[i],
              variant: i == 0
                  ? EventTileVariant.featured
                  : EventTileVariant.compact,
            ),
          ],
      ],
    );
  }
}

class _PastColumn extends StatelessWidget {
  const _PastColumn({
    required this.events,
    required this.hasHidden,
    required this.onShowAll,
    required this.onViewImages,
  });

  final List<EventModel> events;
  final bool hasHidden;
  final VoidCallback onShowAll;
  final void Function(EventModel event, int index) onViewImages;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _EventsSubheading(title: l10n.eventsPastTitle),
        if (events.isEmpty)
          _EmptyListMessage(message: l10n.eventsPastEmpty)
        else
          _PastTimeline(events: events, onViewImages: onViewImages),
        if (hasHidden) ...[
          TfGap.h24,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TfButton(
              variant: TfButtonVariant.ghost,
              label: l10n.eventsPastShowAll,
              onPressed: onShowAll,
            ),
          ),
        ],
      ],
    );
  }
}

/// Noktalı dikey zaman çizelgesi: solda maviden soluk beyaza inen çizgi, her
/// kartın hizasında kırmızı çekirdekli nokta.
class _PastTimeline extends StatelessWidget {
  const _PastTimeline({required this.events, required this.onViewImages});

  final List<EventModel> events;
  final void Function(EventModel event, int index) onViewImages;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PositionedDirectional(
          start: (TfSizes.timelineDot - TfSizes.timelineLine) / 2,
          top: TfSpacing.s10,
          bottom: TfSpacing.s10,
          width: TfSizes.timelineLine,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: TfGradients.timelineLine,
              borderRadius: TfRadius.smAll,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < events.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i == events.length - 1 ? 0 : TfSpacing.s24,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: TfSizes.timelineGutter,
                      ),
                      child: EventTile(
                        event: events[i],
                        onViewImages: events[i].images.isEmpty
                            ? null
                            : (index) => onViewImages(events[i], index),
                      ),
                    ),
                    const PositionedDirectional(
                      start: 0,
                      top: TfSpacing.s22,
                      child: _TimelineDot(),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TimelineDot extends StatelessWidget {
  const _TimelineDot();

  @override
  Widget build(BuildContext context) {
    final colors = context.tf.colors;
    return TfDot(
      size: TfSizes.timelineDot,
      color: colors.bandDeep,
      ring: colors.primary,
      ringWidth: TfSizes.timelineLine,
      halo: colors.primaryHalo,
      coreColor: colors.accent,
      coreSize: TfSizes.timelineDotCore,
    );
  }
}
