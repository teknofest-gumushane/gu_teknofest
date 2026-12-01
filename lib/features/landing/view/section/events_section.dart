import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/events_state.dart';
import 'package:gu_teknofest/features/landing/provider/events_view_model.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_tile.dart';
import 'package:gu_teknofest/features/landing/view/widget/event_viewer_header.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_image_viewer.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// Etkinlikler bölümü: yaklaşan ve geçmiş etkinlik listeleri.
///
/// Masaüstünde iki eşit sütun (sağdaki geçmiş liste kendi içinde kaydırılır);
/// daha dar ekranlarda alt alta tam boy açılır (`docs/analiz.md` §1).
class EventsSection extends ConsumerStatefulWidget {
  /// Etkinlikler bölümünü oluşturur.
  const EventsSection({super.key});

  @override
  ConsumerState<EventsSection> createState() => _EventsSectionState();
}

class _EventsSectionState extends ConsumerState<EventsSection> {
  final ScrollController _pastScrollController = ScrollController();
  final ValueNotifier<bool> _pastListFocusHighlight = ValueNotifier<bool>(
    false,
  );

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
  void dispose() {
    _pastScrollController.dispose();
    _pastListFocusHighlight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(eventsViewModelProvider);
    return TfSectionFrame(
      eyebrow: l10n.eventsEyebrow,
      title: l10n.eventsTitle,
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
        onRetry: () => ref.read(eventsViewModelProvider.notifier).fetch(),
      );
    }
    if (!state.hasFetched || state.isFetching) {
      return const TfLoadingState();
    }
    if (state.isEmpty) {
      return TfEmptyState(title: l10n.eventsEmptyTitle);
    }

    final upcoming = _EventListColumn(
      title: l10n.eventsUpcomingTitle,
      emptyMessage: l10n.eventsUpcomingEmpty,
      events: state.upcoming,
    );
    if (context.isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: upcoming),
          TfGap.w24,
          Expanded(
            child: _EventListColumn(
              title: l10n.eventsPastTitle,
              emptyMessage: l10n.eventsPastEmpty,
              events: state.past,
              scrollController: _pastScrollController,
              focusHighlight: _pastListFocusHighlight,
              onViewImages: (event) => _openImages(context, event),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        upcoming,
        TfGap.h32,
        _EventListColumn(
          title: l10n.eventsPastTitle,
          emptyMessage: l10n.eventsPastEmpty,
          events: state.past,
          onViewImages: (event) => _openImages(context, event),
        ),
      ],
    );
  }

  void _openImages(BuildContext context, EventModel event) {
    unawaited(
      showTfImageViewer(
        context: context,
        title: event.name,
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

class _EventListColumn extends StatelessWidget {
  const _EventListColumn({
    required this.title,
    required this.emptyMessage,
    required this.events,
    this.scrollController,
    this.focusHighlight,
    this.onViewImages,
  });

  final String title;
  final String emptyMessage;
  final List<EventModel> events;
  final ScrollController? scrollController;
  final ValueNotifier<bool>? focusHighlight;
  final ValueChanged<EventModel>? onViewImages;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final controller = scrollController;
    final highlight = focusHighlight;

    Widget content;
    if (events.isEmpty) {
      content = Text(
        emptyMessage,
        style: tf.text.body.copyWith(color: colors.textMuted),
      );
    } else {
      final list = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < events.length; i++) ...[
            if (i > 0) TfGap.h16,
            EventTile(
              event: events[i],
              onViewImages: onViewImages == null || events[i].images.isEmpty
                  ? null
                  : () => onViewImages!(events[i]),
            ),
          ],
        ],
      );
      if (controller != null && highlight != null) {
        content = Semantics(
          container: true,
          explicitChildNodes: true,
          label: title,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxHeight: TfSizes.pastEventsMaxHeight,
            ),
            child: ValueListenableBuilder<bool>(
              valueListenable: highlight,
              builder: (context, focused, child) => DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: TfRadius.lgAll,
                  border: Border.all(
                    color: focused ? colors.primary : Colors.transparent,
                    width: TfSizes.focusRing,
                  ),
                ),
                child: child,
              ),
              child: Padding(
                padding: const EdgeInsets.all(TfSizes.focusRing),
                child: Scrollbar(
                  controller: controller,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: controller,
                    primary: false,
                    padding: const EdgeInsets.fromLTRB(
                      TfSpacing.s4,
                      TfSpacing.s4,
                      TfSpacing.s12,
                      TfSpacing.s4,
                    ),
                    child: FocusableActionDetector(
                      onShowFocusHighlight: (focused) =>
                          highlight.value = focused,
                      child: list,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      } else {
        content = list;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: tf.text.title.copyWith(color: colors.deep),
          ),
        ),
        TfGap.h16,
        content,
      ],
    );
  }
}
