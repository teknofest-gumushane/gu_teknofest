import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/settings/provider/admin_settings_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/mixin/form_validation_mixin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_settings_view_model.g.dart';

/// Admin ayarlar ekranının verisini okuyan, doğrulayan ve kaydeden view model.
@riverpod
final class AdminSettingsViewModel extends _$AdminSettingsViewModel
    with ProjectDependencyMixin, FormValidationMixin<AdminSettingsField> {
  @override
  AdminSettingsState build() => const AdminSettingsState();

  /// Kulüp bilgisini okur; okuma sürüyorsa yeni istek başlatmaz.
  Future<void> fetch() async {
    if (state.isFetching) return;
    state = state.copyWith(isFetching: true, isError: false);

    final result = await clubInfoRepository.fetchClubInfo();
    if (!ref.mounted) return;

    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        info: data,
        errors: const {},
        isFetching: false,
        isError: false,
        isSaveError: false,
        logoPath: data.logoPath,
        clearLogoPath: data.logoPath == null,
      ),
      FirebaseFailure() => state.copyWith(
        isFetching: false,
        isError: true,
      ),
    };
  }

  /// Alanları doğrular; hata yoksa kulüp bilgisini kaydeder. Kayıt sürüyorsa
  /// hiçbir şey yapmaz.
  Future<void> save({
    required String memberCount,
    required String activeMemberCount,
    required String projectCount,
    required bool isApplicationOpen,
    required String contactEmail,
    required String instagramUrl,
    required String whatsappUrl,
    required String youtubeUrl,
    required String linkedinUrl,
    required String nsosyalUrl,
  }) async {
    if (state.isSaving) return;

    final errors = validateFields({
      AdminSettingsField.memberCount: () =>
          intError(memberCount, min: 0, max: Limits.statMaxValue),
      AdminSettingsField.activeMemberCount: () {
        final baseError = intError(
          activeMemberCount,
          min: 0,
          max: Limits.statMaxValue,
        );
        if (baseError != null) return baseError;
        final total = parseInt(memberCount);
        final active = parseInt(activeMemberCount);
        if (total != null &&
            total >= 0 &&
            total <= Limits.statMaxValue &&
            active != null &&
            active > total) {
          return FormFieldError.limitExceeded;
        }
        return null;
      },
      AdminSettingsField.projectCount: () =>
          intError(projectCount, min: 0, max: Limits.statMaxValue),
      AdminSettingsField.contactEmail: () {
        final trimmed = contactEmail.trim();
        if (trimmed.isEmpty) return null;
        return emailError(trimmed) ??
            lengthError(trimmed, min: 1, max: Limits.emailMaxLength);
      },
      AdminSettingsField.instagramUrl: () => webUrlError(
        instagramUrl,
        allowedHosts: AdminSettingsField.instagramUrl.allowedHosts,
      ),
      AdminSettingsField.whatsappUrl: () => webUrlError(
        whatsappUrl,
        allowedHosts: AdminSettingsField.whatsappUrl.allowedHosts,
      ),
      AdminSettingsField.youtubeUrl: () => webUrlError(
        youtubeUrl,
        allowedHosts: AdminSettingsField.youtubeUrl.allowedHosts,
      ),
      AdminSettingsField.linkedinUrl: () => webUrlError(
        linkedinUrl,
        allowedHosts: AdminSettingsField.linkedinUrl.allowedHosts,
      ),
      AdminSettingsField.nsosyalUrl: () => webUrlError(
        nsosyalUrl,
        allowedHosts: AdminSettingsField.nsosyalUrl.allowedHosts,
      ),
    });

    if (errors.isNotEmpty) {
      state = state.copyWith(
        errors: Map.unmodifiable(errors),
        isSaveError: false,
      );
      return;
    }

    state = state.copyWith(
      errors: const {},
      isSaving: true,
      isSaveError: false,
    );

    final base = state.info ?? const ClubInfoModel();
    final nextEmail = _optionalTrimmed(contactEmail);
    final nextInstagram = _optionalTrimmed(instagramUrl);
    final nextWhatsapp = _optionalTrimmed(whatsappUrl);
    final nextYoutube = _optionalTrimmed(youtubeUrl);
    final nextLinkedin = _optionalTrimmed(linkedinUrl);
    final nextNsosyal = _optionalTrimmed(nsosyalUrl);

    final nextInfo = base.copyWith(
      memberCount: parseInt(memberCount),
      activeMemberCount: parseInt(activeMemberCount),
      projectCount: parseInt(projectCount),
      isApplicationOpen: isApplicationOpen,
      contactEmail: nextEmail,
      clearContactEmail: nextEmail == null,
      instagramUrl: nextInstagram,
      clearInstagramUrl: nextInstagram == null,
      whatsappUrl: nextWhatsapp,
      clearWhatsappUrl: nextWhatsapp == null,
      youtubeUrl: nextYoutube,
      clearYoutubeUrl: nextYoutube == null,
      linkedinUrl: nextLinkedin,
      clearLinkedinUrl: nextLinkedin == null,
      nsosyalUrl: nextNsosyal,
      clearNsosyalUrl: nextNsosyal == null,
      logoPath: state.logoPath,
      clearLogoPath: state.logoPath == null,
    );

    final result = await clubInfoRepository.saveClubInfo(nextInfo);
    if (!ref.mounted) return;

    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        info: data,
        isSaving: false,
        isSaveError: false,
        logoPath: data.logoPath,
        clearLogoPath: data.logoPath == null,
      ),
      FirebaseFailure() => state.copyWith(
        isSaving: false,
        isSaveError: true,
      ),
    };
  }

  /// Formdaki logo yolunu değiştirir; `null` logoyu kaldırır (dosya
  /// Storage'da kalır, D-46). Kayda "Kaydet" ile yazılır.
  void setLogoPath(String? path) {
    state = state.copyWith(logoPath: path, clearLogoPath: path == null);
  }

  /// Kullanıcı [field] alanını düzenlediğinde o alanın hatasını kaldırır.
  void clearError(AdminSettingsField field) {
    if (!state.errors.containsKey(field)) return;
    final next = Map<AdminSettingsField, FormFieldError>.of(state.errors)
      ..remove(field);
    state = state.copyWith(errors: Map.unmodifiable(next));
  }

  /// Tüm alan hatalarını ve kaydetme hatasını temizler (Vazgeç).
  void clearAllErrors() {
    if (state.errors.isEmpty && !state.isSaveError) return;
    state = state.copyWith(errors: const {}, isSaveError: false);
  }

  static String? _optionalTrimmed(String raw) {
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
