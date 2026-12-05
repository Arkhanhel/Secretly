// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:secretly_app/perf/perf_switches.dart';
import 'package:secretly_app/ui/widgets/app_background.dart';

/// Telegram-style edge fade for a scrolling list: the CONTENT dissolves to
/// transparent near the top and/or bottom of the viewport, revealing whatever
/// sits behind it — it does NOT paint any shading of its own. Wrap a scroll
/// view in this and (optionally) keep an existing top/bottom shading layer on
/// top; the two compose.
///
/// Mirrors the in-chat content fade (`_chatContentFadeShader` in
/// `chat_screen.dart`): a vertical transparent→opaque→opaque→transparent
/// gradient applied with [BlendMode.dstIn], so the child's alpha is multiplied
/// by the gradient. The top fade ends (content fully opaque) exactly at
/// [topFadeEndPx] from the top — pass the bottom edge of the header islands so
/// content dissolves behind them rather than in a band lower down.
class ContentEdgeFade extends StatelessWidget {
  const ContentEdgeFade({
    super.key,
    required this.child,
    this.topFadeEndPx = 0.0,
    this.bottomFadeFraction = 0.07,
  });

  final Widget child;

  /// Distance (px from the top of the viewport) at which the top fade reaches
  /// full opacity. `0` disables the top fade entirely (e.g. pages with a cover
  /// at the top, where the top must stay fully visible).
  final double topFadeEndPx;

  /// Fraction of the viewport height that fades out at the bottom. `0` disables
  /// the bottom fade.
  final double bottomFadeFraction;

  @override
  Widget build(BuildContext context) {
    final hasTop = topFadeEndPx > 0.0;
    final hasBottom = bottomFadeFraction > 0.0;
    if ((!hasTop && !hasBottom) || PerfOverrides.noEdgeFade) return child;
    // kPerfCheapFades: та же картинка без слоя — только поверх обычного
    // градиента страницы. Свой «Фон» из «Оформления» (пятна) — маской.
    final scope = AppBackground.scopeOf(context);
    final page = scope == null || scope.backdrop != null
        ? null
        : _cheapGradient(scope.gradient);
    return _EdgeFade(
      topFadeEndPx: topFadeEndPx,
      bottomFadeFraction: bottomFadeFraction,
      pageGradient: page,
      child: child,
    );
  }
}

/// Градиент страницы, который умеет шейдер: линейный, 2–4 точки, без поворота.
LinearGradient? _cheapGradient(Gradient g) {
  if (g is! LinearGradient) return null;
  if (g.colors.length < 2 || g.colors.length > 4) return null;
  if (g.transform != null || g.tileMode != TileMode.clamp) return null;
  if (g.stops != null && g.stops!.length != g.colors.length) return null;
  return g;
}

class _EdgeFade extends SingleChildRenderObjectWidget {
  const _EdgeFade({
    required this.topFadeEndPx,
    required this.bottomFadeFraction,
    required this.pageGradient,
    required super.child,
  });

  final double topFadeEndPx;
  final double bottomFadeFraction;
  final LinearGradient? pageGradient;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEdgeFade()
    ..topFadeEndPx = topFadeEndPx
    ..bottomFadeFraction = bottomFadeFraction
    ..pageGradient = pageGradient
    ..textDirection = Directionality.maybeOf(context);

  @override
  void updateRenderObject(BuildContext context, _RenderEdgeFade r) => r
    ..topFadeEndPx = topFadeEndPx
    ..bottomFadeFraction = bottomFadeFraction
    ..pageGradient = pageGradient
    ..textDirection = Directionality.maybeOf(context);
}

