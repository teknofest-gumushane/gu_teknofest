import 'dart:async';

import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';

/// Gecikmeli (`deferred as`) yüklenen rota ekranlarının ortak sarmalayıcısı.
///
/// Kütüphane yüklenirken [TfLoadingState], yükleme hata verirse tekrar deneme
/// butonlu [TfErrorState], yüklenince [builder] çıktısını gösterir (D-04).
class DeferredRouteView extends StatefulWidget {
  /// Gecikmeli rota görünümü oluşturur.
  const DeferredRouteView({
    required this.load,
    required this.builder,
    super.key,
  });

  /// Gecikmeli kütüphaneyi yükleyen işlev (ör. `auth_view.loadLibrary`).
  final Future<void> Function() load;

  /// Kütüphane yüklendikten sonra çizilecek ekran üreticisi.
  final WidgetBuilder builder;

  @override
  State<DeferredRouteView> createState() => _DeferredRouteViewState();
}

enum _DeferredLoadStatus { loading, loaded, failed }

class _DeferredRouteViewState extends State<DeferredRouteView> {
  _DeferredLoadStatus _status = _DeferredLoadStatus.loading;
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final attempt = ++_attempt;
    if (_status != _DeferredLoadStatus.loading) {
      setState(() => _status = _DeferredLoadStatus.loading);
    }
    try {
      await widget.load();
      if (!mounted || attempt != _attempt) return;
      setState(() => _status = _DeferredLoadStatus.loaded);
    } on Object catch (_) {
      if (!mounted || attempt != _attempt) return;
      setState(() => _status = _DeferredLoadStatus.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final surface = context.tf.colors.surface;
    return switch (_status) {
      _DeferredLoadStatus.loading => Scaffold(
        backgroundColor: surface,
        body: const TfLoadingState(),
      ),
      _DeferredLoadStatus.failed => Scaffold(
        backgroundColor: surface,
        body: TfErrorState(onRetry: () => unawaited(_load())),
      ),
      _DeferredLoadStatus.loaded => widget.builder(context),
    };
  }
}
