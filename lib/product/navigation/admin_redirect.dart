import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';

/// `/admin` rotaları için yönlendirme kuralları (saf fonksiyon).
///
/// Arayüz güvenlik için hiçbir şeyi gizlemez; gerçek erişim denetimi Firestore
/// güvenlik kurallarındadır (D-39).
abstract final class AdminRedirect {
  /// [location] ve [session] durumuna göre yönlendirilecek adresi döner;
  /// yönlendirme gerekmiyorsa `null`.
  static String? resolve({
    required String location,
    required SessionState session,
  }) {
    final isAdminPath =
        location == AppPaths.admin || location.startsWith('${AppPaths.admin}/');
    if (!isAdminPath) return null;
    if (session.status == AuthStatus.unknown) return null;
    if (location == AppPaths.adminLogin) {
      return session.isAdminSignedIn ? AppPaths.admin : null;
    }
    return session.isAdminSignedIn ? null : AppPaths.adminLogin;
  }
}