/// Затухание у краёв. Два пути с одной формой дерева (переключение не
/// пересоздаёт список):
///  * маска dstIn по всему списку — прежний путь, отдельный проход видеочипа;
///  * kPerfCheapFades: список рисуется как есть, а поверх полос затухания —
///    фон страницы с прозрачностью (1−α) одним шейдером. Фон ищется вверх по
///    дереву (ближайший DecoratedBox с тем же градиентом), его положение
///    относительно списка сверяется каждый кадр: страница может ехать
///    (переход, листание вкладок), а фон — стоять.
class _RenderEdgeFade extends RenderProxyBox {
  double _top = 0, _bottomFraction = 0;
  LinearGradient? _page;
  TextDirection? textDirection;

  set topFadeEndPx(double v) {
    if (v == _top) return;
    _top = v;
    markNeedsPaint();
  }

  set bottomFadeFraction(double v) {
    if (v == _bottomFraction) return;
    _bottomFraction = v;
    markNeedsPaint();
  }

  set pageGradient(LinearGradient? v) {
    if (v == _page) return;
    _page = v;
    markNeedsPaint();
  }

  // Своя граница перерисовки: сдвиг фона перерисовывает только список с
  // полосами, а не всю страницу.
  @override
  bool get isRepaintBoundary => true;

  final LayerHandle<ShaderMaskLayer> _mask = LayerHandle<ShaderMaskLayer>();
  ui.FragmentShader? _shader;

  // Что было нарисовано дешёвым путём: фон и его положение относительно нас.
  RenderDecoratedBox? _paintedBg;
  Gradient? _paintedGradient;
  Matrix4? _paintedTransform;
  Size? _paintedBgSize;

  // ---- общий шейдер и сверка положения раз в кадр ----
  static ui.FragmentProgram? _program;
  static bool _loading = false;
  static final Set<_RenderEdgeFade> _live = <_RenderEdgeFade>{};
  static bool _frameHook = false;

  static void _ensureProgram() {
    if (_program != null || _loading) return;
    _loading = true;
    ui.FragmentProgram.fromAsset('assets/shaders/edge_fade_backdrop.frag').then(
      (p) {
        _program = p;
        for (final r in _live) {
          r.markNeedsPaint();
        }
      },
      // Нет шейдера — остаётся маска.
      onError: (Object _) {},
    );
  }

  static void _onFrame(Duration _) {
    if (_live.isEmpty) return;
    for (final r in _live.toList()) {
      if (r.attached && r._paintedBg != null && r._moved()) {
        r.markNeedsPaint();
      }
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _live.add(this);
    if (!_frameHook) {
      _frameHook = true;
      SchedulerBinding.instance.addPersistentFrameCallback(_onFrame);
    }
  }

  @override
  void detach() {
    _live.remove(this);
    super.detach();
  }

  @override
  void dispose() {
    _mask.layer = null;
    _shader?.dispose();
    _shader = null;
    super.dispose();
  }

  RenderDecoratedBox? _findBackground() {
    final want = _page;
    if (want == null) return null;
    RenderObject? p = parent;
    while (p != null) {
      if (p is RenderDecoratedBox) {
        final d = p.decoration;
        if (d is BoxDecoration) {
          final g = d.gradient;
          // Тот же фон страницы (в том числе посреди смены темы: корневой
          // AnimatedContainer подмешивает цвета, но форма та же).
          if (g is LinearGradient &&
              g.colors.length == want.colors.length &&
              g.begin == want.begin &&
              g.end == want.end &&
              _cheapGradient(g) != null) {
            return p;
          }
        }
      }
      p = p.parent;
    }
    return null;
  }

  bool _moved() {
    final bg = _findBackground();
    if (!identical(bg, _paintedBg) || bg == null) return true;
    final d = bg.decoration;
    if (d is! BoxDecoration || d.gradient != _paintedGradient) return true;
    if (bg.size != _paintedBgSize) return true;
    return getTransformTo(bg) != _paintedTransform;
  }

  void _clearPainted() {
    _paintedBg = null;
    _paintedGradient = null;
    _paintedTransform = null;
    _paintedBgSize = null;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    final h = size.height <= 0 ? 1.0 : size.height;
    final hasTop = _top > 0.0;
    final hasBottom = _bottomFraction > 0.0;
    final topStop = hasTop ? (_top / h).clamp(0.02, 0.4).toDouble() : 0.0;
    final bottomStop = hasBottom
        ? (1.0 - _bottomFraction).clamp(0.5, 1.0).toDouble()
        : 1.0;

    if (perfCheapFades) _ensureProgram();
    final bg = perfCheapFades && _program != null ? _findBackground() : null;
    final bgDecoration = bg?.decoration;
    final bgGradient = bgDecoration is BoxDecoration
        ? bgDecoration.gradient
        : null;
    if (bg == null || bgGradient is! LinearGradient || !bg.hasSize) {
      _clearPainted();
      final layer = _mask.layer ??= ShaderMaskLayer();
      context.pushLayer(
        layer
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              hasTop ? Colors.transparent : Colors.white,
              Colors.white,
              Colors.white,
              hasBottom ? Colors.transparent : Colors.white,
            ],
            stops: [0.0, topStop, bottomStop, 1.0],
          ).createShader(Offset.zero & size)
          ..maskRect = offset & size
          ..blendMode = BlendMode.dstIn,
        super.paint,
        offset,
      );
      return;
    }
    _mask.layer = null;
    context.paintChild(child, offset);

