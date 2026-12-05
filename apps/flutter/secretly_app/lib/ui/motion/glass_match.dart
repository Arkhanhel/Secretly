// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Содержимое стеклянной капсулы меняется на другое (движение v2,
/// docs/TZ_MOTION_TELEGRAM_2026-12.md): старое сжимается до 0,2 и
/// размывается, новое вырастает из 0,2 и проясняется — как пары элементов
/// в капсулах Telegram iOS (`NavigationBarGlassSettings.matchScale = 0.2`,
/// `blurRadius = 10`). Размытие — только на iPhone (Telegram Android не
/// размывает; на слабых Android оно дорогое).
///
/// [progress] 0 — элемента нет, 1 — он на месте; значение может
/// перелетать за 1 (пружина) — тогда элемент чуть «надувается».
/// Вне движения v2 — ровно прежний `Opacity(progress × opacity)`.
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';

class GlassMatch extends StatelessWidget {
  const GlassMatch({
    super.key,
    required this.progress,
    required this.child,
    this.opacity = 1,
    this.alignment = Alignment.center,
    this.minScale = 0.2,
    this.maxBlur = 10,
  });

  final double progress;
  final Widget child;

  /// Дополнительная прозрачность (например, от поиска), умножается.
  final double opacity;
  final Alignment alignment;
  final double minScale;
  final double maxBlur;

  @override
  Widget build(BuildContext context) {
    final q = progress.clamp(0.0, 1.0);
    final o = (q * opacity).clamp(0.0, 1.0);
    if (!motionV2Active || motionReduced(context)) {
      return Opacity(opacity: o, child: child);
    }
    final scale = _max(minScale, minScale + (1 - minScale) * progress);
    final blur = defaultTargetPlatform == TargetPlatform.iOS
        ? maxBlur * (1 - q)
        : 0.0;
    return Opacity(
      opacity: o,
      child: ImageFiltered(
        enabled: blur > 0.05 && o > 0,
        imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Transform.scale(
          scale: scale,
          alignment: alignment,
          child: child,
        ),
      ),
    );
  }
}

double _max(double a, double b) => a > b ? a : b;
