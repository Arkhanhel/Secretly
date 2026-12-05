// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Прокрутка строки ввода, которая не «улетает» под протянутым выделением.
///
/// 🔴 29.11.2026, владелец: «написать много текста, выделить снизу и потянуть
/// вверх — вверху сильно прыгает и не даёт выделить верхний текст».
///
/// ПОЧЕМУ. Flutter на каждом движении ручки выделения (и при протягивании
/// после долгого нажатия) зовёт `EditableText.bringIntoView` — `jumpTo` так,
/// чтобы край выделения был виден. Но точку под пальцем ручка берёт в
/// координатах экрана: прокрутили на строку — под тем же пальцем уже строка
/// выше, выделение растёт ещё на строку, снова прокрутка… Петля срабатывает
/// на КАЖДОЕ событие касания (≈120 раз в секунду на Xiaomi), и поле
/// пролетает текст до самого верха и скачет назад.
///
/// ЧТО ДЕЛАЕМ. Пока палец на экране, программная прокрутка поля идёт не
/// дальше одной строки за [stepInterval] — как самопрокрутка у системного
/// поля Android и iOS у края. Без пальца (набор, вставка, переход курсора
/// клавишами) — мгновенно, как раньше. Прокрутку самим пальцем это не
/// трогает: она идёт через перетаскивание, не через `jumpTo`.
class ComposerScrollController extends ScrollController {
  ComposerScrollController({
    this.lineHeight = 22,
    this.stepInterval = const Duration(milliseconds: 90),
    @visibleForTesting Duration Function()? clock,
  }) : _clock = clock ?? _monotonic {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  /// Высота строки поля (шрифт ввода — 22 по макету).
  final double lineHeight;

  /// Не чаще одного шага за это время, пока палец на экране.
  final Duration stepInterval;

  final Duration Function() _clock;
  static final Stopwatch _watch = Stopwatch()..start();
  static Duration _monotonic() => _watch.elapsed;

  final Set<int> _down = <int>{};
  Duration? _lastStepAt;

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      _down.add(event.pointer);
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      _down.remove(event.pointer);
      if (_down.isEmpty) _lastStepAt = null;
    }
  }

  @override
  void jumpTo(double value) {
    if (_down.isEmpty || !hasClients || positions.length != 1) {
      super.jumpTo(value);
      return;
    }
    final current = position.pixels;
    final delta = value - current;
    // Подровнять на полстроки — без ограничений: это не петля.
    if (delta.abs() <= lineHeight / 2) {
      super.jumpTo(value);
      return;
    }
    final now = _clock();
    final last = _lastStepAt;
    if (last != null && now - last < stepInterval) return;
    _lastStepAt = now;
    super.jumpTo(current + delta.clamp(-lineHeight, lineHeight));
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    super.dispose();
  }
}
