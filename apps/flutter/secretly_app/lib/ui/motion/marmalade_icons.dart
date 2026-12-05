// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Живые значки «Мармелад» (макет «Анимированные иконки приложения»,
/// направление 1b, 03.12.2026). Движение v2, docs/TZ_MOTION_TELEGRAM_2026-12.md,
/// § 11.
///
/// Каждый значок — набор частей на сетке 28×28 (линия 1,75, круглые концы),
/// у каждой части свои пружины `(отклик, отскок)`: `k = (2π/отклик)²`,
/// `c = 4π(1 − отскок)/отклик`. Отскок значков 0,35 × 1,35.
///
/// * **Разделы** (Чаты, Комнаты, Контакты): выбранный наливается «каплей»
///   изнутри контура, капля сплющивается по скорости, значок подпрыгивает;
///   на налитом — блик. Комнаты в поиске тают в крестик (слияние частей).
/// * **«+»** — две черты на своих пружинах, вторая отстаёт: «+» ↔ «×».
/// * **Шеврон** — середина ведёт, концы догоняют.
/// * **Категории скрепки** (Фото, Файл, Музыка, Опрос, Тема, Событие) —
///   у каждой своё движение по касанию.
/// * Любое касание — «желе»: значок приседает от нижней точки (14, 23).
///
/// Рисует один [CustomPainter]; кадры идут, только пока пружины двигаются.
/// «Уменьшить движение» — сразу конечное состояние, без колебаний.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart';

import 'motion.dart' show motionReduced;

/// Какой значок.
enum MarmaladeKind {
  chats,
  rooms,
  contacts,
  plus,
  chevron,
  media,
  files,
  music,
  poll,
  topic,
  event,

  /// «Назад» шапки: «<», при [MarmaladeIcon.open] плечи перетекают в «×»
  /// (выделение, 04.12.2026). Последним — номера прежних видов не сдвигаются.
  back,
}

/// Толщина линии на сетке 28.
const double kMarmaladeStroke = 1.75;

/// Отскок пружин значков: 0,39 × 1,35 («Мармелад» живее базового).
/// 04.12.2026, владелец: база 0,35 → 0,39 («чуть больше, чем сейчас»).
const double kMarmaladeBounce = 0.39 * 1.35;

// ── Пружина значка ───────────────────────────────────────────────────────────

/// Пружина «на языке Apple» с ручным шагом: кадры значка считаются пачкой
/// по 1/240 с, как в макете.
class MarmaladeSpring {
  MarmaladeSpring(double value, this.response, {double? bounce})
    : x = value,
      t = value,
      bounce = (bounce ?? kMarmaladeBounce).clamp(0.0, 0.9);

  double x;
  double v = 0;
  double t;
  final double response;
  final double bounce;

  void to(double target) => t = target;

  void snap(double value) {
    x = t = value;
    v = 0;
  }

  void kick(double dv) => v += dv;

  void step(double h) {
    final w = 2 * math.pi / response;
    final a = -w * w * (x - t) - 2 * (1 - bounce) * w * v;
    v += a * h;
    x += v * h;
  }

  bool get rest => (x - t).abs() < 2e-4 && v.abs() < 2e-3;

  void settle() {
    x = t;
    v = 0;
  }
}

// ── Разбор пути SVG ─────────────────────────────────────────────────────────

final RegExp _svgToken = RegExp(
  r'[MmLlHhVvCcSsQqAaZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?',
);

