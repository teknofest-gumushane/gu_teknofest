import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_members_view_model.dart';
import 'package:gu_teknofest/features/admin/members/view/admin_members_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_confirm_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:tf_data/tf_data.dart';

/// [AdminMembersView] mantığı: açılışta okuma, gezinme, silme ve geri alma.
mixin AdminMembersViewMixin on ConsumerState<AdminMembersView> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        if (mounted) {
          await ref.read(adminMembersViewModelProvider.notifier).fetch();
        }
      }),
    );
  }

  /// Yeni üye sayfasına gider.
  void openCreate() => const AdminMemberCreateRoute().go(context);

  /// [id] kimlikli üyenin düzenleme sayfasına gider.
  void openEdit(String id) => AdminMemberEditRoute(id: id).go(context);

  /// Listeyi yeniden okur.
  Future<void> onRetry() =>
      ref.read(adminMembersViewModelProvider.notifier).fetch();

  /// "Silinenleri göster" anahtarı değişince diğer listeyi okur.
  Future<void> onShowDeletedChanged({required bool value}) =>
      ref.read(adminMembersViewModelProvider.notifier).setShowDeleted(value);

  /// Onay sorusundan sonra [member] kaydını soft delete ile siler.
  Future<void> confirmDelete(MemberModel member) async {
    final l10n = context.l10n;
    final confirmed = await showTfConfirmDialog(
      context: context,
      title: l10n.commonDeleteConfirmTitle(member.name),
      message: l10n.commonDeleteConfirmBody,
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    final result = await ref
        .read(adminMembersViewModelProvider.notifier)
        .softDelete(member.id);
    if (!mounted) return;
    showTfSnackBar(
      context,
      result ? l10n.commonDeletedMessage : l10n.commonActionFailed,
      isError: !result,
    );
  }

  /// Silinmiş [member] kaydını onaysız geri alır.
  Future<void> restore(MemberModel member) async {
    final result = await ref
        .read(adminMembersViewModelProvider.notifier)
        .restore(member.id);
    if (!mounted) return;
    showTfSnackBar(
      context,
      result
          ? context.l10n.commonRestoredMessage
          : context.l10n.commonActionFailed,
      isError: !result,
    );
  }
}
