import 'package:material_ui/material_ui.dart';

/// Bir ikonun kaynağı: Flutter'ın hazır ikonu ya da SVG dosyası (D-11).
@immutable
sealed class TfIconData {
  const TfIconData();
}

/// Flutter'da hazır [IconData]'sı olan ikon.
final class TfMaterialIconData extends TfIconData {
  /// Hazır ikonu sarar.
  const TfMaterialIconData(this.data);

  /// Flutter ikon verisi.
  final IconData data;
}

/// Hazır karşılığı olmayan, `assets/icons` altındaki SVG ikon.
final class TfSvgIconData extends TfIconData {
  /// SVG dosyasını sarar.
  const TfSvgIconData(this.asset);

  /// Dosya yolu.
  final String asset;
}

/// İkon kayıt defteri. Ekran kodu `Icons.*` kullanmaz; `TfIcon(TfIcons.menu)`
/// yazar. Yeni ikon: Flutter'da varsa [TfMaterialIconData], yoksa SVG'yi
/// `assets/icons`'a koyup [TfSvgIconData] ile ekle.
abstract final class TfIcons {
  static const TfIconData menu = TfMaterialIconData(Icons.menu_rounded);
  static const TfIconData close = TfMaterialIconData(Icons.close_rounded);
  static const TfIconData arrowForward = TfMaterialIconData(
    Icons.arrow_forward_rounded,
  );
  static const TfIconData arrowBack = TfMaterialIconData(
    Icons.arrow_back_rounded,
  );
  static const TfIconData add = TfMaterialIconData(Icons.add_rounded);
  static const TfIconData edit = TfMaterialIconData(Icons.edit_outlined);
  static const TfIconData delete = TfMaterialIconData(
    Icons.delete_outline_rounded,
  );
  static const TfIconData restore = TfMaterialIconData(Icons.restore_rounded);
  static const TfIconData calendar = TfMaterialIconData(
    Icons.calendar_today_outlined,
  );
  static const TfIconData schedule = TfMaterialIconData(Icons.schedule_rounded);
  static const TfIconData search = TfMaterialIconData(Icons.search_rounded);
  static const TfIconData check = TfMaterialIconData(Icons.check_rounded);
  static const TfIconData comingSoon = TfMaterialIconData(
    Icons.hourglass_empty_rounded,
  );
  static const TfIconData error = TfMaterialIconData(
    Icons.error_outline_rounded,
  );
  static const TfIconData empty = TfMaterialIconData(Icons.inbox_rounded);
  static const TfIconData imagePlaceholder = TfMaterialIconData(
    Icons.image_outlined,
  );
  static const TfIconData addPhoto = TfMaterialIconData(
    Icons.add_photo_alternate_outlined,
  );
  static const TfIconData group = TfMaterialIconData(Icons.groups_rounded);
  static const TfIconData rocket = TfMaterialIconData(
    Icons.rocket_launch_rounded,
  );
  static const TfIconData school = TfMaterialIconData(Icons.school_rounded);
  static const TfIconData trophy = TfMaterialIconData(
    Icons.emoji_events_rounded,
  );
  static const TfIconData instagram = TfSvgIconData(
    'assets/icons/instagram.svg',
  );
  static const TfIconData whatsapp = TfSvgIconData('assets/icons/whatsapp.svg');
  static const TfIconData youtube = TfSvgIconData('assets/icons/youtube.svg');
  static const TfIconData linkedin = TfSvgIconData('assets/icons/linkedin.svg');
  static const TfIconData nsosyal = TfSvgIconData('assets/icons/nsosyal.svg');
  static const TfIconData email = TfMaterialIconData(
    Icons.mail_outline_rounded,
  );
  static const TfIconData location = TfMaterialIconData(
    Icons.location_on_outlined,
  );
  static const TfIconData visibility = TfMaterialIconData(
    Icons.visibility_outlined,
  );
  static const TfIconData visibilityOff = TfMaterialIconData(
    Icons.visibility_off_outlined,
  );
  static const TfIconData expand = TfMaterialIconData(
    Icons.open_in_full_rounded,
  );
  static const TfIconData dashboard = TfMaterialIconData(
    Icons.dashboard_outlined,
  );
  static const TfIconData event = TfMaterialIconData(Icons.event_outlined);
  static const TfIconData photoLibrary = TfMaterialIconData(
    Icons.photo_library_outlined,
  );
  static const TfIconData assignment = TfMaterialIconData(
    Icons.assignment_outlined,
  );
  static const TfIconData settings = TfMaterialIconData(
    Icons.settings_outlined,
  );
  static const TfIconData logout = TfMaterialIconData(Icons.logout_rounded);
  static const TfIconData public = TfMaterialIconData(Icons.public_rounded);
}
