import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/projects_state.dart';
import 'package:gu_teknofest/features/landing/provider/projects_view_model.dart';
import 'package:gu_teknofest/features/landing/view/widget/project_card.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_responsive_grid.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Projeler bölümü: etiket filtre çipleri, Türkçe duyarlı arama ve 1 / 2 / 3
/// sütunlu proje kart ızgarası (`docs/analiz.md` §1 "Projeler").
class ProjectsSection extends ConsumerStatefulWidget {
  /// Projeler bölümünü oluşturur.
  const ProjectsSection({super.key});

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(projectsViewModelProvider);
    return TfSectionFrame(
      eyebrow: l10n.projectsEyebrow,
      title: l10n.projectsTitle,
      alternate: true,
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
        onRetry: () => ref.read(projectsViewModelProvider.notifier).fetch(),
      );
    }
    if (state.isFetching) {
      return const TfLoadingState();
    }
    if (state.projects.isEmpty) {
      return TfEmptyState(title: l10n.projectsEmptyTitle);
    }

    final notifier = ref.read(projectsViewModelProvider.notifier);
    final visible = state.visibleProjects;

    final chips = Wrap(
      spacing: TfSpacing.s8,
      runSpacing: TfSpacing.s8,
      children: [
        TfTag(
          label: l10n.projectsFilterAll,
          selected: state.selectedTag == null,
          onSelected: () => notifier.selectTag(null),
        ),
        for (final tag in state.tags)
          TfTag(
            label: tag,
            selected: state.selectedTag == tag,
            onSelected: () => notifier.selectTag(tag),
          ),
      ],
    );

    final searchField = TfTextField(
      label: l10n.projectsSearchLabel,
      hideLabel: true,
      hint: l10n.projectsSearchHint,
      controller: _searchController,
      prefixIcon: TfIcons.search,
      textInputAction: TextInputAction.search,
      onChanged: notifier.setQuery,
      onClear: () => notifier.setQuery(''),
    );

    final controls = context.isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: chips),
              TfGap.w24,
              Expanded(child: searchField),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [chips, TfGap.h16, searchField],
          );

    final Widget content = visible.isEmpty
        ? TfEmptyState(
            title: l10n.projectsNoMatchTitle,
            actionLabel: l10n.projectsClearFilters,
            onAction: _clearFilters,
          )
        : TfResponsiveGrid(
            children: [
              for (final project in visible) ProjectCard(project: project),
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [controls, TfGap.h24, content],
    );
  }
}
