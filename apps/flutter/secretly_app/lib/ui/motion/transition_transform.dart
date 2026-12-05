// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Сдвиг или масштаб страницы на время перехода (раскрытие профиля кругом,
/// уменьшение нижней страницы). Рисуется как обычный [Transform]; перетекание
/// островов меряет «покой» без него (см. `islandRestRect`).
class TransitionTransform extends Transform {
  TransitionTransform.translate({super.key, required Offset offset, super.child})
    : super(transform: Matrix4.translationValues(offset.dx, offset.dy, 0));

  TransitionTransform.scale({super.key, required double scale, super.child})
    : super(
        transform: Matrix4.diagonal3Values(scale, scale, 1),
        alignment: Alignment.center,
      );

  @override
  RenderTransform createRenderObject(BuildContext context) =>
      RenderTransitionTransform(
        transform: transform,
        alignment: alignment,
        textDirection: Directionality.maybeOf(context),
      );
}

/// Узел [TransitionTransform] — по нему `islandRestRect` узнаёт сдвиг перехода.
class RenderTransitionTransform extends RenderTransform {
  RenderTransitionTransform({
    required super.transform,
    super.alignment,
    super.textDirection,
  });
}
