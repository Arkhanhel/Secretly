// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Значок, который «перетекает» в другой (движение v2, W2,
/// docs/TZ_MOTION_TELEGRAM_2026-12.md).
///
/// Как у Telegram iOS (`ChatTextInputPanelNode`, замена значка отправки):
/// старый значок сжимается к 0,2, гаснет и чуть размывается (4 pt), новый
/// вырастает из 0,2 и проявляется. Наш приход — пружиной с лёгким отскоком
/// [Springs.glyph] (перелёт ≈ 4,6 %), уход — критической пружиной 0,2 с.
///
/// Чем лучше `AnimatedSwitcher`: каждый значок движется своей пружиной, и
/// быстрая смена A → B → A не обрывает ничего — ушедший A разворачивается
/// обратно с той скоростью, что была, а не появляется заново.
///
/// Цена: только `Transform`/`Opacity` вокруг уже построенного значка;
/// размытие — `ImageFiltered` на самом значке, только на iPhone и только
/// пока оно заметно (> 0,05). В покое — ровно [child] без слоёв.
///
/// Значки различаются по `key` у [child] — ключ обязателен.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'spring_value.dart';

enum GlyphSwapStyle {
  /// Сжатие к 0,2 + прозрачность (+ размытие на iPhone).
  replace,

  /// То же с поворотом на четверть оборота (стрелка ↔ крестик).
  rotate,
}

class GlyphSwap extends StatefulWidget {
  GlyphSwap({
    super.key,
    required this.child,
    this.style = GlyphSwapStyle.replace,
    this.minScale = 0.2,
    this.maxBlur = 4,
  }) : assert(child.key != null, 'GlyphSwap: у значка должен быть key');

  final Widget child;
  final GlyphSwapStyle style;

  /// Масштаб, из которого значок вырастает и в который уходит.
  final double minScale;

  /// Размытие уходящего/приходящего значка (только iPhone), логические pt.
  final double maxBlur;

  /// Движение v2 включено на этой платформе (телефоны).
  static bool get active => motionV2Active;

  /// [child] в `GlyphSwap`, когда движение v2 действует; иначе — как есть
  /// (у [child] должен быть ключ, отличающий состояния).
  static Widget wrap(Widget child, {GlyphSwapStyle style = GlyphSwapStyle.replace}) =>
      active ? GlyphSwap(style: style, child: child) : child;

  @override
  State<GlyphSwap> createState() => _GlyphSwapState();
}

class _Glyph {
  _Glyph(this.child, this.value);
  Widget child;
  final SpringValue value;
  bool leaving = false;
}

class _GlyphSwapState extends State<GlyphSwap> with TickerProviderStateMixin {
  /// Уход: критическая пружина, ≈ 0,2 с до незаметного.
  static const MotionSpring _out = MotionSpring(0.2, 0);

  final List<_Glyph> _glyphs = [];

  bool get _animate =>
      GlyphSwap.active && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  @override
  void initState() {
    super.initState();
    _glyphs.add(_Glyph(widget.child, _spring(1)));
  }

  SpringValue _spring(double v) =>
      SpringValue(vsync: this, spring: Springs.glyph, value: v);

  _Glyph get _current => _glyphs.last;

  @override
  void didUpdateWidget(GlyphSwap old) {
    super.didUpdateWidget(old);
    final key = widget.child.key;
    if (key == _current.child.key) {
      _current.child = widget.child;
      return;
    }
    final animate = _animate;
    final prev = _current
      ..leaving = true;
    if (animate) {
      prev.value.to(0, using: _out).then((_) => _drop(prev));
    }
    final existing = _glyphs.where((g) => g.child.key == key).toList();
    _Glyph next;
    if (existing.isNotEmpty) {
      next = existing.first
        ..leaving = false
        ..child = widget.child;
      _glyphs
        ..remove(next)
        ..add(next);
    } else {
      next = _Glyph(widget.child, _spring(animate ? 0 : 1));
      _glyphs.add(next);
    }
    if (animate) {
      next.value.to(1);
    } else {
      next.value.snap(1);
      for (final g in List.of(_glyphs)) {
        if (g != next) {
          _glyphs.remove(g);
          g.value.dispose();
        }
      }
    }
  }

  void _drop(_Glyph g) {
    if (!mounted || !g.leaving || !_glyphs.contains(g)) return;
    setState(() => _glyphs.remove(g));
    g.value.dispose();
  }

  @override
  void dispose() {
    for (final g in _glyphs) {
      g.value.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final blurOn =
        widget.maxBlur > 0 && defaultTargetPlatform == TargetPlatform.iOS;
    return Stack(
      alignment: Alignment.center,
      children: [
        for (final g in _glyphs)
          KeyedSubtree(
            key: ValueKey<Object?>(g.child.key),
            child: IgnorePointer(
              ignoring: g.leaving,
              child: AnimatedBuilder(
                animation: g.value.animation,
                child: g.child,
                builder: (context, child) => _paint(g, child!, blurOn),
              ),
            ),
          ),
      ],
    );
  }

  Widget _paint(_Glyph g, Widget child, bool blurOn) {
    final v = g.value.value;
    // В покое — значок как есть: ни слоя прозрачности, ни матрицы.
    if (!g.leaving && (v - 1).abs() < 0.001) return child;
    final p = v.clamp(0.0, 1.0);
    final min = widget.minScale;
    final scale = math.max(0.0, min + (1 - min) * v);
    Widget out = Transform.scale(scale: scale, child: child);
    if (widget.style == GlyphSwapStyle.rotate) {
      final turn = (1 - p) * math.pi / 2;
      out = Transform.rotate(angle: g.leaving ? turn : -turn, child: out);
    }
    final blur = blurOn ? (1 - p) * widget.maxBlur : 0.0;
    if (blur > 0.05) {
      out = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: out,
      );
    }
    // Приходящий проявляется быстрее, чем растёт, — без «пустого» кадра.
    final opacity = g.leaving ? p : (p * 1.6).clamp(0.0, 1.0);
    return Opacity(opacity: opacity, child: out);
  }
}

/// Смена строки текста (название трека, подпись): старая уходит вверх и
/// гаснет, новая приходит снизу по пружине стекла — как плеер Telegram при
/// переключении трека. Нужен ключ, отличающий содержимое (например, текст).
/// Вне движения v2 — сразу [child].
class LineSwap extends StatelessWidget {
  const LineSwap({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!motionV2Active || motionReduced(context)) return child;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 360),
      reverseDuration: const Duration(milliseconds: 220),
      switchInCurve: Springs.glassMorph.curve,
      switchOutCurve: TgCurves.ios,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.centerLeft,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (c, a) {
        final incoming = c.key == child.key;
        return FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, incoming ? 0.45 : -0.45),
              end: Offset.zero,
            ).animate(a),
            child: c,
          ),
        );
      },
      child: child,
    );
  }
}
