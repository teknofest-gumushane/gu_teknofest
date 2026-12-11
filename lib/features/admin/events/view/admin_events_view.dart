import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';

/// Admin etkinlikler listesi yer tutucu ekranı (`/admin/events`, #67).
class AdminEventsView extends StatelessWidget {
  /// Yer tutucu ekranı oluşturur.
  const AdminEventsView({super.key});

  @override
  Widget build(BuildContext context) => AdminPageFrame(
    title: context.l10n.adminNavEvents,
    child: const TfComingSoon(),
  );
}
