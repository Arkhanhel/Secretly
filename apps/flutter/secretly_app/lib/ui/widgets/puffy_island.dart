// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Вздутые» островки кнопок под фото профиля — «Чат», «Звук», «Фото»…
/// (04.12.2026, владелец: «чуть ниже по вертикали и не такой ровной формы —
/// как будто островок в середине немного вздулся»).
///
/// Верхний и нижний края выгнуты наружу: середина края — на границе, у углов
/// край ниже на [kPuffyBulge]. Переходы гладкие (касательные совпадают),
/// без изломов. Материал — тот же, что у островов (мат или жидкое стекло).
///
/// Откат одной строкой: [kPuffyActionIslands] = false — прежний ровный
/// остров и прежняя высота.
library;

import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../apple_glass.dart';
import '../motion/glass_touch.dart';
import '../motion/motion.dart' show motionV2Active;
import 'frosted_header_island.dart';
import 'island_backdrop.dart';

/// Выключатель «вздутых» кнопок профиля.
const bool kPuffyActionIslands = true;

/// На сколько точек край у углов ниже середины («вздутие»).
/// Квадрат — 2: при 3 короткие стороны квадрата 72 сходились ромбом
/// (Xiaomi, 874).
const double kPuffyBulge = kPuffySquareActions ? 2 : 3;

/// Радиус углов «подушки»: 22 (было 16) — владелец 04.12.2026: «сделай ещё
/// более закруглённые углы». Высота кнопки ~55, так что угол ещё не круг.
/// Квадрат — 20 (с 22 и вздутием 3 квадрат выглядел ромбом).
const double kPuffyRadius = kPuffySquareActions ? 20 : 22;

/// Отступ кнопки сверху и снизу: 7 вместо 9 — остров на 4 pt ниже.
const double kProfileActionVPad = kPuffyActionIslands ? 7 : 9;

/// Своя страница: кнопка не шире (было — треть ряда, ~107 pt) и зазор.
/// 100 (не 88): «Настройки» помещается целиком (владелец 04.12.2026).
const double kOwnProfileActionWidth = 100;
const double kOwnProfileActionGap = kPuffyActionIslands ? 8 : 12;

/// Профиль собеседника: поле по краям ряда из четырёх кнопок (было 12).
const double kPeerProfileActionInset = kPuffyActionIslands ? 20 : 12;

/// Квадратные кнопки, вздутые со всех четырёх сторон (владелец 04.12.2026:
/// «квадратные, с такими же закруглениями и вздутием со всех сторон»).
/// Откат одной строкой: `false` — прежние широкие, вздутые сверху и снизу.
const bool kPuffySquareActions = false;

/// Сторона квадратной кнопки.
const double kProfileActionSquareSide = 72;

/// «Подушка» на Android. 06.12.2026, владелец: «на андроиде почему-то
/// остались овальные кнопки под фото» — на Android кнопки как на iPhone:
/// ровный остров, радиус 18. Откат: `true`.
const bool kPuffyOnAndroid = false;

/// «Подушка» действует: мат (на iPhone с жидким стеклом — прежний остров;
/// на Android — только с [kPuffyOnAndroid]).
bool get puffyProfileActionsActive =>
    kPuffyActionIslands &&
    !liquidGlassIslandsEnabled &&
    (kPuffyOnAndroid || !Platform.isAndroid);

/// Квадратные кнопки действуют сейчас.
bool get puffySquareActionsActive =>
    kPuffySquareActions && puffyProfileActionsActive;

/// Сколько места шапка профиля оставляет под ряд кнопок (было 66).
double get kProfileActionRowReserve => puffySquareActionsActive ? 74 : 66;

