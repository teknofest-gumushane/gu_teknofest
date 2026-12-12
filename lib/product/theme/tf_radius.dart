import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';

/// Köşe yarıçapları (`docs/token-map.md`).
abstract final class TfRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  /// Küçük resim (etkinlik görselleri).
  static const double thumb = 10;

  /// Adım kartı ikon karosu.
  static const double iconTile = 14;

  /// Koyu bant kartları, üye kartı, boş durum çerçevesi.
  static const double card = 20;

  /// [card] kenarlıklı kartın iç kırpma yarıçapı (kenarlık kalınlığı kadar
  /// küçük): üye kartı.
  static const double cardInner = card - TfSizes.borderThin;

  /// Sosyal medya karosu.
  static const double socialTile = 22;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius thumbAll = BorderRadius.all(Radius.circular(thumb));
  static const BorderRadius iconTileAll = BorderRadius.all(
    Radius.circular(iconTile),
  );
  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius cardInnerAll = BorderRadius.all(
    Radius.circular(cardInner),
  );
  static const BorderRadius socialTileAll = BorderRadius.all(
    Radius.circular(socialTile),
  );
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}
