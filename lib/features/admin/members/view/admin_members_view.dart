import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';

/// Admin üyeler listesi yer tutucu ekranı (`/admin/members`, #68).
class AdminMembersView extends StatelessWidget {
  /// Yer tutucu ekranı oluşturur.
  const AdminMembersView({super.key});

  @override
  Widget build(BuildContext context) => AdminPageFrame(
    title: context.l10n.adminNavMembers,
    child: const TfComingSoon(),
  );
}
