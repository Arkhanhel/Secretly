// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Нажатие на жидкое стекло, как у Telegram iOS 26 (движение v2,
/// docs/TZ_MOTION_TELEGRAM_2026-12.md, раздел 8).
///
/// Числа — из `GlassBackgroundComponent/Sources/TouchEffect.swift`:
/// * палец лёг — стекло ВЫРАСТАЕТ на 20 pt по длинной стороне (круг 44 pt —
///   ×1,45, капсула 120 pt — ×1,17), пружина «подъёма» m 1,36, k 568,
///   c 39,7 (ζ ≈ 0,71);
/// * палец ведут — стекло тянется за ним: по оси движения длиннее, поперёк
///   уже, само смещается до 24 pt, с мягким насыщением;
/// * внутри — радиальный блик от пальца, белый, α 0,1, проявляется 0,12 с,
///   гаснет 0,22 с;
/// * отпустил — «желе»: пружина m 2, k 460, c 21,8 (ζ ≈ 0,36), стекло
///   проскакивает размер и оседает.
///
/// Слушает касания через [Listener]: в борьбу жестов не вступает, нажатие
/// обрабатывает кнопка внутри. Внутри прокрутки палец, ушедший дальше
/// порога, снимает эффект (список не «мнёт» стекло).
///
/// Цена: `Transform` уже нарисованного стекла и блик-градиент только пока
/// палец на стекле; в покое — ровно [child] без слоёв. Компьютер, выключенное
/// движение v2 и «Уменьшить движение» — прежний отклик [fallback].
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';

/// Пружины `TouchEffect` Telegram — без пересчёта на массу 1.
abstract final class GlassTouchSprings {
  static const SpringDescription liftOn = SpringDescription(
    mass: 1.36,
    stiffness: 568.0,
    damping: 39.7,
  );
  static const SpringDescription liftOff = SpringDescription(
    mass: 2.0,
    stiffness: 460.0,
    damping: 21.8,
  );
}

/// Стеклянный остров. `PressFeedback`, обёрнутый прямо вокруг такого
/// острова, в движении v2 не сжимает его, а поднимает как стекло.
abstract interface class GlassSurface {
  ShapeBorder get glassShape;
}

/// Цель преобразования для состояния «палец на стекле» — перенос
/// `TouchEffect.currentTransform` один в один. Возвращает (sx, sy, dx, dy).
@visibleForTesting
(double, double, double, double) glassTouchTarget({
  required Size size,
  required bool tracking,
  Offset stretch = Offset.zero,
  double sizeIncrease = 20,
}) {
  if (!tracking) return (1, 1, 0, 0);
  final w = math.max(1.0, size.width);
  final h = math.max(1.0, size.height);
  final aspect = w / h;
  final base = w < h ? 1 + sizeIncrease / h : 1 + sizeIncrease / w;
  final ax = stretch.dx / aspect;
  final len = math.sqrt(ax * ax + stretch.dy * stretch.dy);
  if (len == 0) return (base, base, 0, 0);
  final nx = ax / len;
  final ny = stretch.dy / len;
  final k = -1.0 / ((len / h) / (5.0 * aspect) + 1.0) + 1.0;
  final extra = (h + 16.0 / aspect) / h - 1.0;
  final t = extra * k * aspect;
  const maxOffset = 24.0;
  if (nx.abs() > ny.abs()) {
    final d = nx.abs() - ny.abs();
    return (
      base * (1 + t * d),
      base / (1 + t * d),
      nx * maxOffset * k,
      ny * maxOffset * k,
    );
  }
  final d = ny.abs() - nx.abs();
  return (
    base / (1 + t * d),
    base * (1 + t * d),
    nx * maxOffset * k,
    ny * maxOffset * k,
  );
}

class GlassTouch extends StatefulWidget {
  const GlassTouch({
    super.key,
    required this.child,
    this.enabled = true,
    this.shape = const StadiumBorder(),
    this.highlight = true,
    this.sizeIncrease = 20,
    this.fallback,
    this.listen = true,
    this.link,
    this.follow = true,
  });

  final Widget child;
  final bool enabled;

  /// Форма стекла — по ней обрезается блик.
  final ShapeBorder shape;

  /// Радиальный блик от пальца.
  final bool highlight;

  /// На сколько pt стекло вырастает по длинной стороне (Telegram — 20).
  final double sizeIncrease;

  /// Чем обернуть [child], когда движение v2 не действует (например,
  /// прежний `PressFeedback`). `null` — просто [child].
  final Widget Function(Widget child)? fallback;

