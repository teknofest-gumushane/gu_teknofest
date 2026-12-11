import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';

/// Admin ayarlar yer tutucu ekranı (`/admin/settings`, #71).
class AdminSettingsView extends StatelessWidget {
  /// Yer tutucu ekranı oluşturur.
  const AdminSettingsView({super.key});

  @override
  Widget build(BuildContext context) => AdminPageFrame(
    title: context.l10n.adminNavSettings,
    child: const TfComingSoon(),
  );
}
