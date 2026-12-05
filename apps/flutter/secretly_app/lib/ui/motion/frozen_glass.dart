// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Застывшее стекло» (ТЗ PERF Э2, 04.12.2026).
///
/// Матовые острова шапки чата размывают ленту под собой каждый кадр, даже
/// когда под ними ничего не меняется, а кадры идут из-за другого (стикер
/// посреди ленты, «печатает», голосовое). Здесь размытие делается ОДИН раз
/// с готового снимка тела чата и рисуется картинкой, пока участок под
/// островами (с запасом на радиус размытия) не изменился.
///
/// Как узнаём «не изменился»: после отрисовки каждого кадра обходим дерево
/// слоёв тела чата. Нетронутые куски Flutter переиспользует как есть (тот же
/// слой, та же «картинка»), перерисованные — новые объекты. Сравнение с
/// прошлым кадром даёт прямоугольники перемен. Решение «живое или готовое»
/// принимается при сборке сцены ТОГО ЖЕ кадра (в `addToScene` слоя острова),
/// до того как кадр уйдёт на экран: устаревшего кадра не бывает.
///
/// Видимо одинаково:
/// * те же σ 24 и зеркальные края, что у живого размытия фона;
/// * только тёмная тема: в светлой перед первым островом рисуется внешняя
///   тень острова, она попадает в общий снимок группы — там живое;
/// * только острова одной группы ([BackdropFilter.grouped]) и все разом:
///   общий снимок группы берётся до первого острова, то есть это ровно тело
///   чата — то же, что снимаем мы;
/// * видео, сторонние виды, неизвестные слои, фильтры поверх — «меняется
///   всегда»: под островом стекло живое.
///
/// Откат: `kPerfFrozenGlass = false` (lib/perf/perf_switches.dart) или
/// `perf.frozen_glass_share = 0` в подписанном конфиге.
library;

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// σ размытия островов шапки чата (как в `_frostedHeaderIsland`).
const double kFrozenGlassSigma = 24;

/// Насколько далеко от острова перемена ещё видна в размытии: 3,5σ
/// (дальше вклад гауссианы < 0,05 %).
const double kFrozenGlassReach = kFrozenGlassSigma * 3.5;

/// Сколько кадров подряд участок под островами должен стоять, чтобы снять
/// тело чата.
const int kFrozenGlassStableFrames = 6;

/// Не чаще одного снимка за этот срок.
const Duration kFrozenGlassCaptureGap = Duration(milliseconds: 700);

/// Масштаб снимка: 1 логический пиксель. После размытия σ 24 мельче
/// деталей нет — увеличение обратно незаметно.
const double kFrozenGlassScale = 1.0;

/// Счётчик кадров: меняется раз в кадр (после отрисовки).
class _FrameClock {
  static int frame = 0;
  static bool _hooked = false;

  static void ensure() {
    if (_hooked) return;
    _hooked = true;
    SchedulerBinding.instance.addPersistentFrameCallback((_) => frame++);
  }
}

class _Leaf {
  _Leaf(this.picture, this.sig, this.rect);
  final Object? picture;
  final int sig;
  final Rect rect;
}

/// Один на экран чата: знает тело, острова, снимок.
class FrozenGlassController {
  FrozenGlassController({bool enabled = false, Color background = const Color(0xFF000000)})
    : _enabled = enabled,
      _background = background {
    _FrameClock.ensure();
  }

  bool _enabled;
  bool get enabled => _enabled;
  set enabled(bool v) {
    if (v == _enabled) return;
    _enabled = v;
    if (!v) _dropBaked();
  }

  Color _background;
  set background(Color v) {
    if (v == _background) return;
    _background = v;
    _dropBaked();
  }

  RenderFrozenGlassBody? _body;
  final Set<RenderFrozenGlassBackdrop> _islands = <RenderFrozenGlassBackdrop>{};

  /// Острова, которые этот кадр могут «застыть» (над телом, в группе).
  final Set<RenderFrozenGlassBackdrop> _managed = <RenderFrozenGlassBackdrop>{};

