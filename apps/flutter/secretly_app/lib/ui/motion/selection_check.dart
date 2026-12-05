// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Кружок выбора, как `CheckNode` Telegram iOS (движение v2,
/// docs/TZ_MOTION_TELEGRAM_2026-12.md): при выборе круг заливается, галочка
/// ПРОРИСОВЫВАЕТСЯ линией за 0,21 с, а сам кружок «кивает» — 0,9 (0,08 с) →
/// 1,1 (0,13 с) → 1,0 (0,1 с). Снятие — галочка втягивается за 0,15 с.
///
/// Дёшево: один `CustomPaint` 20×20 и `Transform.scale`; рисуется только
/// пока идёт анимация.
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class SelectionCheck extends StatefulWidget {
  const SelectionCheck({
    super.key,
    required this.selected,
    required this.fill,
    required this.border,
    this.size = 20,
    this.mark = Colors.white,
  });

  final bool selected;
  final Color fill;
  final Color border;
  final Color mark;
  final double size;

  @override
  State<SelectionCheck> createState() => _SelectionCheckState();
}

class _SelectionCheckState extends State<SelectionCheck>
    with TickerProviderStateMixin {
  late final AnimationController _check = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 210),
    reverseDuration: const Duration(milliseconds: 150),
    value: widget.selected ? 1 : 0,
  );

  // «Кивок» при выборе: 1 → 0,9 → 1,1 → 1,0 за 0,31 с.
  late final AnimationController _nod = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 310),
    value: 1,
  );
  late final Animation<double> _nodScale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 0.9)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 80,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 0.9, end: 1.1)
          .chain(CurveTween(curve: Curves.easeInOut)),
      weight: 130,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.1, end: 1.0)
          .chain(CurveTween(curve: Curves.easeIn)),
      weight: 100,
    ),
  ]).animate(_nod);

  @override
  void didUpdateWidget(SelectionCheck old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _check.value = widget.selected ? 1 : 0;
      return;
    }
    if (widget.selected) {
      _check.forward();
      _nod.forward(from: 0);
    } else {
      _check.reverse();
    }
  }

  @override
  void dispose() {
    _check.dispose();
    _nod.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _nodScale,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _CheckPainter(
            progress: _check,
            fill: widget.fill,
            border: widget.border,
            mark: widget.mark,
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({
    required this.progress,
    required this.fill,
    required this.border,
    required this.mark,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color fill;
  final Color border;
  final Color mark;

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value.clamp(0.0, 1.0);
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    // Заливка проявляется за первую половину, ободок перекрашивается.
    final f = (p * 2).clamp(0.0, 1.0);
    if (f > 0) {
      canvas.drawCircle(c, r, Paint()..color = fill.withValues(alpha: fill.a * f));
    }
    canvas.drawCircle(
      c,
      r - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Color.lerp(border, fill, f)!,
    );
    // Галочка рисуется линией.
    final m = ((p - 0.25) / 0.75).clamp(0.0, 1.0);
    if (m <= 0) return;
    final s = size.shortestSide;
    final path = Path()
      ..moveTo(s * 0.29, s * 0.52)
      ..lineTo(s * 0.44, s * 0.66)
      ..lineTo(s * 0.72, s * 0.37);
    final metric = path.computeMetrics().toList();
    final total = metric.fold<double>(0, (a, e) => a + e.length);
    var left = total * m;
    final drawn = Path();
    for (final ui.PathMetric e in metric) {
      if (left <= 0) break;
      drawn.addPath(e.extractPath(0, left.clamp(0, e.length)), Offset.zero);
      left -= e.length;
    }
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = mark,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.fill != fill || old.border != border || old.mark != mark;
}