/// Контур «подушки» в [rect]. [sides] — вздуты и бока (квадратная кнопка).
Path puffyIslandPath(
  Rect rect, {
  double radius = kPuffyRadius,
  double bulge = kPuffyBulge,
  bool? sides,
}) {
  final allSides = sides ?? kPuffySquareActions;
  final w = rect.width;
  final h = rect.height;
  final b = math.max(0.0, math.min(bulge, math.min(h, allSides ? w : h) / 6));
  final bx = allSides ? b : 0.0;
  // Внутренний прямоугольник: вершины выгнутых краёв касаются [rect].
  final l = rect.left + bx;
  final t = rect.top + b;
  final rr = rect.right - bx;
  final bb = rect.bottom - b;
  final r = math.max(
    0.0,
    math.min(radius, math.min((rr - l) / 2, (bb - t) / 2)),
  );
  final cx = (l + rr) / 2;
  final cy = (t + bb) / 2;
  // Кубическая четверть окружности.
  const k = 0.5523;
  final kr = k * r;
  Offset unit(Offset v) {
    final d = v.distance;
    return d == 0 ? Offset.zero : v / d;
  }

  // Края — квадратичные кривые с вершиной на границе [rect]; углы — кубики,
  // касательные которых продолжают края (без изломов).
  final pLeftBottom = Offset(l, bb - r);
  final pLeftTop = Offset(l, t + r);
  final cLeft = Offset(l - 2 * bx, cy);
  final pTopLeft = Offset(l + r, t);
  final pTopRight = Offset(rr - r, t);
  final cTop = Offset(cx, t - 2 * b);
  final pRightTop = Offset(rr, t + r);
  final pRightBottom = Offset(rr, bb - r);
  final cRight = Offset(rr + 2 * bx, cy);
  final pBottomRight = Offset(rr - r, bb);
  final pBottomLeft = Offset(l + r, bb);
  final cBottom = Offset(cx, bb + 2 * b);

  final path = Path()..moveTo(pLeftBottom.dx, pLeftBottom.dy);
  void edge(Offset c, Offset to) =>
      path.quadraticBezierTo(c.dx, c.dy, to.dx, to.dy);
  void corner(Offset from, Offset inTan, Offset to, Offset outTan) {
    final a = from + unit(inTan) * kr;
    final z = to - unit(outTan) * kr;
    path.cubicTo(a.dx, a.dy, z.dx, z.dy, to.dx, to.dy);
  }

  edge(cLeft, pLeftTop);
  corner(pLeftTop, pLeftTop - cLeft, pTopLeft, cTop - pTopLeft);
  edge(cTop, pTopRight);
  corner(pTopRight, pTopRight - cTop, pRightTop, cRight - pRightTop);
  edge(cRight, pRightBottom);
  corner(pRightBottom, pRightBottom - cRight, pBottomRight, cBottom - pBottomRight);
  edge(cBottom, pBottomLeft);
  corner(pBottomLeft, pBottomLeft - cBottom, pLeftBottom, cLeft - pLeftBottom);
  return path..close();
}

/// Форма «подушки» — для отклика стекла и волны нажатия.
class PuffyIslandBorder extends ShapeBorder {
  const PuffyIslandBorder({
    this.radius = kPuffyRadius,
    this.bulge = kPuffyBulge,
  });

  final double radius;
  final double bulge;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      puffyIslandPath(rect, radius: radius, bulge: bulge);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      puffyIslandPath(rect, radius: radius, bulge: bulge);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) =>
      PuffyIslandBorder(radius: radius * t, bulge: bulge * t);

  @override
  bool operator ==(Object other) =>
      other is PuffyIslandBorder &&
      other.radius == radius &&
      other.bulge == bulge;

  @override
  int get hashCode => Object.hash(radius, bulge);
}

/// Форма кнопки профиля: «подушка» или прежний ровный остров.
/// С жидким стеклом (iPhone) — прежний ровный остров: «подушка» только в
/// мате (владелец 04.12.2026: «вместо жидкого стекла стали другие островки»).
ShapeBorder get profileActionShape =>
    puffyProfileActionsActive
    ? const PuffyIslandBorder()
    : RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));

