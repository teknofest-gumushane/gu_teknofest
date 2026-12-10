import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';

/// Admin üye ekleme/düzenleme yer tutucu sayfası (#68).
class AdminMemberFormView extends ConsumerStatefulWidget {
  /// Form sayfasını oluşturur; [id] `null` ise ekleme, doluysa düzenleme.
  const AdminMemberFormView({this.id, super.key});

  /// Düzenlenen üyenin kimliği; eklemede `null`.
  final String? id;

  @override
  ConsumerState<AdminMemberFormView> createState() =>
      _AdminMemberFormViewState();
}

class _AdminMemberFormViewState extends ConsumerState<AdminMemberFormView> {
  @override
  Widget build(BuildContext context) => AdminPageFrame(
    title: context.l10n.adminNavMembers,
    child: const TfComingSoon(),
  );
}