    // Наши координаты → координаты фона (переход, листание — что угодно).
    final m = getTransformTo(bg);
    final q0 = MatrixUtils.transformPoint(m, Offset.zero);
    final qx = MatrixUtils.transformPoint(m, const Offset(1, 0)) - q0;
    final qy = MatrixUtils.transformPoint(m, const Offset(0, 1)) - q0;
    final bgRect = Offset.zero & bg.size;
    final b = bgGradient.begin.resolve(textDirection).withinRect(bgRect);
    final e = bgGradient.end.resolve(textDirection).withinRect(bgRect);
    final d = e - b;
    final dd = d.dx * d.dx + d.dy * d.dy;
    double dot(Offset u, Offset v) => u.dx * v.dx + u.dy * v.dy;
    final tx = dd == 0 ? 0.0 : dot(qx, d) / dd;
    final ty = dd == 0 ? 0.0 : dot(qy, d) / dd;
    final t0 = dd == 0 ? 0.0 : dot(q0 - b, d) / dd;

    final colors = bgGradient.colors;
    final n = colors.length;
    final stops =
        bgGradient.stops ?? List<double>.generate(n, (i) => i / (n - 1));
    final sh = _shader ??= _program!.fragmentShader();
    var i = 0;
    sh
      ..setFloat(i++, tx)
      ..setFloat(i++, ty)
      ..setFloat(i++, t0);
    for (var k = 0; k < 4; k++) {
      sh.setFloat(i++, k < n ? stops[k] : 1.0);
    }
    sh.setFloat(i++, n.toDouble());
    for (var k = 0; k < 4; k++) {
      final c = colors[k < n ? k : n - 1];
      sh
        ..setFloat(i++, c.r)
        ..setFloat(i++, c.g)
        ..setFloat(i++, c.b)
        ..setFloat(i++, c.a);
    }
    sh
      ..setFloat(i++, hasTop ? topStop * h : 0.0)
      ..setFloat(i++, hasBottom ? bottomStop * h : h)
      ..setFloat(i++, h);

    final canvas = context.canvas;
    final paint = Paint()..shader = sh;
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    if (hasTop) {
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, topStop * h), paint);
    }
    if (hasBottom) {
      canvas.drawRect(
        Rect.fromLTRB(0, bottomStop * h, size.width, h),
        paint,
      );
    }
    canvas.restore();

    _paintedBg = bg;
    _paintedGradient = bgGradient;
    _paintedTransform = m;
    _paintedBgSize = bg.size;
  }
}