/// Путь из строки SVG (`M L H V C S Q A Z`, заглавные и строчные).
@visibleForTesting
Path marmaladePath(String d) {
  final tokens = _svgToken.allMatches(d).map((m) => m.group(0)!).toList();
  final p = Path();
  var i = 0;
  var cmd = '';
  double cx = 0, cy = 0, sx = 0, sy = 0;
  double? qx, qy; // прошлая управляющая точка для S
  bool isCmd(String s) => RegExp(r'^[A-Za-z]$').hasMatch(s);
  double n() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (isCmd(tokens[i])) {
      cmd = tokens[i++];
    } else if (cmd == 'M') {
      cmd = 'L';
    } else if (cmd == 'm') {
      cmd = 'l';
    }
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? cx : 0.0, oy = rel ? cy : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        cx = ox + n();
        cy = oy + n();
        sx = cx;
        sy = cy;
        p.moveTo(cx, cy);
        qx = qy = null;
      case 'L':
        cx = ox + n();
        cy = oy + n();
        p.lineTo(cx, cy);
        qx = qy = null;
      case 'H':
        cx = ox + n();
        p.lineTo(cx, cy);
        qx = qy = null;
      case 'V':
        cy = oy + n();
        p.lineTo(cx, cy);
        qx = qy = null;
      case 'C':
        final x1 = ox + n(), y1 = oy + n();
        final x2 = ox + n(), y2 = oy + n();
        cx = ox + n();
        cy = oy + n();
        p.cubicTo(x1, y1, x2, y2, cx, cy);
        qx = x2;
        qy = y2;
      case 'S':
        final x1 = qx == null ? cx : 2 * cx - qx;
        final y1 = qy == null ? cy : 2 * cy - qy;
        final x2 = ox + n(), y2 = oy + n();
        cx = ox + n();
        cy = oy + n();
        p.cubicTo(x1, y1, x2, y2, cx, cy);
        qx = x2;
        qy = y2;
      case 'Q':
        final x1 = ox + n(), y1 = oy + n();
        cx = ox + n();
        cy = oy + n();
        p.quadraticBezierTo(x1, y1, cx, cy);
        qx = qy = null;
      case 'A':
        final rx = n(), ry = n(), rot = n();
        final large = n() != 0, sweep = n() != 0;
        cx = ox + n();
        cy = oy + n();
        p.arcToPoint(
          Offset(cx, cy),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
        qx = qy = null;
      case 'Z':
        p.close();
        cx = sx;
        cy = sy;
        qx = qy = null;
      default:
        i++;
    }
  }
  return p;
}

Path _circle(double cx, double cy, double r) =>
    Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));

Path _rr(double x, double y, double w, double h, double r) => Path()
  ..addRRect(RRect.fromLTRBR(x, y, x + w, y + h, Radius.circular(r)));

/// Плечи человечка: купол из двух кубических дуг и скруглённое дно.
Path _body(double cx, double yb, double hw, double h, double rr) {
  final x0 = cx - hw, x1 = cx + hw, yt = yb - h;
  return Path()
    ..moveTo(x0, yb)
    ..cubicTo(x0, yb - h * 0.62, cx - hw * 0.56, yt, cx, yt)
    ..cubicTo(cx + hw * 0.56, yt, x1, yb - h * 0.62, x1, yb)
    ..quadraticBezierTo(x1, yb + rr, x1 - rr, yb + rr)
    ..lineTo(x0 + rr, yb + rr)
    ..quadraticBezierTo(x0, yb + rr, x0, yb)
    ..close();
}

/// Часть контура до доли [t] длины (линия «рисуется»).
Path _drawn(Path path, double t) {
  if (t >= 0.999) return path;
  final out = Path();
  final metrics = path.computeMetrics().toList();
  final total = metrics.fold<double>(0, (s, m) => s + m.length);
  var left = total * t;
  for (final m in metrics) {
    if (left <= 0) break;
    out.addPath(m.extractPath(0, math.min(left, m.length)), Offset.zero);
    left -= m.length;
  }
  return out;
}

// ── Значки разделов (Чаты, Комнаты, Контакты) ───────────────────────────────

class _TabPart {
  _TabPart(this.path, this.ax, this.ay, {this.front = false});
  final Path path;
  final double ax, ay;
  final bool front;
}

class _TabGeo {
  _TabGeo(this.parts, this.glint);
  final List<_TabPart> parts;
  final Path glint;
}

