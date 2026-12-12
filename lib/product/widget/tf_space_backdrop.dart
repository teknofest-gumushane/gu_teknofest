import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';

/// [TfSpaceBackdrop] altındaki süslemelerin ne kadar hareket edeceği (D-52).
enum TfSpaceMotion {
  /// Tam hareket (yalnız hero): yıldızlar göz kırpar ve katmanlar kayar,
  /// yörüngede gezegenler döner, ara sıra kayan yıldız geçer.
  full,

  /// Yalnız sakin göz kırpma (koyu bantlar: Projeler, Sosyal medya, katılım
  /// paneli, alt bilgi): yıldızlar yerinde göz kırpar; kayma, yörünge ve
  /// kayan yıldız yoktur.
  twinkle,
}

/// Hareketli uzay arka planının saati (D-52): altındaki hareketli süslemelere
/// (`TfStarField(animated: true)`, `TfOrbitRings.hero(animated: true)`,
/// `TfShootingStar`) saniye cinsinden ortak bir zaman ve hareket kipini
/// ([motion]) verir.
///
/// - [TfSpaceMotion.full] (hero): bütün hareketli süslemeler saati kullanır.
/// - [TfSpaceMotion.twinkle] (koyu bantlar): yıldız alanları yalnız göz kırpar
///   (kaymaz); yörünge gezegenleri durağan, kayan yıldız çizilmez.
/// - Her bant kendi [TfSpaceBackdrop]'unu (kendi saatini) taşır; her saat
///   yalnız kendi bandı ekrandayken ilerler.
///
/// - Tüm arka plan için **tek** [Ticker] vardır. Süslemeler saati
///   `CustomPainter(repaint: …)` ile dinler: her karede yalnız süsleme
///   katmanları yeniden çizilir, [child] (hero metni, düğmeler) yeniden
///   kurulmaz.
/// - Saat yalnız şu durumda ilerler: hareket azaltma kapalı
///   (`context.tf.reduceMotion`), `TickerMode` açık (rota görünür), sayfa
///   görünür (`resumed` ya da `inactive`; web'de pencere odağı gidince
///   `inactive` gelir ama sayfa hâlâ ekrandadır, hareket sürer; sekme arka
///   plandayken `hidden` / `paused` gelir, durur) ve bu widget kaydırılabilir
///   alanın görünür kısmında. Görünürlük kaydırmada ve çizilen her karenin
///   sonunda yeniden ölçülür: üstteki içerik kaydırmadan uzayıp kısalınca
///   (ör. veri yüklenince) bant ekrandan çıkarsa durur, ekrana girerse
///   başlar. Durunca son kare ekranda kalır, çizim yapılmaz.
/// - Hareket azaltma açıkken saat hiç verilmez ([clockOf] `null`): süslemeler
///   durağan ressamlarıyla, bugünkü görüntüyle birebir çizilir.
/// - Saat bir karede en fazla [TfMotion.spaceMaxFrameStep] ilerler; uzun bir
///   aradan sonra yıldızlar sıçramaz.
class TfSpaceBackdrop extends StatefulWidget {
  /// Saati [child] alt ağacına verir. [motion] her zaman açıkça verilir:
  /// tam hareket ([TfSpaceMotion.full]) yalnız hero içindir (D-52).
  const TfSpaceBackdrop({
    required this.child,
    required this.motion,
    super.key,
  });

  /// Saati kullanacak alt ağaç.
  final Widget child;

  /// Hareket kipi: tam (hero) ya da yalnız göz kırpma (koyu bantlar).
  final TfSpaceMotion motion;

  /// Testlerde hareketli arka planı kapatır (Flutter'ın `debugDisableShadows`
  /// benzeri; yalnız debug kipinde etkilidir). `test/flutter_test_config.dart`
  /// bunu açar; hareketi deneyen testler geçici olarak kapatır. Böylece hero
  /// içeren testlerde `pumpAndSettle` sonsuz animasyonda takılmaz.
  static bool debugDisableMotion = false;

  /// En yakın [TfSpaceBackdrop]'un saati (saniye); hareket kapalıysa ya da
  /// üstte [TfSpaceBackdrop] yoksa `null`. Bağımlılık kurar: hareket açılıp
  /// kapanınca çağıran yeniden kurulur (karede bir değil, yalnız o an).
  static ValueListenable<double>? clockOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TfSpaceClockScope>()?.clock;

  /// En yakın [TfSpaceBackdrop]'un hareket kipi; saat yoksa ([clockOf]
  /// `null`) `null`. Bağımlılık kurar (kip ya da saat değişince yeniden
  /// kurulur).
  static TfSpaceMotion? motionOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_TfSpaceClockScope>();
    return scope?.clock == null ? null : scope?.motion;
  }

  /// Tam hareketteyse ([TfSpaceMotion.full]) saat, değilse `null`: yörünge
  /// gezegenleri ve kayan yıldız yalnız hero'da hareket eder.
  static ValueListenable<double>? fullMotionClockOf(BuildContext context) =>
      motionOf(context) == TfSpaceMotion.full ? clockOf(context) : null;

  @override
  State<TfSpaceBackdrop> createState() => _TfSpaceBackdropState();
}

