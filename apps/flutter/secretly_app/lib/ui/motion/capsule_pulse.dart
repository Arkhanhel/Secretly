// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Капля дрогнула»: стеклянная капсула раздувается и оседает, когда
/// меняется то, что в ней (движение v2, docs/TZ_MOTION_TELEGRAM_2026-12.md).
///
/// Один в один `NavigationBarGlassPulse` Telegram iOS (SwiftUI 27
/// `ScalePulseEffect`): по каждой оси масштаб = f(подъём) · f(спад),
/// f(p) = 1/m + (m − 1/m)·p, m = √min((L + 16)/L, 1,2). Подъём — пружина
/// 0,292 с с отскоком 0,5; высота опадает через 0,113 с (0,416 с, отскок
/// 0,416), ширина — через 0,142 с (0,416 с, отскок 0,5). Пик — ×1,2 (кнопка
/// 44 pt вырастает до ≈ 53 pt), потом капля пружинит и встаёт.
///
/// Срабатывает, когда меняется [trigger]. Цена: один `Transform` уже
/// нарисованной капсулы на ≈ 0,6 с; в покое — ровно [child]. Компьютер,
/// выключенное движение v2 и «Уменьшить движение» — без пульса.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'spring_value.dart';

class CapsulePulse extends StatefulWidget {
  const CapsulePulse({
    super.key,
    required this.trigger,
    required this.child,
    this.alignment = Alignment.center,
  });

  final Object? trigger;
  final Widget child;

  /// Точка, которая стоит на месте (Telegram: центр капсулы; у пары —
  /// край со стороны партнёра).
  final Alignment alignment;

  @override
  State<CapsulePulse> createState() => _CapsulePulseState();
}

class _CapsulePulseState extends State<CapsulePulse>
    with TickerProviderStateMixin {
  late final SpringValue _rise = SpringValue(
    vsync: this,
    spring: Springs.pulseUp,
    value: 1,
  );
  late final SpringValue _fallH = SpringValue(
    vsync: this,
    spring: Springs.pulseDown,
    value: 0,
  );
  late final SpringValue _fallW = SpringValue(
    vsync: this,
    spring: Springs.pulseDownWidth,
    value: 0,
  );
  late final Listenable _all = Listenable.merge([
    _rise.animation,
    _fallH.animation,
    _fallW.animation,
  ]);
  Timer? _h;
  Timer? _w;
  double _mx = 1;
  double _my = 1;

  static double _m(double l) =>
      l > 0 ? math.sqrt(math.min((l + 16) / l, 1.2)) : 1;

  @override
  void didUpdateWidget(CapsulePulse old) {
    super.didUpdateWidget(old);
    if (old.trigger == widget.trigger) return;
    if (!motionV2Active || motionReduced(context)) return;
    // didUpdateWidget идёт во время build: `context.size` там запрещён
    // (assert в отладке). Берём размер прошлого кадра у RenderBox.
    final box = context.findRenderObject();
    final size = box is RenderBox && box.hasSize
        ? box.size
        : const Size(44, 44);
    _mx = _m(size.width);
    _my = _m(size.height);
    _h?.cancel();
    _w?.cancel();
    // Новый набор поднимается сразу, старый держится и опадает чуть позже.
    _rise.snap(0);
    _fallH.snap(1);
    _fallW.snap(1);
    _rise.to(1);
    _h = Timer(const Duration(milliseconds: 113), () {
      if (mounted) _fallH.to(0);
    });
    _w = Timer(const Duration(milliseconds: 142), () {
      if (mounted) _fallW.to(0);
    });
  }

  @override
  void dispose() {
    _h?.cancel();
    _w?.cancel();
    _rise.dispose();
    _fallH.dispose();
    _fallW.dispose();
    super.dispose();
  }

  static double _f(double p, double m) => 1 / m + (m - 1 / m) * p;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _all,
      child: widget.child,
      builder: (context, child) {
        final sx = _f(_rise.value, _mx) * _f(_fallW.value, _mx);
        final sy = _f(_rise.value, _my) * _f(_fallH.value, _my);
        // Дерево одной формы всегда: при 1,0 Transform слоя не создаёт.
        return Transform(
          alignment: widget.alignment,
          transform: Matrix4.diagonal3Values(sx, sy, 1),
          child: child,
        );
      },
    );
  }
}