final Map<MarmaladeKind, _TabGeo> _tabGeo = {
  MarmaladeKind.chats: _TabGeo([
    _TabPart(
      marmaladePath(
        'M12.5 7c4.7 0 8.5 3 8.5 7s-3.8 7-8.5 7c-1.1 0-2.2-.2-3.1-.5-1 .9-2.6 '
        '1.7-4.6 1.6.9-.7 1.5-1.7 1.6-2.9C5.1 18.9 4 16.6 4 14c0-4 3.8-7 '
        '8.5-7z',
      ),
      12.5,
      14,
      front: true,
    ),
    _TabPart(
      marmaladePath(
        'M17.5 4.5c3.9 0 7 2.5 7 5.7 0 1.6-.8 3.1-2.1 4.1.1 1 .6 1.9 1.3 '
        '2.5-1.6.1-2.9-.5-3.8-1.2-.8.2-1.6.3-2.4.3-3.9 0-7-2.6-7-5.7s3.1-5.7 '
        '7-5.7z',
      ),
      17.5,
      10.2,
    ),
  ], marmaladePath('M7.6 11.6c.7-1.2 1.9-2.1 3.3-2.5')),
  MarmaladeKind.rooms: _TabGeo([
    _TabPart(_circle(14, 9.3, 3.9), 14, 9.3, front: true),
    _TabPart(_body(14, 22, 6.6, 5, 1.2), 14, 19.6, front: true),
    _TabPart(_circle(5.7, 11.3, 2.9), 5.7, 11.3),
    _TabPart(_circle(22.3, 11.3, 2.9), 22.3, 11.3),
    _TabPart(_body(5.6, 20.6, 4.3, 3.6, 1), 5.6, 19),
    _TabPart(_body(22.4, 20.6, 4.3, 3.6, 1), 22.4, 19),
  ], marmaladePath('M11.7 9.2c.2-1 .8-1.8 1.7-2.2')),
  MarmaladeKind.contacts: _TabGeo([
    _TabPart(_circle(10.8, 9.2, 4), 10.8, 9.2, front: true),
    _TabPart(_body(10.8, 22, 7, 5.3, 1.2), 10.8, 19.4, front: true),
    _TabPart(_circle(19.3, 8.6, 3.2), 19.3, 8.6),
    _TabPart(_body(19.8, 20.2, 5, 4.4, 1), 19.8, 18.4),
  ], marmaladePath('M8.5 9.1c.2-1 .8-1.8 1.7-2.3')),
};

// ── Значки скрепки ──────────────────────────────────────────────────────────

class _Part {
  _Part(
    this.path, {
    this.fill = false,
    this.w = 1,
    this.dash = false,
    this.o = const Offset(14, 14),
  });
  final Path path;
  final bool fill;
  final double w;
  final bool dash;
  final Offset o;
}

/// Положение части на кадре.
class _Pose {
  const _Pose({
    this.tx = 0,
    this.ty = 0,
    this.r = 0,
    this.s = 1,
    this.sx = 1,
    this.sy = 1,
    this.o,
    this.draw,
  });
  final double tx, ty, r, s, sx, sy;
  final Offset? o;
  final double? draw;

  _Pose copyWith({double? ty}) => _Pose(
    tx: tx,
    ty: ty ?? this.ty,
    r: r,
    s: s,
    sx: sx,
    sy: sy,
    o: o,
    draw: draw,
  );
}

typedef _Springs = Map<String, MarmaladeSpring>;

class _Glyph {
  _Glyph({
    required this.parts,
    required this.springs,
    required this.tap,
    required this.pose,
  });
  final List<_Part> parts;

  /// Имя → (отклик, начальное значение).
  final Map<String, (double, double)> springs;
  final void Function(_Springs s, _Later later) tap;
  final List<_Pose> Function(_Springs s) pose;
}

/// Отложенный толчок пружины (вторая нота в «Музыке»).
typedef _Later = void Function(double seconds, String spring, double dv);

