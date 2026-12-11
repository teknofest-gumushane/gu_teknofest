import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';

/// Admin başvuru ayrıntı yer tutucu sayfası (`/admin/applications/:id`, #72).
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
  Widget build(BuildContext context) => AdminPageFrame(
    title: context.l10n.adminNavApplications,
    child: const TfComingSoon(),
  );
}
