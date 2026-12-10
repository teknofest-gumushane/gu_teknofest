// Uyarlama: gu_kulupler form_validation_mixin.dart (MIT, aynı yazar). Projeden bağımsız kurallar
// alındı; e-posta alan adı ve parola kuralları o projeye özeldi, alınmadı.
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

/// Form view model'leri için ortak doğrulama yardımcıları. [F] formun alan
/// enum'ıdır.
mixin FormValidationMixin<F extends Enum> {
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _phoneSeparators = RegExp(r'[\s\-()]');
  static final RegExp _trMobilePhone = RegExp(r'^(?:\+90|0)?(5\d{9})$');
  static final RegExp _whitespace = RegExp(r'\s');

  /// [rules] içindeki her kuralı çalıştırır; yalnızca hatalı alanları döner.
  Map<F, FormFieldError> validateFields(
    Map<F, FormFieldError? Function()> rules,
  ) => <F, FormFieldError>{
    for (final MapEntry(key: field, value: rule) in rules.entries)
      field: ?rule(),
  };

  /// Veri katmanının alan hatasını form hatasına çevirir.
  FormFieldError? fromFieldError(FieldError? error) => switch (error) {
    null => null,
    FieldError.empty => FormFieldError.required,
    FieldError.tooShort => FormFieldError.tooShort,
    FieldError.tooLong => FormFieldError.tooLong,
    FieldError.invalidFormat => FormFieldError.invalidFormat,
    FieldError.outOfRange => FormFieldError.limitExceeded,
  };

  /// Zorunlu alan: boş ya da yalnızca boşluksa hata.
  FormFieldError? requiredError(String value) =>
      value.trim().isEmpty ? FormFieldError.required : null;

  /// E-posta: boşsa `required`, biçimi bozuksa `invalidEmail`.
  FormFieldError? emailError(String value) {
    final address = value.trim();
    if (address.isEmpty) return FormFieldError.required;
    return _email.hasMatch(address) ? null : FormFieldError.invalidEmail;
  }

  /// Türkiye cep numarası; boşsa `required`, biçim uymuyorsa `invalidFormat`.
  FormFieldError? phoneError(String value) {
    if (value.trim().isEmpty) return FormFieldError.required;
    return normalizePhone(value) == null ? FormFieldError.invalidFormat : null;
  }

  /// `"+905XXXXXXXXX"` biçimi; biçim uymuyorsa `null`.
  String? normalizePhone(String value) {
    final cleaned = value.replaceAll(_phoneSeparators, '');
    final match = _trMobilePhone.firstMatch(cleaned);
    final digits = match?.group(1);
    if (digits == null) return null;
    return '+90$digits';
  }

  /// Uzunluk: [min] sıfırdan büyükse alan zorunludur.
  FormFieldError? lengthError(
    String value, {
    required int min,
    required int max,
  }) {
    final length = value.trim().runes.length;
    if (length == 0) return min > 0 ? FormFieldError.required : null;
    if (length < min) return FormFieldError.tooShort;
    if (length > max) return FormFieldError.tooLong;
    return null;
  }

  /// Kırpılmış metni tam sayıya çevirir; geçersizse `null`.
  int? parseInt(String value) => int.tryParse(value.trim());

  /// Tam sayı: boşsa `required`, sayı değilse `invalidFormat`, `[min, max]`
  /// dışındaysa `limitExceeded`.
  FormFieldError? intError(
    String value, {
    required int min,
    required int max,
  }) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return FormFieldError.required;
    final parsed = int.tryParse(trimmed);
    if (parsed == null) return FormFieldError.invalidFormat;
    if (parsed < min || parsed > max) return FormFieldError.limitExceeded;
    return null;
  }

  /// İsteğe bağlı `https` web adresi: boşsa `null`; [Limits.shortTextMaxLength]
  /// aşılırsa `tooLong`; `https` değilse, kimlik bilgisi içeriyorsa ya da host
  /// [allowedHosts] içindeki alan adlarından biri (veya alt alan adı) değilse
  /// `invalidFormat`.
  FormFieldError? webUrlError(
    String value, {
    required Set<String> allowedHosts,
  }) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.runes.length > Limits.shortTextMaxLength) {
      return FormFieldError.tooLong;
    }
    if (_whitespace.hasMatch(trimmed)) return FormFieldError.invalidFormat;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return FormFieldError.invalidFormat;
    }
    final host = uri.host.toLowerCase();
    final isAllowed = allowedHosts.any((domain) {
      final normalized = domain.toLowerCase();
      return host == normalized || host.endsWith('.$normalized');
    });
    return isAllowed ? null : FormFieldError.invalidFormat;
  }

  /// [order] sırasındaki ilk hatalı alan (odağı oraya taşımak için).
  F? firstErrorField(Map<F, FormFieldError> errors, List<F> order) {
    for (final field in order) {
      if (errors.containsKey(field)) return field;
    }
    return null;
  }
}