class _TfSpaceBackdropState extends State<TfSpaceBackdrop>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_onTick);
  final ValueNotifier<double> _clock = ValueNotifier<double>(0);
  Duration _lastElapsed = Duration.zero;
  ScrollPosition? _scrollPosition;
  bool _checkScheduled = false;

  bool _motion = false;
  bool _tickerModeEnabled = true;
  bool _appActive = true;
  bool _onScreen = true;

  static final double _maxStepSeconds =
      TfMotion.spaceMaxFrameStep.inMicroseconds /
      Duration.microsecondsPerSecond;

  @override
  void initState() {
    super.initState();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _appActive = lifecycle == null || _isVisible(lifecycle);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = !context.tf.reduceMotion && !_debugMotionDisabled;
    _tickerModeEnabled = TickerMode.valuesOf(context).enabled;
    // Ekran ölçüsü değişince görünürlük yeniden hesaplanır.
    MediaQuery.sizeOf(context);
    if (_motion) {
      _attachScrollPosition();
      _scheduleVisibilityCheck();
    } else {
      _detachScrollPosition();
    }
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = _isVisible(state);
    _sync();
  }

  /// Sayfa ekranda mı: `inactive` (web'de pencere odağını kaybetti) görünür
  /// sayılır; `hidden`, `paused` ve `detached` görünmez.
  static bool _isVisible(AppLifecycleState state) => switch (state) {
    AppLifecycleState.resumed || AppLifecycleState.inactive => true,
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
  };

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _detachScrollPosition();
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  static bool get _debugMotionDisabled {
    var disabled = false;
    assert(() {
      disabled = TfSpaceBackdrop.debugDisableMotion;
      return true;
    }(), 'debugDisableMotion yalnız debug kipinde okunur');
    return disabled;
  }

  /// Saatin çalışıp çalışmayacağına karar verir.
  void _sync() {
    final shouldRun = _motion && _tickerModeEnabled && _appActive && _onScreen;
    if (shouldRun && !_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    } else if (!shouldRun && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final step =
        (elapsed - _lastElapsed).inMicroseconds /
        Duration.microsecondsPerSecond;
    _lastElapsed = elapsed;
    if (step <= 0) return;
    _clock.value += step < _maxStepSeconds ? step : _maxStepSeconds;
  }

  void _attachScrollPosition() {
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (position == _scrollPosition) return;
    _detachScrollPosition();
    _scrollPosition = position;
    _scrollPosition?.addListener(_checkVisibility);
  }

  void _detachScrollPosition() {
    _scrollPosition?.removeListener(_checkVisibility);
    _scrollPosition = null;
  }

  /// Görünürlüğü bir sonraki çizilen karenin sonunda ölçer ve hareket
  /// açık kaldıkça her karede yeniden ölçmek üzere kendini yeniden kurar.
  /// Kare sonu geri çağrısı kendi başına kare istemez: sayfa duruyorsa hiçbir
  /// şey çalışmaz; üstteki içerik kaydırmadan uzayıp kısalınca (yeni bir
  /// kare çizilir) bant konumunu kaydırma dinleyicisi olmadan da izler.
  void _scheduleVisibilityCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted || !_motion) return;
      _checkVisibility();
      _scheduleVisibilityCheck();
    });
  }

  /// Bu widget kaydırılabilir alanın görünür kısmıyla kesişiyor mu.
  void _checkVisibility() {
    if (!mounted) return;
    final position = _scrollPosition;
    final box = context.findRenderObject();
    final viewport = position?.context.notificationContext?.findRenderObject();
    var onScreen = true;
    if (position != null &&
        position.hasViewportDimension &&
        box is RenderBox &&
        box.attached &&
        box.hasSize &&
        viewport is RenderBox &&
        viewport.attached) {
      final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
      onScreen = top < position.viewportDimension && top + box.size.height > 0;
    }
    if (onScreen == _onScreen) return;
    _onScreen = onScreen;
    _sync();
  }

  @override
  Widget build(BuildContext context) => _TfSpaceClockScope(
    clock: _motion ? _clock : null,
    motion: widget.motion,
    child: widget.child,
  );
}

/// Saati ve hareket kipini alt ağaca taşır. Saatin kendisi değişmez (aynı
/// nesne); yalnız hareket açılıp kapanınca (`null` ↔ saat) ya da kip
/// değişince bağımlılar bilgilendirilir.
class _TfSpaceClockScope extends InheritedWidget {
  const _TfSpaceClockScope({
    required this.clock,
    required this.motion,
    required super.child,
  });

  final ValueListenable<double>? clock;
  final TfSpaceMotion motion;

  @override
  bool updateShouldNotify(_TfSpaceClockScope oldWidget) =>
      oldWidget.clock != clock || oldWidget.motion != motion;
}
