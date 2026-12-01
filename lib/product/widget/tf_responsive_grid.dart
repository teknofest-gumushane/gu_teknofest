import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/theme/tf_breakpoints.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_reveal.dart';

/// Ekran sınıfına göre sütunlu ızgara: 640 px altı [mobileColumns],
/// 640–1023 px [tabletColumns], 1024 px ve üstü [desktopColumns].
///
/// Sütunlar eşit genişliktedir; aynı satırdaki öğeler en uzun olanın
/// yüksekliğine uyar (sabit yükseklik verilmez). Son satır eksikse öğeler sola
/// yaslanır ve diğer satırlarla aynı genişlikte kalır. Genel sayfa tek bir
/// kaydırma alanı olduğu için ızgara tembel (lazy) değildir.
///
/// Satırlar `IntrinsicHeight` ile ölçülür: hücrelerin içinde kendi boyunu
/// söyleyemeyen widget'lar (`LayoutBuilder`, `ListView`, `GridView` gibi)
/// kullanılamaz; hata verir.
class TfResponsiveGrid extends StatelessWidget {
  /// Izgara oluşturur.
  const TfResponsiveGrid({
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 3,
    this.spacing = TfSpacing.s24,
    this.reveal = true,
    super.key,
  }) : assert(
         mobileColumns > 0 && tabletColumns > 0 && desktopColumns > 0,
         'Sütun sayısı en az 1 olmalı.',
       );

  /// Izgaradaki öğeler, sırasıyla.
  final List<Widget> children;

  /// 640 px altında sütun sayısı.
  final int mobileColumns;

  /// 640–1023 px arasında sütun sayısı.
  final int tabletColumns;

  /// 1024 px ve üstünde sütun sayısı.
  final int desktopColumns;

  /// Yatay ve dikey aralık.
  final double spacing;

  /// Öğeler görünür alana girince [TfReveal] ile aşağıdan belirsin mi.
  final bool reveal;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final columns = switch (context.deviceClass) {
      TfDeviceClass.mobile => mobileColumns,
      TfDeviceClass.tablet => tabletColumns,
      TfDeviceClass.desktop => desktopColumns,
    };
    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += columns) {
      if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) SizedBox(width: spacing),
                Expanded(
                  child: start + column < children.length
                      ? (reveal
                            ? TfReveal(child: children[start + column])
                            : children[start + column])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