  int _evalFrame = -1;
  bool _frozen = false;
  Map<Layer, _Leaf> _prev = <Layer, _Leaf>{};
  bool _hasPrev = false;

  ui.Image? _baked;
  Size _bakedSize = Size.zero;

  /// Перемены с момента снимка; `null` — снимка нет.
  List<Rect>? _dirtySinceCapture;
  bool _dirtyGlobal = false;
  int _cleanFrames = 0;
  bool _capturing = false;
  int _captureGen = 0;
  int _lastCaptureMs = -1 << 40;
  bool _captureScheduled = false;

  /// Для тестов и журнала.
  @visibleForTesting
  bool get debugFrozen => _frozen;
  @visibleForTesting
  bool get debugHasBaked => _baked != null;
  @visibleForTesting
  static int debugCaptures = 0;

  void dispose() {
    _captureGen++;
    _dropBaked();
    _islands.clear();
    _managed.clear();
    _body = null;
  }

  void _dropBaked() {
    _baked?.dispose();
    _baked = null;
    _dirtySinceCapture = null;
    _dirtyGlobal = false;
    _frozen = false;
  }

  /// Решение на текущий кадр (один раз за кадр).
  bool _frozenForThisFrame() {
    if (_evalFrame == _FrameClock.frame) return _frozen;
    _evalFrame = _FrameClock.frame;
    _evaluate();
    return _frozen;
  }

  void _evaluate() {
    _frozen = false;
    final body = _body;
    final root = body?._offsetLayer;
    if (!_enabled || body == null || root == null || !body.attached || !body.hasSize) {
      _hasPrev = false;
      _prev = <Layer, _Leaf>{};
      _cleanFrames = 0;
      _managed.clear();
      return;
    }

    // 1. Где острова (в координатах тела). Острова внутри самого тела
    // (капли ввода) не наши: они на снимке и всегда живые.
    final bodyBounds = Offset.zero & body.size;
    final regions = <Rect>[];
    final managed = <RenderFrozenGlassBackdrop>[];
    var allFreezable = true;
    for (final island in _islands) {
      if (!island.attached || island._isInside(body)) continue;
      if (!island.hasSize || !island._freezable) {
        allFreezable = false;
        break;
      }
      final Rect r;
      try {
        r = MatrixUtils.transformRect(
          island.getTransformTo(body),
          Offset.zero & island.size,
        );
      } catch (_) {
        allFreezable = false;
        break;
      }
      // Остров должен лежать над телом: иначе под ним есть то, чего нет на
      // снимке.
      if (!bodyBounds.inflate(0.5).contains(r.topLeft) ||
          !bodyBounds.inflate(0.5).contains(r.bottomRight)) {
        allFreezable = false;
        break;
      }
      managed.add(island);
      regions.add(r.inflate(kFrozenGlassReach));
    }
    _managed
      ..clear()
      ..addAll(managed);
    if (!allFreezable || managed.isEmpty) {
      _hasPrev = false;
      _prev = <Layer, _Leaf>{};
      _cleanFrames = 0;
      if (_baked != null || _dirtySinceCapture != null) _dropBaked();
      return;
    }

    // 2. Перемены в теле чата с прошлого кадра.
    final next = <Layer, _Leaf>{};
    final changed = <Rect>[];
    final w = _Walk(next, changed, bodyBounds);
    w.visitChildren(root, null, 0, Offset.zero, 0);
    final global = w.global || !_hasPrev;
    if (_hasPrev) {
      for (final e in next.entries) {
        final old = _prev[e.key];
        final now = e.value;
        if (old == null) {
          changed.add(now.rect);
        } else if (!identical(old.picture, now.picture) || old.sig != now.sig) {
          changed.add(old.rect);
          changed.add(now.rect);
        }
      }
      for (final e in _prev.entries) {
        if (!next.containsKey(e.key)) changed.add(e.value.rect);
      }
    }
    // Размытие фона внутри тела (капли ввода) зависит от всего под ним.
    if (changed.isNotEmpty || global) {
      changed.addAll(w.backdrops);
    }
    _prev = next;
    _hasPrev = true;

    bool hits(Iterable<Rect> rects) {
      for (final c in rects) {
        for (final r in regions) {
          if (c.overlaps(r)) return true;
        }
      }
      return false;
    }

    final near = global || hits(changed);
    _cleanFrames = near ? 0 : _cleanFrames + 1;

    // 3. Копим перемены со снимка.
    final dirty = _dirtySinceCapture;
    if (dirty != null) {
      if (global) _dirtyGlobal = true;
      dirty.addAll(changed);
      if (dirty.length > 64) {
        var u = dirty.first;
        for (final r in dirty) {
          u = u.expandToInclude(r);
        }
        dirty
          ..clear()
          ..add(u);
      }
    }

    // 4. Готовое размытие годится?
    if (_baked != null && dirty != null) {
      if (_dirtyGlobal || hits(dirty) || _bakedSize != body.size) {
        _dropBaked();
      } else {
        _frozen = true;
      }
    }

    // 5. Снять тело, если участок стоит, а кадры идут.
    if (!_frozen &&
        _baked == null &&
        !_capturing &&
        !_captureScheduled &&
        _cleanFrames >= kFrozenGlassStableFrames) {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if (nowMs - _lastCaptureMs >= kFrozenGlassCaptureGap.inMilliseconds) {
        _captureScheduled = true;
        SchedulerBinding.instance.addPostFrameCallback((_) {
          _captureScheduled = false;
          _capture();
        });
      }
    }
  }

