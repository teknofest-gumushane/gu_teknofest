import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// Etiketli, ipuçlu, hata gösterebilen tek ve çok satırlı ortak metin alanı.
///
/// [hideLabel] `true` verilirse etiket görsel olarak gizlenir ama ekran
/// okuyucuya yine bildirilir (ör. arama kutusu). [controller] ve [onClear]
/// birlikte verildiğinde, alanda metin varken sağda temizle butonu görünür.
class TfTextField extends StatefulWidget {
  /// Ortak metin alanı oluşturur.
  const TfTextField({
    required this.label,
    this.hideLabel = false,
    this.controller,
    this.focusNode,
    this.hint,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.enabled = true,
    this.prefixIcon,
    this.onClear,
    this.obscureText = false,
    this.suffixAction,
    super.key,
  }) : assert(
         !obscureText || maxLines == 1,
         'obscureText açıkken maxLines 1 olmalı.',
       ),
       assert(
         onClear == null || suffixAction == null,
         'onClear ve suffixAction birlikte verilemez.',
       );

  /// Alanın etiketi; hem üstte hem ekran okuyucuda kullanılır.
  final String label;

  /// `true` ise etiket görsel olarak çizilmez; ekran okuyucu etiketi korunur.
  final bool hideLabel;

  /// Metin denetleyicisi.
  final TextEditingController? controller;

  /// Odak düğümü.
  final FocusNode? focusNode;

  /// Boşken görünen ipucu metni.
  final String? hint;

  /// Doluysa kenarlık hata rengine döner ve alanın altında gösterilir.
  final String? errorText;

  /// Metin değiştiğinde çağrılır.
  final ValueChanged<String>? onChanged;

  /// Klavyeden gönderildiğinde çağrılır.
  final ValueChanged<String>? onSubmitted;

  /// Satır sayısı; 1'den büyükse alan o yükseklikte çok satırlı açılır.
  final int maxLines;

  /// En fazla karakter sayısı; verilirse girişi sınırlar, sayaç gösterilmez.
  final int? maxLength;

  /// Klavye türü.
  final TextInputType? keyboardType;

  /// Klavye eylem düğmesi.
  final TextInputAction? textInputAction;

  /// Tarayıcı otomatik doldurma ipuçları.
  final Iterable<String>? autofillHints;

  /// `false` ise alan düzenlenemez ve soluk çizilir.
  final bool enabled;

  /// Alanın solunda gösterilen isteğe bağlı ikon.
  final TfIconData? prefixIcon;

  /// [controller] ile birlikte verilirse temizle butonunu etkinleştirir.
  final VoidCallback? onClear;

  /// Metni gizler (şifre alanları için). `true` iken [maxLines] 1 olmalıdır.
  final bool obscureText;

  /// Alanın sağında gösterilen özel düğme; [onClear] ile birlikte verilemez.
  final Widget? suffixAction;

  @override
  State<TfTextField> createState() => _TfTextFieldState();
}

class _TfTextFieldState extends State<TfTextField> {
  static const _contentPadding = EdgeInsets.symmetric(
    horizontal: TfSpacing.s16,
    vertical: TfSpacing.s12,
  );
  static const _iconConstraints = BoxConstraints(
    minWidth: TfSizes.tapTarget,
    minHeight: TfSizes.tapTarget,
  );

  bool _hasText = false;

  bool get _canClear => widget.controller != null && widget.onClear != null;

  @override
  void initState() {
    super.initState();
    _attachController(widget.controller);
  }

  @override
  void didUpdateWidget(TfTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      _attachController(widget.controller);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChanged);
    super.dispose();
  }

  void _attachController(TextEditingController? controller) {
    _hasText = controller?.text.isNotEmpty ?? false;
    controller?.addListener(_handleControllerChanged);
  }

  void _handleControllerChanged() {
    final next = widget.controller?.text.isNotEmpty ?? false;
    if (next != _hasText) {
      setState(() => _hasText = next);
    }
  }

  void _handleClear() {
    widget.controller?.clear();
    widget.onClear?.call();
  }

  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => null;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final error = widget.errorText;
    final hasError = error != null && error.isNotEmpty;
    final showClear = _canClear && _hasText;

    final defaultBorder = OutlineInputBorder(
      borderRadius: TfRadius.mdAll,
      borderSide: BorderSide(color: colors.border),
    );
    final defaultFocusedBorder = OutlineInputBorder(
      borderRadius: TfRadius.mdAll,
      borderSide: BorderSide(color: colors.primary, width: TfSizes.focusRing),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: TfRadius.mdAll,
      borderSide: BorderSide(color: colors.danger),
    );
    final focusedErrorBorder = OutlineInputBorder(
      borderRadius: TfRadius.mdAll,
      borderSide: BorderSide(color: colors.danger, width: TfSizes.focusRing),
    );

    final prefix = widget.prefixIcon == null
        ? null
        : SizedBox.square(
            dimension: TfSizes.tapTarget,
            child: Center(
              child: TfIcon(widget.prefixIcon!, color: colors.textSubtle),
            ),
          );

    final suffix =
        widget.suffixAction ??
        (showClear
            ? TfIconButton(
                icon: TfIcons.close,
                label: l10n.commonClear,
                onPressed: widget.enabled ? _handleClear : null,
              )
            : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!widget.hideLabel) ...[
          ExcludeSemantics(
            child: Text(
              widget.label,
              style: tf.text.label.copyWith(
                color: widget.enabled ? colors.deep : colors.textSubtle,
              ),
            ),
          ),
          TfGap.h8,
        ],
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            obscureText: widget.obscureText,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            buildCounter: _noCounter,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            cursorColor: colors.primary,
            style: tf.text.body.copyWith(
              color: widget.enabled ? colors.text : colors.textSubtle,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: widget.enabled ? colors.card : colors.surface,
              hintText: widget.hint,
              hintStyle: tf.text.body.copyWith(color: colors.textSubtle),
              contentPadding: _contentPadding,
              prefixIcon: prefix,
              prefixIconConstraints: _iconConstraints,
              suffixIcon: suffix,
              suffixIconConstraints: _iconConstraints,
              border: hasError ? errorBorder : defaultBorder,
              enabledBorder: hasError ? errorBorder : defaultBorder,
              disabledBorder: hasError ? errorBorder : defaultBorder,
              focusedBorder: hasError
                  ? focusedErrorBorder
                  : defaultFocusedBorder,
              errorBorder: errorBorder,
              focusedErrorBorder: focusedErrorBorder,
            ),
          ),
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
