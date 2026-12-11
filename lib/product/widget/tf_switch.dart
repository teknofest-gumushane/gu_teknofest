import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Satırın tamamı ve klavye ile değiştirilebilen etiketli anahtar.
class TfSwitch extends StatefulWidget {
  const TfSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? description;

  @override
  State<TfSwitch> createState() => _TfSwitchState();
}

class _TfSwitchState extends State<TfSwitch> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;
  bool _hovered = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _toggle() {
    widget.onChanged?.call(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final enabled = widget.onChanged != null;
    final textColor = enabled ? colors.text : colors.textSubtle;
    return Semantics(
      container: true,
      toggled: widget.value,
      enabled: enabled,
      label: widget.label,
      child: FocusableActionDetector(
        key: const ValueKey('tfSwitchFocus'),
        focusNode: _focusNode,
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _toggle();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              _toggle();
              return null;
            },
          ),
        },
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = enabled),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? _toggle : null,
            child: AnimatedContainer(
              duration: tf.duration(TfMotion.fast),
              padding: const EdgeInsets.all(TfSpacing.s8),
              decoration: BoxDecoration(
                color: _hovered && enabled ? colors.surface : null,
                borderRadius: TfRadius.mdAll,
                border: _focused
                    ? Border.all(color: colors.deep, width: TfSizes.focusRing)
                    : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Etiket dıştaki Semantics'te; ekran okuyucu iki kez
                        // okumasın.
                        ExcludeSemantics(
                          child: Text(
                            widget.label,
                            style: tf.text.body.copyWith(color: textColor),
                          ),
                        ),
                        if (widget.description case final value?) ...[
                          TfGap.h4,
                          Text(
                            value,
                            style: tf.text.bodySmall.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ExcludeSemantics(
                    child: ExcludeFocus(
                      child: Material(
                        type: MaterialType.transparency,
                        child: Switch(
                          value: widget.value,
                          onChanged: widget.onChanged,
                          activeTrackColor: colors.primary,
                          inactiveTrackColor: colors.border,
                          trackOutlineColor: WidgetStatePropertyAll(
                            colors.border,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