  /// Снимок тела ровно в состоянии только что показанного кадра: сцена для
  /// снимка собирается синхронно, до первого `await`.
  void _capture() {
    final body = _body;
    final root = body?._offsetLayer;
    if (!_enabled || body == null || root == null || !body.attached || !body.hasSize) {
      return;
    }
    _capturing = true;
    _lastCaptureMs = DateTime.now().millisecondsSinceEpoch;
    final gen = ++_captureGen;
    final size = body.size;
    final Future<ui.Image> raw;
    try {
      raw = root.toImage(Offset.zero & size, pixelRatio: kFrozenGlassScale);
    } catch (_) {
      _capturing = false;
      return;
    }
    // Всё, что поменяется после этой точки, — уже «после снимка».
    _baked?.dispose();
    _baked = null;
    _dirtySinceCapture = <Rect>[];
    _dirtyGlobal = false;
    debugCaptures++;
    final bg = _background;
    unawaited(() async {
      ui.Image? src;
      try {
        src = await raw;
        final rec = ui.PictureRecorder();
        final w = src.width;
        final h = src.height;
        final bounds = Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());
        final c = Canvas(rec, bounds);
        c.saveLayer(
          bounds,
          Paint()
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: kFrozenGlassSigma * kFrozenGlassScale,
              sigmaY: kFrozenGlassSigma * kFrozenGlassScale,
              // Живое размытие фона по краю экрана — зеркальное.
              tileMode: TileMode.mirror,
            ),
        );
        // Под телом — фон экрана (как у живого стекла).
        c.drawRect(bounds, Paint()..color = bg);
        c.drawImage(src, Offset.zero, Paint());
        c.restore();
        final pic = rec.endRecording();
        final blurred = await pic.toImage(w, h);
        pic.dispose();
        if (gen != _captureGen || _dirtySinceCapture == null) {
          blurred.dispose();
          return;
        }
        _baked?.dispose();
        _baked = blurred;
        _bakedSize = size;
      } catch (_) {
        if (gen == _captureGen) _dirtySinceCapture = null;
      } finally {
        src?.dispose();
        if (gen == _captureGen) _capturing = false;
      }
    }());
  }
}

/// Обход дерева слоёв тела: листья с подписью (картинка + положение +
/// эффекты сверху) и места, что меняются всегда.
class _Walk {
  _Walk(this.out, this.changed, this.bodyBounds);

