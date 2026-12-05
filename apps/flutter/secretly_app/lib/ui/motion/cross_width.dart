// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Два набора кнопок в одной стеклянной капсуле, и капсула ПЕРЕТЕКАЕТ по
/// ширине от одного к другому (движение v2, docs/TZ_MOTION_TELEGRAM_2026-12.md,
/// § 9). Так у Telegram iOS шапка чата при выделении: «поиск · звонок · ⋯»
/// сжимаются, «копировать · переслать · удалить» вырастают, а сама капсула
/// плавно меняет ширину — без скачка и без «прыжка» соседнего острова.
///
/// [CrossWidth] — один RenderBox: раскладывает оба ряда по их собственной
/// ширине и берёт себе ширину lerp(ряд A, ряд B, t). Ряды прижаты к
/// [alignment]; то, что шире капсулы на середине перехода, обрезается по
/// бокам (сверху и снизу — нет, чтобы не резать размытие GlassMatch).
/// В покое (t = 0 или 1) обрезки нет и лишних слоёв нет.
///
/// [GlassPresence] — одна кнопка, которая появляется и исчезает в ряду:
/// ширина её места и сама кнопка (сжатие до 0,2 с размытием) идут по
/// пружине стекла, ряд раздвигается плавно, а не прыжком.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'glass_match.dart';
import 'motion.dart';

class CrossWidth extends MultiChildRenderObjectWidget {
  CrossWidth({
    super.key,
    required this.t,
    required Widget from,
    required Widget to,
    this.alignment = Alignment.centerRight,
  }) : super(children: [from, to]);

  /// 0 — ширина [from], 1 — ширина [to]; пружина может слегка выйти за край.
  final double t;
  final Alignment alignment;

  @override
  RenderCrossWidth createRenderObject(BuildContext context) =>
      RenderCrossWidth(t: t, alignment: alignment);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderCrossWidth renderObject,
  ) {
    renderObject
      ..t = t
      ..alignment = alignment;
  }
}

class _CrossWidthData extends ContainerBoxParentData<RenderBox> {}

class RenderCrossWidth extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CrossWidthData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CrossWidthData> {
  RenderCrossWidth({required double t, required Alignment alignment})
    : _t = t,
      _alignment = alignment;

  double _t;
  double get t => _t;
  set t(double v) {
    if (v == _t) return;
    _t = v;
    markNeedsLayout();
  }

  Alignment _alignment;
  Alignment get alignment => _alignment;
  set alignment(Alignment v) {
    if (v == _alignment) return;
    _alignment = v;
    markNeedsLayout();
  }

  bool _overflow = false;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CrossWidthData) {
      child.parentData = _CrossWidthData();
    }
  }

  double _mix(double a, double b) => math.max(0, lerpDouble(a, b, _t)!);

  Size _sizeFor(BoxConstraints c, Size Function(RenderBox, BoxConstraints) f) {
    final loose = c.loosen();
    final a = firstChild == null ? Size.zero : f(firstChild!, loose);
    final second = firstChild == null ? null : childAfter(firstChild!);
    final b = second == null ? Size.zero : f(second, loose);
    return c.constrain(
      Size(_mix(a.width, b.width), math.max(a.height, b.height)),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _sizeFor(constraints, (c, k) => c.getDryLayout(k));

  @override
  void performLayout() {
    size = _sizeFor(constraints, (c, k) {
      c.layout(k, parentUsesSize: true);
      return c.size;
    });
    _overflow = false;
    var child = firstChild;
    while (child != null) {
      final data = child.parentData! as _CrossWidthData;
      data.offset = _alignment.alongOffset((size - child.size) as Offset);
      if (child.size.width > size.width + 0.5) _overflow = true;
      child = data.nextSibling;
    }
  }

  double _intrinsic(double Function(RenderBox) f, {required bool width}) {
    final a = firstChild == null ? 0.0 : f(firstChild!);
    final second = firstChild == null ? null : childAfter(firstChild!);
    final b = second == null ? 0.0 : f(second);
    return width ? _mix(a, b) : math.max(a, b);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsic((c) => c.getMinIntrinsicWidth(height), width: true);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsic((c) => c.getMaxIntrinsicWidth(height), width: true);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsic((c) => c.getMinIntrinsicHeight(width), width: false);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsic((c) => c.getMaxIntrinsicHeight(width), width: false);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_overflow) {
      _clip.layer = null;
      defaultPaint(context, offset);
      return;
    }
    // Только по бокам: размытие уходящего ряда сверху и снизу не режем.
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Rect.fromLTRB(0, -size.height, size.width, size.height * 2),
      defaultPaint,
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}

/// Кнопка, которая появляется и уходит внутри ряда стеклянной капсулы.
/// Вне движения v2 — прежнее поведение: есть или нет, без перехода.
class GlassPresence extends StatelessWidget {
  const GlassPresence({
    super.key,
    required this.visible,
    required this.child,
    this.alignment = Alignment.centerLeft,
  });

  final bool visible;
  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    if (!motionV2Active || motionReduced(context)) {
      return visible ? child : const SizedBox.shrink();
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: visible ? 1 : 0),
      duration: Springs.glassMorph.settle,
      curve: Springs.glassMorph.curve,
      child: child,
      builder: (context, v, child) {
        if (v <= 0.001 && !visible) return const SizedBox.shrink();
        return IgnorePointer(
          ignoring: !visible,
          child: Align(
            alignment: alignment,
            widthFactor: v.clamp(0.0, 1.2),
            child: GlassMatch(progress: v, child: child!),
          ),
        );
      },
    );
  }
}
