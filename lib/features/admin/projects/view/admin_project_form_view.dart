import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';

/// Admin proje ekleme/düzenleme yer tutucu sayfası (#69).
class AdminProjectFormView extends ConsumerStatefulWidget {
  /// Form sayfasını oluşturur; [id] `null` ise ekleme, doluysa düzenleme.
  const AdminProjectFormView({this.id, super.key});

  /// Düzenlenen projenin kimliği; eklemede `null`.
  final String? id;

  @override
  ConsumerState<AdminProjectFormView> createState() =>
      _AdminProjectFormViewState();
}

class _AdminProjectFormViewState extends ConsumerState<AdminProjectFormView> {
  @override
  Widget build(BuildContext context) => AdminPageFrame(
    title: context.l10n.adminNavProjects,
    child: const TfComingSoon(),
  );
}