  final Map<Layer, _Leaf> out;
  final List<Rect> changed;
  final Rect bodyBounds;
  final List<Rect> backdrops = <Rect>[];
  bool global = false;

  Rect _xf(Matrix4? m, Offset o, Rect r) {
    final s = r.shift(o);
    return m == null ? s : MatrixUtils.transformRect(m, s);
  }

  /// Возвращает границы поддерева (или `null`, если пусто).
  Rect? visitChildren(ContainerLayer parent, Matrix4? m, int mHash, Offset o, int sig) {
    Rect? union;
    for (Layer? c = parent.firstChild; c != null; c = c.nextSibling) {
      final r = _visit(c, m, mHash, o, sig);
      if (r != null) union = union == null ? r : union.expandToInclude(r);
    }
    return union;
  }

  Rect? _visit(Layer c, Matrix4? m, int mHash, Offset o, int sig) {
    if (c is PictureLayer) {
      final r = _xf(m, o, c.canvasBounds);
      out[c] = _Leaf(c.picture, Object.hash(sig, mHash, o.dx, o.dy), r);
      return r;
    }
    if (c is TextureLayer) {
      // Видео: каждый кадр новый.
      final r = _xf(m, o, c.rect);
      changed.add(r);
      return r;
    }
    if (c is! ContainerLayer) {
      // Сторонний вид, счётчик кадров и прочее — неизвестно что внутри.
      global = true;
      return bodyBounds;
    }
    if (c is TransformLayer) {
      final t = c.transform;
      final base = m == null ? Matrix4.identity() : m.clone();
      base.translateByDouble(o.dx + c.offset.dx, o.dy + c.offset.dy, 0, 1);
      if (t != null) base.multiply(t);
      final h = Object.hash(mHash, Object.hashAll(base.storage));
      return visitChildren(c, base, h, Offset.zero, sig);
    }
    if (c is OpacityLayer) {
      return visitChildren(c, m, mHash, o + c.offset, Object.hash(sig, 1, c.alpha));
    }
    if (c is ImageFilterLayer) {
      // Фильтр может сдвинуть или размазать рисунок куда угодно: перемена
      // любого листа внутри — перемена всего тела.
      final r = visitChildren(
        c,
        m,
        mHash,
        o + c.offset,
        Object.hash(sig, 2, c.imageFilter),
      );
      _widenSubtree(c);
      return r == null ? null : bodyBounds;
    }
    if (c is OffsetLayer && c.runtimeType == OffsetLayer) {
      return visitChildren(c, m, mHash, o + c.offset, sig);
    }
    if (c is ClipRectLayer) {
      return visitChildren(
        c,
        m,
        mHash,
        o,
        Object.hash(sig, 3, c.clipRect, c.clipBehavior),
      );
    }
    if (c is ClipRRectLayer) {
      return visitChildren(
        c,
        m,
        mHash,
        o,
        Object.hash(sig, 4, c.clipRRect, c.clipBehavior),
      );
    }
    if (c is ClipRSuperellipseLayer) {
      return visitChildren(
        c,
        m,
        mHash,
        o,
        Object.hash(sig, 5, c.clipRSuperellipse, c.clipBehavior),
      );
    }
    if (c is ClipPathLayer) {
      return visitChildren(
        c,
        m,
        mHash,
        o,
        Object.hash(sig, 6, identityHashCode(c.clipPath), c.clipBehavior),
      );
    }
    if (c is ColorFilterLayer) {
      return visitChildren(c, m, mHash, o, Object.hash(sig, 7, c.colorFilter));
    }
    if (c is ShaderMaskLayer) {
      return visitChildren(
        c,
        m,
        mHash,
        o,
        Object.hash(sig, 8, identityHashCode(c.shader), c.maskRect, c.blendMode),
      );
    }
    if (c is BackdropFilterLayer) {
      final r = visitChildren(
        c,
        m,
        mHash,
        o,
        Object.hash(sig, 9, c.filter, c.blendMode),
      );
      if (r != null) backdrops.add(r.inflate(kFrozenGlassReach));
      return r;
    }
    if (c is AnnotatedRegionLayer) {
      return visitChildren(c, m, mHash, o, sig);
    }
    if (c is LeaderLayer) {
      return visitChildren(c, m, mHash, o + c.offset, sig);
    }
    // FollowerLayer (положение считается при сборке сцены) и всё
    // незнакомое: «меняется всегда».
    global = true;
    visitChildren(c, m, mHash, o, sig);
    return bodyBounds;
  }

