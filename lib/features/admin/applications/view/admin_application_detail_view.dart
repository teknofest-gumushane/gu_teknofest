import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_application_detail_state.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_application_detail_view_model.dart';
import 'package:gu_teknofest/features/admin/applications/view/widget/admin_application_field_row.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:material_ui/material_ui.dart';

/// Admin başvuru ayrıntı sayfası (`/admin/applications/:id`, #72).
///
/// Kişisel verileri yalnızca düz metin olarak gösterir; dışa aktarma, kopyalama
/// veya harici bağlantı içermez.
class AdminApplicationDetailView extends ConsumerStatefulWidget {
  /// Ayrıntı sayfasını oluşturur.
  const AdminApplicationDetailView({required this.id, super.key});

  /// Görüntülenen başvurunun belge kimliği.
  final String id;

  @override
  ConsumerState<AdminApplicationDetailView> createState() =>
      _AdminApplicationDetailViewState();
}

class _AdminApplicationDetailViewState
    extends ConsumerState<AdminApplicationDetailView> {
  @override
  void initState() {
    super.initState();
    _scheduleLoad();
  }

  @override
  void didUpdateWidget(AdminApplicationDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      _scheduleLoad();
    }
  }

  void _scheduleLoad() {
    unawaited(
      Future<void>.microtask(() async {
        if (!mounted) return;
        await ref
            .read(adminApplicationDetailViewModelProvider.notifier)
            .load(widget.id);
      }),
    );
  }

  void _backToList() => const AdminApplicationsRoute().go(context);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminApplicationDetailViewModelProvider);

    return AdminPageFrame(
      title: l10n.adminApplicationDetailTitle,
      child: _buildBody(context, l10n, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    AdminApplicationDetailState state,
  ) {
    if (state.isLoadError) {
      return TfErrorState(
        message: l10n.commonLoadFailed,
        onRetry: () => unawaited(
          ref
              .read(adminApplicationDetailViewModelProvider.notifier)
              .load(widget.id),
        ),
      );
    }
    if (state.isLoading || (state.application == null && !state.isNotFound)) {
      return const TfLoadingState();
    }
    if (state.isNotFound || state.application == null) {
      return TfEmptyState(
        title: l10n.commonRecordNotFound,
        actionLabel: l10n.commonBackToList,
        onAction: _backToList,
      );
    }

    final application = state.application!;
    final colors = context.tf.colors;
    final trimmedAbout = application.about?.trim() ?? '';
    final aboutValue = trimmedAbout.isEmpty
        ? l10n.adminApplicationNoAbout
        : trimmedAbout;
    final kvkkValue = application.kvkkAccepted
        ? l10n.adminApplicationKvkkAccepted(application.kvkkVersion ?? '')
        : l10n.adminApplicationKvkkMissing;

    final rows = <(String, String)>[
      (l10n.joinFormFirstName, application.firstName),
      (l10n.joinFormLastName, application.lastName),
      (l10n.joinFormClassYear, application.classYear),
      (l10n.joinFormDepartment, application.department),
      (l10n.joinFormEmail, application.email),
      (l10n.joinFormPhone, application.phone),
      (l10n.joinFormAbout, aboutValue),
      if (application.createdAt case final createdAt?)
        (
          l10n.adminApplicationSubmittedAt,
          l10n.adminApplicationSubmittedAtValue(
            createdAt.trLongDate,
            createdAt.trTime,
          ),
        ),
      (l10n.adminApplicationKvkk, kvkkValue),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.isDeleted) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: TfTag(label: l10n.commonDeletedBadge),
          ),
          TfGap.h16,
        ],
        TfCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Divider(height: TfSpacing.s24, color: colors.divider),
                AdminApplicationFieldRow(
                  label: rows[i].$1,
                  value: rows[i].$2,
                ),
              ],
            ],
          ),
        ),
        TfGap.h24,
        Align(
          alignment: Alignment.centerLeft,
          child: TfButton(
            variant: TfButtonVariant.secondary,
            icon: TfIcons.arrowBack,
            label: l10n.commonBackToList,
            onPressed: _backToList,
          ),
        ),
      ],
    );
  }
}