/// Остров кнопки под фото профиля. При выключенном [kPuffyActionIslands] —
/// ровно прежний [FrostedHeaderIsland] (радиус 18).
class ProfileActionIsland extends StatelessWidget {
  const ProfileActionIsland({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Жидкое стекло — ровно прежний остров iPhone, без обрезки «подушкой».
    if (!puffyProfileActionsActive) {
      return FrostedHeaderIsland(radius: 18, child: child);
    }
    const shape = PuffyIslandBorder();
    final island = GlassTouch(
      listen: false,
      shape: shape,
      child: _matte(context),
    );
    if (!kPuffySquareActions) return island;
    return Center(
      child: SizedBox.square(
        dimension: kProfileActionSquareSide,
        child: island,
      ),
    );
  }

  /// Мат — тот же рецепт, что у [FrostedHeaderIsland].
  Widget _matte(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final frosted = PanelPrefs.frostedEnabled.value;
    final solid = opaquePanelFill(context);
    final fillTop = frosted ? MatteIslandLook.fillTop(isDark) : solid;
    final fillBottom = frosted ? MatteIslandLook.fillBottom(isDark) : solid;
    Widget plate = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [fillTop, fillBottom],
        ),
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          color: appleGlassPanelsEnabled
              ? (isDark ? Colors.white : Colors.black)
              : cs.onSurface,
        ),
        child: child,
      ),
    );
    if (frosted) {
      plate = BackdropFilter(
        filter: islandBackdropFilter(sigmaX: 24, sigmaY: 24),
        child: plate,
      );
    }
    Widget island = CustomPaint(
      foregroundPainter: PuffyHighlightPainter(
        color: MatteIslandLook.highlight(isDark),
      ),
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: PuffyIslandBorder()),
        child: plate,
      ),
    );
    if (!isDark) {
      island = CustomPaint(
        painter: PuffyOuterShadowPainter(
          color: Colors.black.withValues(alpha: 0.07),
        ),
        child: island,
      );
    }
    return island;
  }
}

/// Кант «подушки»: яркий сверху, гаснет к середине; снизу — втрое тоньше.
/// Числа — как у [GlassHighlightBorderPainter].
class PuffyHighlightPainter extends CustomPainter {
  const PuffyHighlightPainter({required this.color, this.strokeWidth = 1.3});

  final Color color;
  final double strokeWidth;

  void _edge(Canvas canvas, Rect rect, double width, bool fromTop, Color c) {
    final path = puffyIslandPath(
      rect.deflate(width / 2),
      radius: math.max(0, kPuffyRadius - width / 2),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: fromTop ? Alignment.topCenter : Alignment.bottomCenter,
        end: fromTop ? Alignment.bottomCenter : Alignment.topCenter,
        colors: [c, c.withValues(alpha: 0)],
        stops: const [0, 0.55],
      ).createShader(rect);
    canvas.drawPath(path, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final v2 = motionV2Active;
    _edge(
      canvas,
      rect,
      v2 ? math.min(strokeWidth, 0.6) : strokeWidth,
      true,
      v2 ? color.withValues(alpha: math.min(1.0, color.a * 1.4)) : color,
    );
    _edge(
      canvas,
      rect,
      v2 ? math.min(strokeWidth / 3, 0.35) : strokeWidth / 3,
      false,
      v2 ? color.withValues(alpha: color.a * 0.8) : color,
    );
  }

  @override
  bool shouldRepaint(PuffyHighlightPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

/// Тень только снаружи «подушки» (светлая тема), как
/// [IslandOuterShadowPainter].
class PuffyOuterShadowPainter extends CustomPainter {
  const PuffyOuterShadowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const blur = 6.0;
    const dy = 1.0;
    final rect = Offset.zero & size;
    final plate = puffyIslandPath(rect);
    canvas.save();
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(rect.inflate(blur * 3 + dy + 4)),
        plate,
      ),
    );
    canvas.drawPath(
      puffyIslandPath(rect.shift(const Offset(0, dy))),
      Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, blur),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PuffyOuterShadowPainter old) => old.color != color;
}