final Map<MarmaladeKind, _Glyph> _glyphs = {
  MarmaladeKind.media: _Glyph(
    parts: [
      _Part(_rr(4.5, 6, 19, 16, 4.5)),
      _Part(_circle(10.6, 11.4, 1.9), fill: true, w: 0.6),
      _Part(
        marmaladePath(
          'M5.2 20.4l5-5c.8-.8 2-.8 2.8 0l2.6 2.6 1.4-1.4c.8-.8 2-.8 2.8 0'
          'l3.4 3.4',
        ),
      ),
    ],
    springs: {'sun': (0.42, 0), 'm': (0.4, 1)},
    tap: (s, _) {
      s['sun']!
        ..snap(5)
        ..to(0);
      s['m']!
        ..snap(0.35)
        ..to(1);
    },
    pose: (s) => [
      const _Pose(),
      _Pose(ty: s['sun']!.x),
      _Pose(sy: s['m']!.x, o: const Offset(14, 21)),
    ],
  ),
  MarmaladeKind.files: _Glyph(
    parts: [
      _Part(
        marmaladePath(
          'M9 4.8h6.4c.7 0 1.3.3 1.8.7l4.5 4.5c.5.5.7 1.1.7 1.8v9.9c0 1.4-1.1 '
          '2.5-2.5 2.5H9c-1.4 0-2.5-1.1-2.5-2.5V7.3c0-1.4 1.1-2.5 2.5-2.5z',
        ),
      ),
      _Part(
        marmaladePath('M15.8 5v3.8c0 .9.7 1.6 1.6 1.6h3.8'),
        o: const Offset(21, 5.4),
      ),
      _Part(marmaladePath('M10.3 15h7.4'), dash: true),
      _Part(marmaladePath('M10.3 18.6h4.6'), dash: true),
    ],
    springs: {'fo': (0.38, 1), 'l1': (0.36, 1), 'l2': (0.52, 1)},
    tap: (s, _) {
      for (final k in const ['fo', 'l1', 'l2']) {
        s[k]!
          ..snap(0)
          ..to(1);
      }
    },
    pose: (s) => [
      const _Pose(),
      _Pose(s: s['fo']!.x),
      _Pose(draw: s['l1']!.x),
      _Pose(draw: s['l2']!.x),
    ],
  ),
  MarmaladeKind.music: _Glyph(
    parts: [
      _Part(
        marmaladePath(
          'M11.2 20V8.4c0-.6.4-1.1 1-1.3l7.6-2.2c.7-.2 1.4.3 1.4 1v11.3',
        ),
      ),
      _Part(
        marmaladePath(
          'M8.6 17.6c1.5 0 2.6 1 2.6 2.4s-1.2 2.4-2.7 2.4S5.9 21.4 5.9 20s1.2-2.4 '
          '2.7-2.4z',
        ),
        fill: true,
        w: 0.7,
      ),
      _Part(
        marmaladePath(
          'M18.6 14.8c1.5 0 2.6 1 2.6 2.4s-1.2 2.4-2.7 2.4-2.6-1-2.6-2.4 '
          '1.2-2.4 2.7-2.4z',
        ),
        fill: true,
        w: 0.7,
      ),
    ],
    springs: {'h': (0.42, 0), 'r': (0.55, 0), 'a': (0.34, 0), 'b': (0.4, 0)},
    tap: (s, later) {
      s['h']!.kick(-95);
      s['r']!.kick(220);
      s['a']!.kick(-50);
      later(0.08, 'b', -50);
    },
    pose: (s) {
      final g = _Pose(
        ty: s['h']!.x,
        r: s['r']!.x,
        o: const Offset(14, 21),
      );
      return [
        g,
        g.copyWith(ty: s['h']!.x + s['a']!.x),
        g.copyWith(ty: s['h']!.x + s['b']!.x),
      ];
    },
  ),
  MarmaladeKind.poll: _Glyph(
    parts: [
      _Part(_rr(5.6, 13.4, 4, 9.4, 2)),
      _Part(_rr(12, 5.6, 4, 17.2, 2)),
      _Part(_rr(18.4, 9.8, 4, 13, 2)),
    ],
    springs: {'a': (0.36, 1), 'b': (0.44, 1), 'c': (0.52, 1)},
    tap: (s, _) {
      for (final k in const ['a', 'b', 'c']) {
        s[k]!
          ..snap(0.2)
          ..to(1);
      }
    },
    pose: (s) => [
      for (final k in const ['a', 'b', 'c'])
        _Pose(sy: s[k]!.x, o: const Offset(14, 22.8)),
    ],
  ),
  MarmaladeKind.topic: _Glyph(
    parts: [
      _Part(marmaladePath('M12.2 5.4 10.2 22.6'), dash: true),
      _Part(marmaladePath('M18.8 5.4 16.8 22.6'), dash: true),
      _Part(marmaladePath('M6.6 11h16'), dash: true),
      _Part(marmaladePath('M5.4 17h16'), dash: true),
    ],
    springs: {'a': (0.34, 1), 'b': (0.42, 1), 'c': (0.5, 1), 'd': (0.58, 1)},
    tap: (s, _) {
      for (final k in const ['a', 'b', 'c', 'd']) {
        s[k]!
          ..snap(0)
          ..to(1);
      }
    },
    pose: (s) => [
      for (final k in const ['a', 'b', 'c', 'd']) _Pose(draw: s[k]!.x),
    ],
  ),
  MarmaladeKind.event: _Glyph(
    parts: [
      _Part(_rr(4.8, 7, 18.4, 16, 4.4)),
      _Part(marmaladePath('M10.4 4.6v4.4')),
      _Part(marmaladePath('M17.6 4.6v4.4')),
      _Part(marmaladePath('M5.2 12.4h17.6')),
      _Part(_rr(15.2, 15.6, 3.8, 3.8, 1.3), fill: true, w: 0.5),
    ],
    springs: {'ring': (0.36, 0), 'dot': (0.42, 1)},
    tap: (s, _) {
      s['ring']!.kick(-75);
      s['dot']!
        ..snap(0)
        ..to(1);
    },
    pose: (s) => [
      const _Pose(),
      _Pose(ty: s['ring']!.x),
      _Pose(ty: s['ring']!.x),
      const _Pose(),
      _Pose(s: s['dot']!.x, o: const Offset(17.1, 17.5)),
    ],
  ),
};

