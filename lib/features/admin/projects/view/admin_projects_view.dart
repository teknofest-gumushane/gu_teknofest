import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';

/// Admin projeler listesi yer tutucu ekranı (`/admin/projects`, #69).
class AdminProjectsView extends StatelessWidget {
  /// Yer tutucu ekranı oluşturur.
  const AdminProjectsView({super.key});

  @override
  Widget build(BuildContext context) => AdminPageFrame(
    title: context.l10n.adminNavProjects,
    child: const TfComingSoon(),
  );
}