  /// Листья под фильтром: их прямоугольник — всё тело.
  void _widenSubtree(ContainerLayer c) {
    for (Layer? l = c.firstChild; l != null; l = l.nextSibling) {
      if (l is PictureLayer) {
        final leaf = out[l];
        if (leaf != null) out[l] = _Leaf(leaf.picture, leaf.sig, bodyBounds);
      } else if (l is ContainerLayer) {
        _widenSubtree(l);
      }
    }
  }
}

/// Даёт контроллер островам шапки и телу.
class FrozenGlassScope extends InheritedWidget {
  const FrozenGlassScope({super.key, required this.controller, required super.child});

  final FrozenGlassController controller;

  static FrozenGlassController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrozenGlassScope>()?.controller;

  @override
  bool updateShouldNotify(FrozenGlassScope oldWidget) =>
      oldWidget.controller != controller;
}

/// Тело чата: граница перерисовки, с которой снимаем фон островов.
class FrozenGlassBody extends SingleChildRenderObjectWidget {
  const FrozenGlassBody({super.key, required this.controller, super.child});

  final FrozenGlassController? controller;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderFrozenGlassBody(controller);

  @override
  void updateRenderObject(BuildContext context, RenderFrozenGlassBody renderObject) {
    renderObject.controller = controller;
  }
}

class RenderFrozenGlassBody extends RenderProxyBox {
  RenderFrozenGlassBody(this._controller);

  FrozenGlassController? _controller;
  set controller(FrozenGlassController? v) {
    if (v == _controller) return;
    if (_controller?._body == this) _controller!._body = null;
    _controller = v;
    if (attached) v?._body = this;
  }

  @override
  bool get isRepaintBoundary => true;

  OffsetLayer? get _offsetLayer {
    final l = layer;
    return l is OffsetLayer ? l : null;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _controller?._body = this;
  }

  @override
  void detach() {
    if (_controller?._body == this) _controller!._body = null;
    super.detach();
  }
}

/// Замена `BackdropFilter` острова: живое размытие или готовое — решается
/// при сборке каждого кадра.
class FrozenGlassBackdrop extends SingleChildRenderObjectWidget {
  const FrozenGlassBackdrop({
    super.key,
    required this.filter,
    this.grouped = false,
    this.freezable = true,
    super.child,
  });

  final ui.ImageFilter filter;
  final bool grouped;

  /// Можно ли этому острову «застывать» (тёмная тема, группа шапки).
  final bool freezable;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderFrozenGlassBackdrop(
    filter: filter,
    backdropKey: grouped ? BackdropGroup.of(context)?.backdropKey : null,
    controller: FrozenGlassScope.maybeOf(context),
    freezable: freezable && grouped,
  );

  @override
  void updateRenderObject(BuildContext context, RenderFrozenGlassBackdrop renderObject) {
    renderObject
      ..filter = filter
      ..backdropKey = grouped ? BackdropGroup.of(context)?.backdropKey : null
      ..controller = FrozenGlassScope.maybeOf(context)
      ..freezable = freezable && grouped;
  }
}

class RenderFrozenGlassBackdrop extends RenderProxyBox {
  RenderFrozenGlassBackdrop({
    required ui.ImageFilter filter,
    BackdropKey? backdropKey,
    FrozenGlassController? controller,
    bool freezable = true,
  }) : _filter = filter,
       _backdropKey = backdropKey,
       _controller = controller,
       _freezable = freezable;

