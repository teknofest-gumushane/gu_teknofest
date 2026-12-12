import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:tf_data/tf_data.dart';

/// Ekibimiz bölümündeki profil kartı (uzay görünümü, #123).
///
/// Beyaz kartın üstünde yıldızlı koyu gradyan şerit, şeride taşan daire
/// avatar (fotoğraf ya da baş harfler) ve çevresinde kesikli yörünge halkası;
/// altında ad, ünvan ve isteğe bağlı açıklama. Kart tıklanamaz; fareyle
/// üzerine gelince [TfSizes.cardLift] kadar yükselir, çerçevesi koyulaşır ve
/// gölge alır (hareket azaltılmışsa anında).
class MemberCard extends ConsumerStatefulWidget {
  /// Üye kartını oluşturur.
  const MemberCard({required this.member, super.key});

  /// Gösterilecek üye.
  final MemberModel member;

  @override
  ConsumerState<MemberCard> createState() => _MemberCardState();
}

class _MemberCardState extends ConsumerState<MemberCard> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final member = widget.member;
    final description = member.description?.trim();

    return Semantics(
      container: true,
      label: l10n.teamMemberSemantics(member.name, member.title),
      child: MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: AnimatedContainer(
          key: const ValueKey('member-card-surface'),
          duration: tf.duration(TfMotion.base),
          curve: TfMotion.standard,
          transform: Matrix4.translationValues(
            0,
            _hovered ? -TfSizes.cardLift : 0,
            0,
          ),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: TfRadius.cardAll,
            border: Border.all(
              color: _hovered ? colors.borderLightHover : colors.borderLight,
            ),
            boxShadow: _hovered ? TfShadows.memberCardHover : const [],
          ),
          child: ClipRRect(
            borderRadius: TfRadius.cardInnerAll,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  right: 0,
                  height: TfSizes.memberBandHeight,
                  child: DecoratedBox(
                    key: const ValueKey('member-card-band'),
                    decoration: BoxDecoration(
                      gradient: TfGradients.memberBand,
                    ),
                    child: TfStarField(
                      density: TfStarDensity.band,
                      seed: member.name.length,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    TfSpacing.s20,
                    TfSpacing.s28,
                    TfSpacing.s20,
                    TfSpacing.s24,
                  ),
                  child: ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: TfSpacing.s8),
                          child: Center(child: _MemberAvatar(member: member)),
                        ),
                        TfGap.h20,
                        Text(
                          member.name,
                          textAlign: TextAlign.center,
                          style: tf.text.titleSmall.copyWith(
                            color: colors.deep,
                          ),
                        ),
                        TfGap.h4,
                        Text(
                          member.title,
                          textAlign: TextAlign.center,
                          style: tf.text.label.copyWith(color: colors.primary),
                        ),
                        if (description != null && description.isNotEmpty) ...[
                          TfGap.h8,
                          Text(
                            description,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: tf.text.bodySmall.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Beyaz kenarlıklı daire avatar ve çevresindeki kesikli yörünge halkası.
class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({required this.member});

  final MemberModel member;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final imagePath = member.imagePath?.trim();
    final hasImage = imagePath != null && imagePath.isNotEmpty;
    final initials = member.name.initials;

    return SizedBox.square(
      dimension: TfSizes.avatar,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            key: const ValueKey('member-card-orbit'),
            left: -TfSizes.avatarOrbitInset,
            top: -TfSizes.avatarOrbitInset,
            right: -TfSizes.avatarOrbitInset,
            bottom: -TfSizes.avatarOrbitInset,
            child: TfOrbitRings.ring(dashed: true, onLight: true),
          ),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: TfGradients.stepIcon,
              border: Border.all(
                color: colors.card,
                width: TfSizes.avatarBorder,
              ),
              boxShadow: TfShadows.avatar,
            ),
            child: ClipOval(
              child: hasImage
                  ? TfNetworkImage(
                      path: imagePath,
                      placeholderLabel: initials,
                      aspectRatio: 1,
                    )
                  : Center(
                      child: Text(
                        initials,
                        style: tf.text.avatarInitials.copyWith(
                          color: colors.onBrand,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
