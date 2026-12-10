import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';

/// Admin galeri öğesi düzenleme yer tutucu sayfası (#70).
class AdminGalleryItemFormView extends ConsumerStatefulWidget {
  /// Form sayfasını oluşturur.
  const AdminGalleryItemFormView({required this.id, super.key});

  /// Düzenlenen galeri öğesinin kimliği.
  final String id;

  @override
  ConsumerState<AdminGalleryItemFormView> createState() =>
      _AdminGalleryItemFormViewState();
}

class _AdminGalleryItemFormViewState
    extends ConsumerState<AdminGalleryItemFormView> {
  @override
  Widget build(BuildContext context) => AdminPageFrame(
    title: context.l10n.adminNavGallery,
    child: const TfComingSoon(),
  );
}
