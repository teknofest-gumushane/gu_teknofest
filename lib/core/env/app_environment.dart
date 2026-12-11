/// Çalışma ortamı. `--dart-define=ENV=<değer>` ile seçilir
/// (`bash tool/dev.sh --env …`).
enum AppEnv {
  /// Sahte veri (`assets/mock`); Firebase yok.
  mock('mock'),

  /// Yerel Firebase emülatörü (backend fazı).
  emulator('emulator'),

  /// Gerçek Firebase projesi (backend fazı).
  production('prod');

  const AppEnv(this.define);

  /// `ENV` tanımındaki karşılığı.
  final String define;
}

/// Ortam seçimi.
abstract final class AppEnvironment {
  /// Derleme sırasında verilen ham `ENV` değeri.
  static const String rawEnv = String.fromEnvironment('ENV');

  /// reCAPTCHA v3 site anahtarı (`--dart-define-from-file=.env.prod`);
  /// verilmediyse boş.
  static const String recaptchaSiteKey = String.fromEnvironment(
    'RECAPTCHA_SITE_KEY',
  );

  /// Geçerli ortam.
  static AppEnv get current => parse(rawEnv);

  /// [raw] değerinin ortamı. Boş değer [AppEnv.mock]'tur: arayüz fazında
  /// varsayılan sahte veridir. Bilinmeyen değer [ArgumentError] fırlatır.
  static AppEnv parse(String raw) => switch (raw) {
    '' => AppEnv.mock,
    _ => AppEnv.values.firstWhere(
      (candidate) => candidate.define == raw,
      orElse: () => throw ArgumentError.value(
        raw,
        'ENV',
        'mock, emulator ya da prod olmalı',
      ),
    ),
  };

  /// [env] için gerçek veri kaynağı bağlı mı. Şimdilik yalnızca `emulator`
  /// ortamı Firebase repository'lerini kullanır (`prod` #76'da açılır; D-26).
  static bool hasBackend(AppEnv env) => env == AppEnv.emulator;
}