bool _isTabKind(MarmaladeKind k) =>
    k == MarmaladeKind.chats ||
    k == MarmaladeKind.rooms ||
    k == MarmaladeKind.contacts;

// ── Касание ─────────────────────────────────────────────────────────────────

/// Область кнопки: короткое касание где угодно в ней «встряхивает» значки
/// [MarmaladeIcon] внутри. Касания не перехватывает.
class MarmaladeTapArea extends StatefulWidget {
  const MarmaladeTapArea({super.key, required this.child});

  final Widget child;

  /// Касания области (без подписки на перестройку).
  static Listenable? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_MarmaladeTapScope>()?.taps;

  @override
  State<MarmaladeTapArea> createState() => _MarmaladeTapAreaState();
}

class _TapNotifier extends ChangeNotifier {
  void fire() => notifyListeners();
}

class _MarmaladeTapAreaState extends State<MarmaladeTapArea> {
  final _TapNotifier _taps = _TapNotifier();
  int? _pointer;
  Offset _down = Offset.zero;

  @override
  void dispose() {
    _taps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (e) {
      _pointer = e.pointer;
      _down = e.position;
    },
    onPointerUp: (e) {
      if (e.pointer != _pointer) return;
      _pointer = null;
      if ((e.position - _down).distance <= kTouchSlop) _taps.fire();
    },
    onPointerCancel: (_) => _pointer = null,
    child: _MarmaladeTapScope(taps: _taps, child: widget.child),
  );
}

class _MarmaladeTapScope extends InheritedWidget {
  const _MarmaladeTapScope({required this.taps, required super.child});

  final _TapNotifier taps;

  @override
  bool updateShouldNotify(_MarmaladeTapScope old) => taps != old.taps;
}

// ── Виджет ──────────────────────────────────────────────────────────────────

/// Живой значок «Мармелад».
///
/// [filled] — раздел выбран (налит). [cancel] — Комнаты в поиске (крестик).
/// [open] — «+» повёрнут в «×», шеврон вывернут. Касание — через
/// [MarmaladeTapArea] вокруг кнопки.
class MarmaladeIcon extends StatefulWidget {
  const MarmaladeIcon(
    this.kind, {
    super.key,
    required this.size,
    required this.color,
    this.filled = false,
    this.cancel = false,
    this.open = false,
    this.cancelColor,
    this.strokeScale = 1,
    this.animateIn = false,
  });

  final MarmaladeKind kind;
  final double size;
  final Color color;
  final bool filled;
  final bool cancel;
  final bool open;

  /// Цвет крестика в поиске (по умолчанию [color]).
  final Color? cancelColor;

  /// Множитель толщины линии (шеврон в шапке — 2,1).
  final double strokeScale;

  /// Только «плюс» и «назад»: при появлении прийти в [open] из
  /// противоположного вида пружиной (крестик выделения рождается из «+»
  /// или «<»), а не стоять сразу.
  final bool animateIn;

  @override
  State<MarmaladeIcon> createState() => MarmaladeIconState();
}

