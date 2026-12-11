import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';

/// Admin etkinlik ekleme/düzenleme yer tutucu sayfası (#67).
class AdminEventFormView extends ConsumerStatefulWidget {
  /// Form sayfasını oluşturur; [id] `null` ise ekleme, doluysa düzenleme.
  const AdminEventFormView({this.id, super.key});

  /// Düzenlenen etkinliğin kimliği; eklemede `null`.
  final String? id;

  @override
  ConsumerState<AdminEventFormView> createState() => _AdminEventFormViewState();
}

class _AdminEventFormViewState extends ConsumerState<AdminEventFormView> {
  @override
  Widget build(BuildContext context) => AdminPageFrame(
    title: context.l10n.adminNavEvents,
    child: const TfComingSoon(),
  );
}
