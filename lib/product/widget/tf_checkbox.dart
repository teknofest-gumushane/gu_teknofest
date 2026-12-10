import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Etiketli ortak onay kutusu.
///
/// Satırın tamamı tıklanabilir ve dokunma alanı en az [TfSizes.tapTarget]
/// yüksekliğindedir. Klavyede Space (ve Enter) ile değer değişir, odaklanınca
/// çerçeve görünür. [onChanged] `null` ise devre dışı görünür. [errorText]
/// doluysa satırın altında hata rengiyle ve `liveRegion` olarak gösterilir.
class TfCheckbox extends StatelessWidget {
  /// Onay kutusu oluşturur. [onChanged] `null` ise devre dışıdır.
  const TfCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.focusNode,
    super.key,
  });

  /// Onay kutusunun yanındaki metin; uzunsa çok satıra sarar.
  final String label;

  /// İşaretli mi.
  final bool value;

  /// Değer değiştiğinde çağrılır; `null` ise devre dışıdır.
  final ValueChanged<bool>? onChanged;

  /// Doluysa kutu çerçevesi hata rengine döner ve satırın altında gösterilir.
  final String? errorText;

  /// Odak düğümü (klavye gezintisi ve hata durumunda odaklanma için).
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final error = errorText;
    final hasError = error != null && error.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _TfCheckboxRow(
          label: label,
          value: value,
          onChanged: onChanged,
          hasError: hasError,
          focusNode: focusNode,
        ),
        if (hasError) ...[
          TfGap.h4,
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: tf.text.caption.copyWith(color: colors.danger),
            ),
          ),
        ],
      ],
    );
  }
}

class _TfCheckboxRow extends StatefulWidget {
  const _TfCheckboxRow({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.hasError,
    required this.focusNode,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool hasError;
  final FocusNode? focusNode;

  @override
  State<_TfCheckboxRow> createState() => _TfCheckboxRowState();
}

class _TfCheckboxRowState extends State<_TfCheckboxRow> {
  bool _focused = false;
  bool _hovered = false;

  void _toggle() => widget.onChanged?.call(!widget.value);

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final enabled = widget.onChanged != null;

    final boxBorderColor = !enabled
        ? colors.divider
        : widget.hasError
        ? colors.danger
        : _hovered
        ? colors.primary
        : colors.border;

    final focusBorderColor = _focused
        ? (widget.hasError ? colors.danger : colors.deep)
        : Colors.transparent;

    return Semantics(
      container: true,
      enabled: enabled,
      checked: widget.value,
      label: widget.label,
      onTap: enabled ? _toggle : null,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.focusNode,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (focused) => setState(() => _focused = focused),
        onShowHoverHighlight: (hovered) => setState(() => _hovered = hovered),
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
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: enabled ? _toggle : null,
          child: AnimatedContainer(
            duration: tf.duration(TfMotion.fast),
            curve: TfMotion.standard,
            constraints: const BoxConstraints(minHeight: TfSizes.tapTarget),
            padding: const EdgeInsets.symmetric(
              horizontal: TfSpacing.s4,
              vertical: TfSpacing.s8,
            ),
            decoration: BoxDecoration(
              borderRadius: TfRadius.smAll,
              border: Border.all(
                color: focusBorderColor,
                width: TfSizes.focusRing,
              ),
            ),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  ExcludeFocus(
                    child: IgnorePointer(
                      child: Checkbox(
                        value: widget.value,
                        onChanged: enabled ? (_) {} : null,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        checkColor: colors.onBrand,
                        fillColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return enabled ? colors.primary : colors.textSubtle;
                          }
                          return colors.card;
                        }),
                        side: BorderSide(color: boxBorderColor),
                      ),
                    ),
                  ),
                  TfGap.w8,
                  Expanded(
                    child: Text(
                      widget.label,
                      style: tf.text.body.copyWith(
                        color: enabled ? colors.text : colors.textSubtle,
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