  /// `true` — остров сам ловит касания (весь остров — кнопка). `false` —
  /// остров только «отвечает» на нажатия кнопок внутри: их `PressFeedback`
  /// передаёт касание сюда ([maybeOf]). Так некнопочная часть острова
  /// (подпись, поле) не вздувается от случайного касания.
  final bool listen;

  /// Связь с соседним виджетом, который должен двигаться так же
  /// ([GlassTouchFollower]) — например, стекло острова, нарисованное
  /// отдельно от кнопки над ним.
  final GlassTouchLink? link;

  /// `true` — стекло тянется за пальцем. `false` — только вздувается и
  /// пружинит (поле ввода: палец там выделяет текст, а не тянет стекло);
  /// палец, ушедший дальше порога, опускает стекло.
  final bool follow;

  /// Действует ли эффект (телефон, движение v2 включено).
  static bool get active => motionV2Active;

  /// Остров со стеклом над [context], если движение v2 действует.
  /// `PressFeedback` внутри него не сжимается сам, а поднимает остров —
  /// как кнопка на стекле iOS 26.
  static GlassTouchHandle? maybeOf(BuildContext context) {
    if (!active) return null;
    return context.getInheritedWidgetOfExactType<GlassTouchScope>()?.handle;
  }

  @override
  State<GlassTouch> createState() => _GlassTouchState();
}

/// Чем кнопка внутри острова передаёт ему касание.
abstract interface class GlassTouchHandle {
  /// `false` — сейчас не принимает касания: кнопка жмётся как обычно.
  bool get acceptsPress;

  void pressDown(PointerDownEvent e);
  void pressMove(PointerMoveEvent e);
  void pressUp(PointerEvent e);

  /// Кнопку убрали или выключили посреди касания — опустить остров.
  void pressCancel();
}

/// Передаёт преобразование нажатого острова соседу ([GlassTouchFollower]).
class GlassTouchLink extends ChangeNotifier {
  _GlassTouchState? _leader;

  /// Текущее преобразование (вокруг центра).
  Matrix4 get transform => _leader?._matrix() ?? Matrix4.identity();

  void _tick() => notifyListeners();
}

/// Двигается вместе с [GlassTouch], у которого тот же [link]. Размер и
/// центр должны совпадать с ведущим (стекло острова под кнопкой).
class GlassTouchFollower extends StatelessWidget {
  const GlassTouchFollower({super.key, required this.link, required this.child});

