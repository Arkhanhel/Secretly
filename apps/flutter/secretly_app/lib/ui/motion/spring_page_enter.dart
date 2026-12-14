// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
//
// Смена страницы по вкладке — папки списка чатов, темы комнаты (05.12.2026,
// владелец: «нет анимации при переходе на папках и подпапках с темами —
// сделать грамотно бульканье»; затем «займись анимацией папок и тем»).
//
// Как у Telegram: прежняя страница уезжает в сторону, новая въезжает следом
// во всю ширину, обе на одной пружине с перелётом — страница «булькает» на
// месте ([kPageSpring], перелёт ≈ 4–5 %, ≈ 17 pt на iPhone).
//
// Живая страница одна. Прежнюю на время перехода заменяет её снимок
// (картинка последнего кадра): две живые копии списка висели бы на одном
// ScrollController (в выпускной сборке `position` падает), а ленту чата с
// её ключами строк копировать нельзя вовсе. Снимок снимается до того, как
// нарисуется новая страница, и отдаётся по концу пружины. В покое — ни
// картинки, ни сдвига.
import 'dart:ui' as ui;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'frame_stats.dart';
import 'motion.dart';

/// Выключатель: `false` — смена без перехода.
const bool kSpringPageEnter = true;

/// Пружинный въезд ленты ЧАТА при смене темы комнаты. 06.12.2026, владелец:
/// «пузыри в чате начали дёргаться после открытия и закрытия клавиатуры» —
/// обёртка над всей лентой появилась 05.12 вечером, выключена до разбора.
/// Папки и темы на главной не задеты. Вернуть: `true`.
const bool kSpringPageEnterInChat = false;

/// Пружина смены страницы: отклик 0,42 с, отскок 0,3 — заметный «бульк»
/// без «резинки».
const MotionSpring kPageSpring = MotionSpring(0.42, 0.3);

class SpringPageEnter extends StatefulWidget {
  const SpringPageEnter({
    super.key,
    required this.index,
    required this.child,
    this.enabled = true,
  });

  /// `false` — без обёртки: ровно [child] (выключатель на месте вызова).
  final bool enabled;

  /// Номер вкладки. Сменился — новая страница въезжает справа, если номер
  /// вырос, слева — если уменьшился; прежняя уезжает в другую сторону.
  final int index;
  final Widget child;

  @override
  State<SpringPageEnter> createState() => _SpringPageEnterState();
}

class _SpringPageEnterState extends State<SpringPageEnter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController.unbounded(vsync: this, value: 1)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed ||
              s == AnimationStatus.dismissed) {
            _dropSnapshot();
          }
        });
  final GlobalKey _boundary = GlobalKey();
  ui.Image? _old;
  Size _oldSize = Size.zero;
  int _dir = 0;

  @override
  void didUpdateWidget(SpringPageEnter old) {
    super.didUpdateWidget(old);
    if (!kSpringPageEnter || !widget.enabled || widget.index == old.index) {
      return;
    }
    if (motionReduced(context)) return;
    _dir = widget.index > old.index ? 1 : -1;
    FrameStats.mark('spring_page ${old.index}->${widget.index}');
    _takeSnapshot();
    _c.value = 0;
    _c.animateWith(
      SpringSimulation(kPageSpring.description, 0, 1, 0)
        ..tolerance = const Tolerance(distance: 0.001, velocity: 0.01),
    );
  }

  /// Снимок прежней страницы — то, что на экране сейчас (новая ещё не
  /// нарисована). Не вышло — переход идёт без уезжающей страницы.
  void _takeSnapshot() {
    _disposeSnapshot();
    final box = _boundary.currentContext?.findRenderObject();
    if (box is! RenderRepaintBoundary || !box.hasSize || box.size.isEmpty) {
      return;
    }
    try {
      final dpr = View.maybeOf(context)?.devicePixelRatio ?? 1.0;
      _old = box.toImageSync(pixelRatio: dpr);
      _oldSize = box.size;
    } catch (_) {
      _old = null;
    }
  }

  void _disposeSnapshot() {
    final img = _old;
    if (img == null) return;
    _old = null;
    // Кадр с картинкой ещё может быть в работе — отдаём после него.
    WidgetsBinding.instance.addPostFrameCallback((_) => img.dispose());
  }

  void _dropSnapshot() {
    if (_old == null) return;
    _disposeSnapshot();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _c.dispose();
    _old?.dispose();
    _old = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    final live = RepaintBoundary(key: _boundary, child: widget.child);
    return AnimatedBuilder(
      animation: _c,
      child: live,
      builder: (context, child) {
        final moving = _c.isAnimating;
        final v = moving ? _c.value : 1.0;
        final w = MediaQuery.sizeOf(context).width;
        final img = moving ? _old : null;
        // Форма дерева постоянная: живая страница всегда второй ребёнок
        // Stack, снимок — первый (пустой в покое), — иначе список
        // пересоздался бы и потерял прокрутку.
        return Stack(
          fit: StackFit.passthrough,
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: -_dir * v * w,
              top: 0,
              width: img == null ? 0 : _oldSize.width,
              height: img == null ? 0 : _oldSize.height,
              child: img == null
                  ? const SizedBox.shrink()
                  : IgnorePointer(
                      child: RawImage(
                        image: img,
                        width: _oldSize.width,
                        height: _oldSize.height,
                        fit: BoxFit.fill,
                      ),
                    ),
            ),
            Transform.translate(
              offset: Offset(_dir * (1 - v) * w, 0),
              child: child,
            ),
          ],
        );
      },
    );
  }
}
