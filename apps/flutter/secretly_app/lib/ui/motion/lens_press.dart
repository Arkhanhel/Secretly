// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Линза под пальцем»: пока палец на переключателе, капля выбранного
/// пункта вспухает (×1,15 у Telegram `LiquidLens`, подъём 0,25 с без отскока,
/// опускание 0,4 с) — движение v2, docs/TZ_MOTION_TELEGRAM_2026-12.md.
///
/// [builder] получает силу нажатия 0…1 (пружина может чуть выйти за 1) и
/// [child], который не перестраивается. Сдвиг пальца больше 18 pt — это
/// прокрутка, а не нажатие: линза опускается. Вне v2 — всегда 0, без
/// слушателя.
library;

import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'spring_value.dart';

class LensPress extends StatefulWidget {
  const LensPress({super.key, required this.builder, required this.child});

  final Widget Function(BuildContext context, double press, Widget child)
  builder;
  final Widget child;

  @override
  State<LensPress> createState() => _LensPressState();
}

class _LensPressState extends State<LensPress> with TickerProviderStateMixin {
  late final SpringValue _press = SpringValue(
    vsync: this,
    spring: Springs.lensLift,
    value: 0,
  );
  int? _pointer;
  Offset _at = Offset.zero;

  void _down(PointerDownEvent e) {
    if (_pointer != null || motionReduced(context)) return;
    _pointer = e.pointer;
    _at = e.position;
    _press.to(1, using: Springs.lensLift);
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    if ((e.position - _at).distance > 18) _up(e);
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    _press.to(0, using: Springs.lensDrop);
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!motionV2Active) return widget.builder(context, 0, widget.child);
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: AnimatedBuilder(
        animation: _press.animation,
        child: widget.child,
        builder: (context, child) =>
            widget.builder(context, _press.value, child!),
      ),
    );
  }
}