  final GlassTouchLink link;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!GlassTouch.active) return child;
    return AnimatedBuilder(
      animation: link,
      child: child,
      builder: (context, child) => Transform(
        transform: link.transform,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

/// Даёт кнопкам внутри (`PressFeedback`) куда передать касание. Обычно
/// его ставит [GlassTouch]; свой обработчик — например, «линза» вкладок,
/// которая поднимается под пальцем вместо сжатия кнопки.
class GlassTouchScope extends InheritedWidget {
  const GlassTouchScope({super.key, required this.handle, required super.child});

  final GlassTouchHandle handle;

  @override
  bool updateShouldNotify(GlassTouchScope old) => old.handle != handle;
}

class _GlassTouchState extends State<GlassTouch>
    with TickerProviderStateMixin
    implements GlassTouchHandle {
  late final AnimationController _sx = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final AnimationController _sy = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final AnimationController _dx = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  late final AnimationController _dy = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 120),
    reverseDuration: const Duration(milliseconds: 220),
  );
  late final Listenable _all = Listenable.merge([_sx, _sy, _dx, _dy, _glow]);

  int? _pointer;
  Offset _downAt = Offset.zero;
  Offset _touch = Offset.zero;
  bool _inScroll = false;

  bool get _idle =>
      _pointer == null &&
      !_sx.isAnimating &&
      !_sy.isAnimating &&
      !_dx.isAnimating &&
      !_dy.isAnimating &&
      _glow.value == 0 &&
      _sx.value == 1 &&
      _sy.value == 1 &&
      _dx.value == 0 &&
      _dy.value == 0;

  @override
  void initState() {
    super.initState();
    _all.addListener(_notifyLink);
    widget.link?._leader = this;
  }

  void _notifyLink() => widget.link?._tick();

  Matrix4 _matrix() => _idle
      ? Matrix4.identity()
      : (Matrix4.identity()
          ..translateByDouble(_dx.value, _dy.value, 0, 1)
          ..scaleByDouble(_sx.value, _sy.value, 1, 1));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _inScroll = Scrollable.maybeOf(context) != null;
  }

  @override
  void didUpdateWidget(GlassTouch old) {
    super.didUpdateWidget(old);
    if (old.link != widget.link) {
      if (old.link?._leader == this) old.link!._leader = null;
      widget.link?._leader = this;
    }
    if (!widget.enabled && _pointer != null) _release();
  }

  @override
  void dispose() {
    if (widget.link?._leader == this) widget.link!._leader = null;
    _all.removeListener(_notifyLink);
    _sx.dispose();
    _sy.dispose();
    _dx.dispose();
    _dy.dispose();
    _glow.dispose();
    super.dispose();
  }

  // Размер запоминается при касании: «опустить» остров может понадобиться,
  // когда элемент уже уходит из дерева (тогда спрашивать его нельзя).
  Size _pressSize = const Size(44, 44);

  Size get _size {
    if (!mounted) return _pressSize;
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) _pressSize = box.size;
    return _pressSize;
  }

  void _drive(bool tracking, Offset stretch, SpringDescription spring) {
    final (sx, sy, dx, dy) = glassTouchTarget(
      size: _size,
      tracking: tracking,
      stretch: stretch,
      sizeIncrease: widget.sizeIncrease,
    );
    void go(AnimationController c, double target) {
      if (c.value == target && !c.isAnimating) return;
      c.animateWith(SpringSimulation(spring, c.value, target, c.velocity));
    }

    go(_sx, sx);
    go(_sy, sy);
    go(_dx, dx);
    go(_dy, dy);
    if (mounted) setState(() {});
  }

  Offset _local(Offset global) {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize ? box.globalToLocal(global) : global;
  }

  @override
  bool get acceptsPress => widget.enabled;

  @override
  void pressDown(PointerDownEvent e) => _down(e);

  @override
  void pressMove(PointerMoveEvent e) => _move(e);

  @override
  void pressUp(PointerEvent e) => _up(e);

  @override
  void pressCancel() {
    if (_pointer != null && mounted) _release();
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null || !widget.enabled) return;
    if (motionReduced(context)) return;
    _pointer = e.pointer;
    _downAt = e.position;
    _touch = _local(e.position);
    if (widget.highlight) _glow.forward();
    _drive(true, Offset.zero, GlassTouchSprings.liftOn);
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    final delta = e.position - _downAt;
    if ((_inScroll || !widget.follow) && delta.distance > kTouchSlop) {
      _release();
      return;
    }
    _touch = _local(e.position);
    _drive(true, delta, GlassTouchSprings.liftOn);
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _release();
  }

  void _release() {
    _pointer = null;
    _glow.reverse();
    _drive(false, Offset.zero, GlassTouchSprings.liftOff);
  }

  @override
  Widget build(BuildContext context) {
    if (!GlassTouch.active) {
      return widget.fallback?.call(widget.child) ?? widget.child;
    }
    // Форма дерева одна и та же в покое и при нажатии: иначе кнопка внутри
    // пересоздалась бы посреди касания и нажатие потерялось бы. В покое
    // Transform единичный (слоя нет), блик — пустая коробка.
    final body = AnimatedBuilder(
      animation: _all,
      child: widget.child,
      builder: (context, child) {
        final m = _matrix();
        final g = _glow.value;
        return Transform(
          transform: m,
          alignment: Alignment.center,
          child: Stack(
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              child!,
              Positioned.fill(
                child: g > 0 && widget.highlight
                    ? IgnorePointer(
                        child: ClipPath(
                          clipper: ShapeBorderClipper(shape: widget.shape),
                          child: CustomPaint(
                            painter: _GlowPainter(_touch, 0.1 * g),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
    final scoped = GlassTouchScope(handle: this, child: body);
    if (!widget.listen) return scoped;
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: scoped,
    );
  }
}

/// Радиальный блик `TouchEffect`: круг 300 pt, ядро до 0,5 радиуса — белый,
/// дальше спад по easeInOut до нуля.
class _GlowPainter extends CustomPainter {
  _GlowPainter(this.at, this.alpha);

  final Offset at;
  final double alpha;

  static final List<double> _stops = [
    0.0,
    for (var i = 0; i < 7; i++) 0.5 + 0.5 * i / 6,
  ];
  static final List<double> _levels = [
    1.0,
    for (var i = 0; i < 7; i++)
      0.5 * (1 - Curves.easeInOut.transform(i / 6)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (alpha <= 0) return;
    final colors = [
      for (final l in _levels)
        Color.fromRGBO(255, 255, 255, (l * alpha).clamp(0.0, 1.0)),
    ];
    canvas.drawCircle(
      at,
      150,
      Paint()
        ..shader = RadialGradient(colors: colors, stops: _stops).createShader(
          Rect.fromCircle(center: at, radius: 150),
        ),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.at != at || old.alpha != alpha;
}
