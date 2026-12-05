// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Значение, которое всегда движется пружиной (движение v2, W1,
/// docs/TZ_MOTION_TELEGRAM_2026-12.md).
///
/// Главное отличие от «контроллер + кривая с перелётом»: новая цель посреди
/// движения подхватывает ТЕКУЩУЮ скорость. Выделил чат и сразу снял — капля
/// просто «передумала», а не прыгнула ступенькой (кривая стартовала бы
/// заново с нулевой скоростью).
///
/// Дёшево: один `AnimationController.unbounded`, никакой перестройки дерева —
/// слушатели сами решают, что перерисовать. В покое кадров не заказывает.
library;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';

class SpringValue {
  SpringValue({
    required TickerProvider vsync,
    required this.spring,
    double value = 0,
  }) : _c = AnimationController.unbounded(vsync: vsync, value: value),
       _target = value;

  final AnimationController _c;
  double _target;

  /// Пружина по умолчанию для [to].
  MotionSpring spring;

  /// Само значение как анимация — для `AnimatedBuilder`, `Transform` и т. п.
  Animation<double> get animation => _c;

  double get value => _c.value;

  double get velocity => _c.isAnimating ? _c.velocity : 0;

  /// Куда движется.
  double get target => _target;

  bool get isAnimating => _c.isAnimating;

  /// Двигаться к [target] пружиной [using] (или [spring]) с текущей
  /// скоростью; [velocity] — задать свою (например, скорость пальца).
  TickerFuture to(double target, {MotionSpring? using, double? velocity}) {
    if (target == _target && (_c.isAnimating || _c.value == target)) {
      return TickerFuture.complete();
    }
    _target = target;
    final sim = SpringSimulation(
      (using ?? spring).description,
      _c.value,
      target,
      velocity ?? this.velocity,
    );
    return _c.animateWith(sim);
  }

  /// Встать в [value] сразу («Уменьшить движение», первая отрисовка).
  void snap(double value) {
    _c.stop();
    _target = value;
    _c.value = value;
  }

  void dispose() => _c.dispose();
}

/// Довести уже существующий контроллер до [target] пружиной, подхватив его
/// текущую скорость. Для контроллеров с границами: перелёт пружины
/// обрезается ими — оставьте место (`lowerBound`/`upperBound`).
extension SpringDrive on AnimationController {
  TickerFuture springTo(double target, MotionSpring spring) => animateWith(
    SpringSimulation(
      spring.description,
      value,
      target,
      isAnimating ? velocity : 0,
    ),
  );
}