@visibleForTesting
class MarmaladeIconState extends State<MarmaladeIcon>
    with SingleTickerProviderStateMixin {
  final _Springs _s = {};
  final List<(double, String, double)> _later = [];
  final _Frame _frame = _Frame();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _clock = 0;
  Listenable? _taps;

  /// Пружины значка — для проверок.
  @visibleForTesting
  Map<String, MarmaladeSpring> get springs => _s;

  /// Идут ли кадры.
  @visibleForTesting
  bool get ticking => _ticker.isActive;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    final k = widget.kind;
    _s['j'] = MarmaladeSpring(1, 0.36);
    if (_isTabKind(k)) {
      _s['fill'] = MarmaladeSpring(widget.filled ? 1 : 0, 0.5);
      _s['pop'] = MarmaladeSpring(1, 0.34);
      _s['x'] = MarmaladeSpring(widget.cancel ? 1 : 0, 0.46 * 1.2);
    } else if (k == MarmaladeKind.plus || k == MarmaladeKind.back) {
      final r = k == MarmaladeKind.back ? 0.36 : 0.4;
      final end = widget.open ? 1.0 : 0.0;
      final from = widget.animateIn ? 1 - end : end;
      _s['a1'] = MarmaladeSpring(from, r)..to(end);
      _s['a2'] = MarmaladeSpring(from, r * 1.2 + 0.04)..to(end);
      if (widget.animateIn) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _wake();
        });
      }
    } else if (k == MarmaladeKind.chevron) {
      _s['e'] = MarmaladeSpring(widget.open ? 17 : 11, 0.5 * 1.2);
      _s['m'] = MarmaladeSpring(widget.open ? 11 : 17, 0.32);
    } else {
      final g = _glyphs[k]!;
      g.springs.forEach((name, d) => _s[name] = MarmaladeSpring(d.$2, d.$1));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final taps = MarmaladeTapArea.maybeOf(context);
    if (taps != _taps) {
      _taps?.removeListener(tap);
      _taps = taps?..addListener(tap);
    }
  }

  @override
  void didUpdateWidget(covariant MarmaladeIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget;
    var moved = false;
    if (_isTabKind(widget.kind)) {
      if (old.filled != widget.filled) {
        _s['fill']!.to(widget.filled ? 1 : 0);
        if (widget.filled) _s['pop']!.kick(3.2);
        moved = true;
      }
      if (old.cancel != widget.cancel) {
        _s['x']!.to(widget.cancel ? 1 : 0);
        moved = true;
      }
    } else if (old.open != widget.open) {
      if (widget.kind == MarmaladeKind.plus ||
          widget.kind == MarmaladeKind.back) {
        _s['a1']!.to(widget.open ? 1 : 0);
        _s['a2']!.to(widget.open ? 1 : 0);
        moved = true;
      } else if (widget.kind == MarmaladeKind.chevron) {
        _s['e']!.to(widget.open ? 17 : 11);
        _s['m']!.to(widget.open ? 11 : 17);
        moved = true;
      }
    }
    if (moved) _wake();
  }

  /// Касание: «желе» и движение самого значка.
  void tap() {
    if (!mounted) return;
    _s['j']!.kick(-3.2);
    final g = _glyphs[widget.kind];
    if (g != null) {
      g.tap(_s, (sec, name, dv) => _later.add((_clock + sec, name, dv)));
    }
    _wake();
  }

  void _wake() {
    if (motionReduced(context)) {
      for (final s in _s.values) {
        s.settle();
      }
      _later.clear();
      _ticker.stop();
      _frame.ping();
      return;
    }
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = elapsed;
    _clock += dt;
    for (var i = _later.length - 1; i >= 0; i--) {
      final (at, name, dv) = _later[i];
      if (_clock >= at) {
        _s[name]?.kick(dv);
        _later.removeAt(i);
      }
    }
    final n = math.max(1, (dt * 240).ceil());
    final h = dt / n;
    var any = _later.isNotEmpty;
    for (final s in _s.values) {
      if (s.rest) {
        s.settle();
        continue;
      }
      any = true;
      for (var i = 0; i < n; i++) {
        s.step(h);
      }
    }
    _frame.ping();
    if (!any) _ticker.stop();
  }

  @override
  void dispose() {
    _taps?.removeListener(tap);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: CustomPaint(painter: _MarmaladePainter(this)),
  );
}

class _Frame extends ChangeNotifier {
  void ping() => notifyListeners();
}

double _c01(double x) => x.clamp(0.0, 1.0);

class _MarmaladePainter extends CustomPainter {
  _MarmaladePainter(this.s) : super(repaint: s._frame);

  final MarmaladeIconState s;

  @override
  void paint(Canvas canvas, Size size) {
    final w = s.widget;
    final k = size.shortestSide / 28;
    canvas.save();
    canvas.translate(
      (size.width - 28 * k) / 2,
      (size.height - 28 * k) / 2,
    );
    canvas.scale(k);
    // «Желе»: приседание от нижней точки.
    final j = s._s['j']!.x;
    canvas.translate(14, 23);
    canvas.scale(math.max(0, 1 + (1 - j) * 0.65), math.max(0, j));
    canvas.translate(-14, -23);
    switch (w.kind) {
      case MarmaladeKind.chats:
      case MarmaladeKind.rooms:
      case MarmaladeKind.contacts:
        _paintTab(canvas, w);
      case MarmaladeKind.plus:
        _paintPlus(canvas, w);
      case MarmaladeKind.chevron:
        _paintChevron(canvas, w);
      case MarmaladeKind.back:
        _paintBack(canvas, w);
      default:
        _paintGlyph(canvas, w, _glyphs[w.kind]!);
    }
    canvas.restore();
  }

