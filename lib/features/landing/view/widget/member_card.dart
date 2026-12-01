import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:tf_data/tf_data.dart';

/// Ekibimiz bölümündeki üye kartı: daire avatar (fotoğraf ya da baş harfler),
/// ad, ünvan ve isteğe bağlı açıklama.
class MemberCard extends StatelessWidget {
  /// Üye kartını oluşturur.
  const MemberCard({required this.member, super.key});

  /// Gösterilecek üye.
  final MemberModel member;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final description = member.description?.trim();

    return Semantics(
      label: l10n.teamMemberSemantics(member.name, member.title),
      child: TfCard(
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MemberAvatar(member: member),
              TfGap.h16,
              Text(
                member.name,
                textAlign: TextAlign.center,
                style: tf.text.title.copyWith(color: colors.deep),
              ),
              TfGap.h4,
              Text(
                member.title,
                textAlign: TextAlign.center,
                style: tf.text.bodySmall.copyWith(color: colors.primary),
              ),
              if (description != null && description.isNotEmpty) ...[
                TfGap.h8,
                Text(
                  description,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: tf.text.bodySmall.copyWith(color: colors.textMuted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({required this.member});

  final MemberModel member;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final imagePath = member.imagePath?.trim();
    final hasImage = imagePath != null && imagePath.isNotEmpty;

    return SizedBox.square(
      dimension: TfSizes.memberAvatar,
      child: ClipOval(
        child: hasImage
            ? TfNetworkImage(
                path: imagePath,
                placeholderLabel: member.name.initials,
                aspectRatio: 1,
              )
            : ColoredBox(
                color: colors.primary,
                child: Center(
                  child: Text(
                    member.name.initials,
                    style: tf.text.title.copyWith(color: colors.onBrand),
                  ),
                ),
              ),
      ),
    );
  }
}
