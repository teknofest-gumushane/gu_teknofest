import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/settings/provider/admin_settings_state.dart';
import 'package:gu_teknofest/features/admin/settings/provider/admin_settings_view_model.dart';
import 'package:gu_teknofest/features/admin/settings/view/admin_settings_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// [AdminSettingsView]'in metin denetleyicilerini, odak düğümlerini, anahtar
/// durumunu ve kaydet / vazgeç akışını yönetir.
mixin AdminSettingsMixin on ConsumerState<AdminSettingsView> {
  /// Her ayar alanı için metin denetleyicisi.
  final Map<AdminSettingsField, TextEditingController> controllers = {
    for (final field in AdminSettingsField.values)
      field: TextEditingController(),
  };

  /// Her ayar alanı için odak düğümü.
  final Map<AdminSettingsField, FocusNode> focusNodes = {
    for (final field in AdminSettingsField.values) field: FocusNode(),
  };

  /// Başvurular açık anahtarının formdaki geçici değeri.
  bool isApplicationOpen = false;

  /// [field] alanının metin denetleyicisi.
  TextEditingController controllerOf(AdminSettingsField field) =>
      controllers[field]!;

  /// [field] alanının odak düğümü.
  FocusNode focusNodeOf(AdminSettingsField field) => focusNodes[field]!;

  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        if (!mounted) return;
        await loadInitial();
      }),
    );
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    for (final node in focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  /// Kulüp bilgisini okur ve başarılıysa form alanlarını doldurur.
  Future<void> loadInitial() async {
    await ref.read(adminSettingsViewModelProvider.notifier).fetch();
    if (!mounted) return;
    final info = ref.read(adminSettingsViewModelProvider).info;
    if (info != null) {
      fillFrom(info);
    }
  }

  /// Form alanlarını ve anahtarı [info] değerleriyle doldurur.
  void fillFrom(ClubInfoModel info) {
    controllerOf(AdminSettingsField.memberCount).text = '${info.memberCount}';
    controllerOf(AdminSettingsField.activeMemberCount).text =
        '${info.activeMemberCount}';
    controllerOf(AdminSettingsField.projectCount).text = '${info.projectCount}';
    controllerOf(AdminSettingsField.contactEmail).text =
        info.contactEmail ?? '';
    controllerOf(AdminSettingsField.instagramUrl).text =
        info.instagramUrl ?? '';
    controllerOf(AdminSettingsField.whatsappUrl).text = info.whatsappUrl ?? '';
    controllerOf(AdminSettingsField.youtubeUrl).text = info.youtubeUrl ?? '';
    controllerOf(AdminSettingsField.linkedinUrl).text = info.linkedinUrl ?? '';
    controllerOf(AdminSettingsField.nsosyalUrl).text = info.nsosyalUrl ?? '';
    setState(() => isApplicationOpen = info.isApplicationOpen);
  }

  /// Kullanıcı [field] alanını düzenlediğinde o alanın hatasını kaldırır.
  void onFieldChanged(AdminSettingsField field) {
    ref.read(adminSettingsViewModelProvider.notifier).clearError(field);
  }

  /// Başvuru açık/kapalı anahtarı değiştiğinde form durumunu günceller.
  void onApplicationOpenChanged(bool value) {
    setState(() => isApplicationOpen = value);
  }

  /// Formu doğrular ve kaydeder; hata varsa ilk hatalı alana odaklanır,
  /// başarıda formu yeni bilgiyle yenileyip bildirim gösterir.
  Future<void> onSave() async {
    if (ref.read(adminSettingsViewModelProvider).isSaving) return;
    final notifier = ref.read(adminSettingsViewModelProvider.notifier);
    await notifier.save(
      memberCount: controllerOf(AdminSettingsField.memberCount).text,
      activeMemberCount: controllerOf(
        AdminSettingsField.activeMemberCount,
      ).text,
      projectCount: controllerOf(AdminSettingsField.projectCount).text,
      isApplicationOpen: isApplicationOpen,
      contactEmail: controllerOf(AdminSettingsField.contactEmail).text,
      instagramUrl: controllerOf(AdminSettingsField.instagramUrl).text,
      whatsappUrl: controllerOf(AdminSettingsField.whatsappUrl).text,
      youtubeUrl: controllerOf(AdminSettingsField.youtubeUrl).text,
      linkedinUrl: controllerOf(AdminSettingsField.linkedinUrl).text,
      nsosyalUrl: controllerOf(AdminSettingsField.nsosyalUrl).text,
    );
    if (!mounted) return;
    final state = ref.read(adminSettingsViewModelProvider);
    final firstInvalid = notifier.firstErrorField(
      state.errors,
      AdminSettingsField.values,
    );
    if (firstInvalid != null) {
      focusNodeOf(firstInvalid).requestFocus();
      return;
    }
    if (state.isSaveError) return;
    final saved = state.info;
    if (saved != null) {
      fillFrom(saved);
    }
    showTfSnackBar(context, context.l10n.commonSaved);
  }

  /// Kaydedilmemiş değişiklikleri (logo dahil) ve hataları temizleyip kayıtlı
  /// bilgiye döner.
  void onCancel() {
    final notifier = ref.read(adminSettingsViewModelProvider.notifier)
      ..clearAllErrors();
    final info = ref.read(adminSettingsViewModelProvider).info;
    if (info != null) {
      fillFrom(info);
      notifier.setLogoPath(info.logoPath);
    }
  }
}