  Paint _stroke(Color c, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = c
    ..isAntiAlias = true;

  void _paintTab(Canvas canvas, MarmaladeIcon w) {
    final geo = _tabGeo[w.kind]!;
    final fill = s._s['fill']!, pop = s._s['pop']!, xs = s._s['x']!;
    final f = fill.x, fv = fill.v;
    final xm = w.kind == MarmaladeKind.rooms ? xs.x : 0.0;
    final melt = math.sin(math.pi * _c01(xm));
    final q = math.max(0.0, math.max(f, melt * 1.1));
    final sw = kMarmaladeStroke * (1 + melt * 1.2);
    final color = w.cancelColor == null
        ? w.color
        : Color.lerp(w.color, w.cancelColor, _c01(xm))!;

    // Сплющивание по скорости заливки и подскок.
    final kq = (fv * 0.035).clamp(-0.16, 0.16);
    final sx = pop.x * (1 - kq * 0.45), sy = pop.x * (1 + kq * 0.6);
    canvas.save();
    canvas.translate(14, 23);
    canvas.scale(math.max(0, sx), math.max(0, sy));
    canvas.translate(-14, -23);

    // Слияние частей, пока Комнаты тают в крестик.
    final goo = 1.05 * melt;
    if (goo > 0.03) {
      canvas.saveLayer(
        const Rect.fromLTRB(-14, -14, 42, 42),
        Paint()
          ..imageFilter = ui.ImageFilter.compose(
            outer: const ColorFilter.matrix(<double>[
              1, 0, 0, 0, 0, //
              0, 1, 0, 0, 0, //
              0, 0, 1, 0, 0, //
              0, 0, 0, 18, -7 * 255, //
            ]),
            inner: ui.ImageFilter.blur(sigmaX: goo, sigmaY: goo),
          ),
      );
    }

    canvas.save();
    if (xm != 0) {
      canvas.translate(14, 14);
      canvas.rotate(-math.pi / 2 * xm);
      canvas.translate(-14, -14);
    }
    final fronts = [
      for (final p in geo.parts)
        if (p.front) p.path,
    ];
    final strokePaint = _stroke(color, sw);
    final floodPaint = Paint()
      ..color = color
      ..isAntiAlias = true;
    final r = 13 * math.pow(q, 1.15).toDouble();
    final kf = (fv * 0.06).clamp(-0.4, 0.4);
    // Задние части — потом передние: передние вырезают зазор в задних.
    for (final front in const [false, true]) {
      for (final p in geo.parts) {
        if (p.front != front) continue;
        canvas.save();
        if (xm != 0) {
          final sc = math.max(0.0, 1 - xm);
          final m = xm.clamp(0.0, 1.15) * 0.92;
          canvas.translate((14 - p.ax) * m, (14 - p.ay) * m);
          canvas.translate(p.ax, p.ay);
          canvas.scale(sc);
          canvas.translate(-p.ax, -p.ay);
        }
        if (!front) {
          canvas.saveLayer(const Rect.fromLTRB(-14, -14, 42, 42), Paint());
        }
        if (q > 0.001) {
          canvas.save();
          canvas.clipPath(p.path);
          final cy = p.ay - (1 - math.min(1.0, q)) * 9;
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(p.ax, cy),
              width: 2 * math.max(0.0, r * (1 - kf * 0.5)),
              height: 2 * math.max(0.0, r * (1 + kf)),
            ),
            floodPaint,
          );
          canvas.restore();
        }
        canvas.drawPath(p.path, strokePaint);
        if (!front) {
          final knock = Paint()
            ..blendMode = BlendMode.dstOut
            ..isAntiAlias = true;
          final knockStroke = _stroke(const Color(0xFF000000), kMarmaladeStroke + 2.4)
            ..blendMode = BlendMode.dstOut;
          for (final fp in fronts) {
            canvas.drawPath(fp, knock..color = const Color(0xFF000000));
            canvas.drawPath(fp, knockStroke);
          }
          canvas.restore();
        }
        canvas.restore();
      }
    }
    canvas.restore();

