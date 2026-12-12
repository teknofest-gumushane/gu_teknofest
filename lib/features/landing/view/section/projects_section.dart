import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/projects_state.dart';
import 'package:gu_teknofest/features/landing/provider/projects_view_model.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/project_card.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dashed.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_horizon_glow.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_responsive_grid.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:material_ui/material_ui.dart';

/// Projeler bölümü (koyu bant, "02 ── PROJELER"): başlığın sağında (mobilde
/// altında) Türkçe duyarlı arama kutusu, altında etiket filtre çipleri ve
/// en az [TfSizes.projectCardMinWidth] genişlikte kartlardan oluşan ızgara
/// (`docs/analiz.md` §1 "Projeler").
///
/// Sağ üstte mavi ışık lekesi, solda büyük yörünge halkası süsler; arkadaki
/// seyrek yıldızlar yalnız sakin göz kırpar (D-52; halka ve ışık durağan,
/// bant ekrandan çıkınca durur; hareket azaltma açıkken yıldızlar çizilmez).
class ProjectsSection extends ConsumerStatefulWidget {
  /// Projeler bölümünü oluşturur.
  const ProjectsSection({super.key});

  /// Eşleşme yokken görünen kutunun anahtarı (test).
  static const Key noMatchKey = ValueKey('projects-no-match');

  /// Arama kutusunun anahtarı (test).
  static const Key searchFieldKey = ValueKey('projects-search-field');

  @override
  ConsumerState<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends ConsumerState<ProjectsSection> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(
      Future.microtask(() async {
        if (!mounted) return;
        await ref.read(projectsViewModelProvider.notifier).fetch();
      }),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    ref.read(projectsViewModelProvider.notifier).clearFilters();
  }

  bool _hasContent(ProjectsState state) =>
      !state.isError && !state.isFetching && state.projects.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(projectsViewModelProvider);
    final notifier = ref.read(projectsViewModelProvider.notifier);
    return TfSectionFrame(
      eyebrow: l10n.projectsEyebrow,
      title: l10n.projectsTitle,
      tone: TfSectionTone.dark,
      number: LandingSectionId.projects.number,
      // Koyu bantta seyrek yıldızlar yalnız sakin göz kırpar (D-52). Bantta
      // önceden yıldız yoktu: hareket azaltma açıkken çizilmez, görüntü
      // bugünküyle aynı kalır.
      pattern: TfSectionPattern.starsSparse,
      patternSeed: LandingSectionId.projects.index,
      motion: TfSpaceMotion.twinkle,
      patternMotionOnly: true,
      trailing: _hasContent(state)
          ? _ProjectSearchField(
              key: ProjectsSection.searchFieldKey,
              controller: _searchController,
              onChanged: notifier.setQuery,
              onClear: () => notifier.setQuery(''),
            )
          : null,
      backdrop: [
        TfDecor.projectsGlow.positioned(const TfGlowSpot()),
        TfDecor.projectsRing.positioned(TfOrbitRings.ring()),
      ],
      child: _buildBody(context, l10n, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    ProjectsState state,
  ) {
    if (state.isError) {
      return TfErrorState(
        message: l10n.projectsErrorMessage,
        onBrand: true,
        onRetry: () => ref.read(projectsViewModelProvider.notifier).fetch(),
      );
    }
    if (state.isFetching) {
      return const TfLoadingState(onBrand: true);
    }
    if (state.projects.isEmpty) {
      return TfEmptyState(title: l10n.projectsEmptyTitle, onBrand: true);
    }

    final notifier = ref.read(projectsViewModelProvider.notifier);
    final visible = state.visibleProjects;
    // Numara projenin tüm listedeki sırasıdır; süzünce değişmez.
    final numbers = {
      for (var i = 0; i < state.projects.length; i++) state.projects[i].id: i,
    };

    final chips = Wrap(
      spacing: TfSpacing.s8,
      runSpacing: TfSpacing.s8,
      children: [
        TfTag(
          label: l10n.projectsFilterAll,
          tone: TfTagTone.band,
          selected: state.selectedTag == null,
          onSelected: () => notifier.selectTag(null),
        ),
        for (final tag in state.tags)
          TfTag(
            label: tag,
            tone: TfTagTone.band,
            selected: state.selectedTag == tag,
            onSelected: () => notifier.selectTag(tag),
          ),
      ],
    );

    final content = visible.isEmpty
        ? _ProjectsNoMatch(
            title: l10n.projectsNoMatchTitle,
            actionLabel: l10n.projectsClearFilters,
            onAction: _clearFilters,
          )
        : LayoutBuilder(
            builder: (context, constraints) {
              final columns = _columnsFor(constraints.maxWidth);
              return TfResponsiveGrid(
                mobileColumns: columns,
                tabletColumns: columns,
                desktopColumns: columns,
                children: [
                  for (final project in visible)
                    ProjectCard(
                      key: ValueKey(project.id),
                      project: project,
                      number: (numbers[project.id] ?? 0) + 1,
                    ),
                ],
              );
            },
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        chips,
        const SizedBox(height: TfSpacing.s28),
        content,
      ],
    );
  }