  ui.ImageFilter _filter;
  set filter(ui.ImageFilter v) {
    if (v == _filter) return;
    _filter = v;
    markNeedsPaint();
  }

  BackdropKey? _backdropKey;
  set backdropKey(BackdropKey? v) {
    if (v == _backdropKey) return;
    _backdropKey = v;
    markNeedsPaint();
  }

  FrozenGlassController? _controller;
  set controller(FrozenGlassController? v) {
    if (v == _controller) return;
    _controller?._islands.remove(this);
    _controller = v;
    if (attached) v?._islands.add(this);
    markNeedsPaint();
  }

  bool _freezable;
  set freezable(bool v) {
    if (v == _freezable) return;
    _freezable = v;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _controller?._islands.add(this);
  }

  @override
  void detach() {
    _controller?._islands.remove(this);
    super.detach();
  }

  bool _isInside(RenderObject body) {
    for (RenderObject? p = parent; p != null; p = p.parent) {
      if (identical(p, body)) return true;
    }
    return false;
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    final cur = layer;
    final l = cur is _FrozenGlassLayer ? cur : _FrozenGlassLayer();
    l
      ..filter = _filter
      ..backdropKey = _backdropKey
      ..island = this
      ..paintOffset = offset;
    layer = l;
    context.pushLayer(l, super.paint, offset);
  }
}

/// Слой острова: каждый кадр выбирает живое размытие ([BackdropFilterLayer])
/// или готовую картинку.
class _FrozenGlassLayer extends BackdropFilterLayer {
  RenderFrozenGlassBackdrop? island;
  Offset paintOffset = Offset.zero;

  ui.Picture? _picture;
  ui.Image? _pictureImage;
  Rect? _pictureSrc;
  Rect? _pictureDst;

  @override
  bool get alwaysNeedsAddToScene => true;

  // Слой и так пересобирается каждый кадр: пометка «изменился» не нужна
  // (а проверка Flutter её для таких слоёв запрещает).
  @override
  void markNeedsAddToScene() {}

  @override
  void addToScene(ui.SceneBuilder builder) {
    final isl = island;
    final ctl = isl?._controller;
    final body = ctl?._body;
    if (isl != null &&
        ctl != null &&
        body != null &&
        isl.attached &&
        ctl._frozenForThisFrame() &&
        ctl._managed.contains(isl)) {
      final img = ctl._baked;
      if (img != null) {
        Rect? src;
        try {
          src = MatrixUtils.transformRect(
            isl.getTransformTo(body),
            Offset.zero & isl.size,
          );
        } catch (_) {
          src = null;
        }
        if (src != null) {
          final dst = paintOffset & isl.size;
          final s = Rect.fromLTRB(
            src.left * kFrozenGlassScale,
            src.top * kFrozenGlassScale,
            src.right * kFrozenGlassScale,
            src.bottom * kFrozenGlassScale,
          );
          if (_picture == null ||
              !identical(_pictureImage, img) ||
              _pictureSrc != s ||
              _pictureDst != dst) {
            _picture?.dispose();
            final rec = ui.PictureRecorder();
            Canvas(rec).drawImageRect(
              img,
              s,
              dst,
              Paint()..filterQuality = FilterQuality.medium,
            );
            _picture = rec.endRecording();
            _pictureImage = img;
            _pictureSrc = s;
            _pictureDst = dst;
          }
          final old = engineLayer;
          engineLayer = builder.pushOffset(
            0,
            0,
            oldLayer: old is ui.OffsetEngineLayer ? old : null,
          );
          builder.addPicture(Offset.zero, _picture!);
          addChildrenToScene(builder);
          builder.pop();
          return;
        }
      }
    }
    _picture?.dispose();
    _picture = null;
    _pictureImage = null;
    if (engineLayer is! ui.BackdropFilterEngineLayer?) engineLayer = null;
    super.addToScene(builder);
  }

  @override
  void dispose() {
    _picture?.dispose();
    _picture = null;
    super.dispose();
  }
}