    // Крестик из Комнат.
    if (w.kind == MarmaladeKind.rooms && xm > 0.2) {
      final qa = _c01((xm - 0.2) / 0.8), d = 8 * qa * 0.7071;
      canvas.save();
      canvas.translate(14, 14);
      canvas.rotate((1 - xm) * math.pi / 2);
      canvas.translate(-14, -14);
      final arm = _stroke(color, kMarmaladeStroke * 1.2 * (1 + melt * 0.5));
      canvas.drawLine(Offset(14 - d, 14 - d), Offset(14 + d, 14 + d), arm);
      canvas.drawLine(Offset(14 + d, 14 - d), Offset(14 - d, 14 + d), arm);
      canvas.restore();
    }
    if (goo > 0.03) canvas.restore();

    // Блик на налитом значке.
    final g = _c01((f - 0.55) / 0.45) * (1 - _c01(xm * 8));
    if (g > 0.001) {
      final light = color.computeLuminance() > 0.45;
      canvas.drawPath(
        _drawn(geo.glint, g),
        _stroke(
          light ? const Color(0x730E1016) : const Color(0xCCFFFFFF),
          1.15,
        ),
      );
    }
    canvas.restore();
  }

  void _paintPlus(Canvas canvas, MarmaladeIcon w) {
    final a1 = s._s['a1']!, a2 = s._s['a2']!;
    final len = 8.4 * (1 - math.min(0.24, a1.v.abs() * 0.012 * 1.2));
    final p = _stroke(w.color, kMarmaladeStroke * 1.2 * w.strokeScale);
    for (final t in [
      a1.x * math.pi / 4,
      math.pi / 2 + a2.x * math.pi / 4,
    ]) {
      final c = math.cos(t) * len, sn = math.sin(t) * len;
      canvas.drawLine(Offset(14 - c, 14 - sn), Offset(14 + c, 14 + sn), p);
    }
  }

  /// «<» ⇄ «×»: верхнее плечо стрелки становится одной диагональю креста,
  /// нижнее — другой; вторая пружина чуть медленнее — плечи приходят не разом.
  void _paintBack(Canvas canvas, MarmaladeIcon w) {
    final a = s._s['a1']!.x, b = s._s['a2']!.x;
    Offset l(Offset p, Offset q, double t) =>
        Offset(p.dx + (q.dx - p.dx) * t, p.dy + (q.dy - p.dy) * t);
    final p = _stroke(w.color, kMarmaladeStroke * w.strokeScale);
    canvas.drawLine(
      l(const Offset(17.5, 6.5), const Offset(19.5, 8.5), a),
      l(const Offset(10, 14), const Offset(8.5, 19.5), a),
      p,
    );
    canvas.drawLine(
      l(const Offset(10, 14), const Offset(8.5, 8.5), b),
      l(const Offset(17.5, 21.5), const Offset(19.5, 19.5), b),
      p,
    );
  }

  void _paintChevron(Canvas canvas, MarmaladeIcon w) {
    final e = s._s['e']!.x, m = s._s['m']!.x;
    final flat = 1 - math.min(1.0, (e - m).abs() / 6);
    final x0 = 7 + flat * 1.4, x1 = 21 - flat * 1.4;
    canvas.drawPath(
      Path()
        ..moveTo(x0, e)
        ..lineTo(14, m)
        ..lineTo(x1, e),
      _stroke(w.color, kMarmaladeStroke * w.strokeScale),
    );
  }

  void _paintGlyph(Canvas canvas, MarmaladeIcon w, _Glyph g) {
    final poses = g.pose(s._s);
    final fillPaint = Paint()
      ..color = w.color
      ..isAntiAlias = true;
    for (var i = 0; i < g.parts.length; i++) {
      final part = g.parts[i];
      final q = i < poses.length ? poses[i] : const _Pose();
      var path = part.path;
      if (part.dash) {
        final dr = _c01(q.draw ?? 1);
        if (dr <= 0.002) continue;
        path = _drawn(path, dr);
      }
      final o = q.o ?? part.o;
      final sx = math.max(0.0, q.s * q.sx), sy = math.max(0.0, q.s * q.sy);
      canvas.save();
      if (q.tx != 0 || q.ty != 0) canvas.translate(q.tx, q.ty);
      if (q.r != 0 || sx != 1 || sy != 1) {
        canvas.translate(o.dx, o.dy);
        if (q.r != 0) canvas.rotate(q.r * math.pi / 180);
        canvas.scale(sx, sy);
        canvas.translate(-o.dx, -o.dy);
      }
      if (part.fill) canvas.drawPath(part.path, fillPaint);
      canvas.drawPath(path, _stroke(w.color, kMarmaladeStroke * part.w));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MarmaladePainter old) => true;
}