  /// CSS `repeat(auto-fill, minmax(min(100%, 300px), 1fr))` karşılığı: en az
  /// [TfSizes.projectCardMinWidth] genişlikte sığan sütun sayısı.
  static int _columnsFor(double width) {
    if (!width.isFinite || width <= TfSizes.projectCardMinWidth) return 1;
    const gap = TfSpacing.s24;
    final count = ((width + gap) / (TfSizes.projectCardMinWidth + gap)).floor();
    return count < 1 ? 1 : count;
  }
}

/// Koyu banttaki hap biçimli arama kutusu: solda arama ikonu, metin varken
/// sağda temizle butonu. Üzerine gelince çerçeve belirginleşir; odakta beyaz
/// çerçeve ve mavi halka. Etiket görünmez ama ekran okuyucuya bildirilir.
class _ProjectSearchField extends ConsumerStatefulWidget {
  const _ProjectSearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  ConsumerState<_ProjectSearchField> createState() =>
      _ProjectSearchFieldState();
}

class _ProjectSearchFieldState extends ConsumerState<_ProjectSearchField> {
  final FocusNode _focusNode = FocusNode();
  bool _hovered = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    if (_focused == _focusNode.hasFocus) return;
    setState(() => _focused = _focusNode.hasFocus);
  }

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  void _handleClear() {
    widget.controller.clear();
    widget.onClear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final borderColor = _focused
        ? colors.onBrand
        : _hovered
        ? colors.bandLineHover
        : colors.bandLineStrong;

    return MouseRegion(
      cursor: SystemMouseCursors.text,
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: AnimatedContainer(
        duration: tf.duration(TfMotion.fast),
        curve: TfMotion.standard,
        height: TfSizes.searchFieldHeight,
        decoration: BoxDecoration(
          color: colors.bandFill,
          borderRadius: TfRadius.pillAll,
          border: Border.all(color: borderColor),
          boxShadow: _focused
              ? TfShadows.halo(colors.primaryLineStrong)
              : const <BoxShadow>[],
        ),
        child: Row(
          children: [
            const SizedBox(width: TfSpacing.s16),
            TfIcon(TfIcons.search, color: colors.onBrandSubtle),
            const SizedBox(width: TfSpacing.s10),
            Expanded(
              child: Semantics(
                label: l10n.projectsSearchLabel,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  onChanged: widget.onChanged,
                  textInputAction: TextInputAction.search,
                  textAlignVertical: TextAlignVertical.center,
                  cursorColor: colors.onBrand,
                  style: tf.text.bodyMedium.copyWith(color: colors.onBrand),
                  decoration: InputDecoration.collapsed(
                    hintText: l10n.projectsSearchHint,
                    hintStyle: tf.text.bodyMedium.copyWith(
                      color: colors.onBrandSubtle,
                    ),
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: widget.controller,
              builder: (context, value, _) => value.text.isEmpty
                  ? const SizedBox(width: TfSpacing.s16)
                  : Padding(
                      padding: const EdgeInsets.only(right: TfSpacing.s2),
                      child: TfIconButton(
                        icon: TfIcons.close,
                        label: l10n.commonClear,
                        onBrand: true,
                        onPressed: _handleClear,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Arama ve filtreye uyan proje yokken görünen kesikli çerçeveli kutu:
/// ortada mesaj ve "Filtreleri temizle" hayalet butonu.
class _ProjectsNoMatch extends StatelessWidget {
  const _ProjectsNoMatch({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  static const EdgeInsets _padding = EdgeInsets.symmetric(
    vertical: TfSpacing.s48,
    horizontal: TfSpacing.s16,
  );

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return TfDashedBorder(
      key: ProjectsSection.noMatchKey,
      color: colors.bandLineStrong,
      radius: TfRadius.card,
      child: Padding(
        padding: _padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: tf.text.titleSmall.copyWith(color: colors.onBrand),
              ),
            ),
            TfGap.h20,
            TfButton(
              label: actionLabel,
              onPressed: onAction,
              variant: TfButtonVariant.ghost,
              size: TfButtonSize.large,
            ),
          ],
        ),
      ),
    );
  }
}
