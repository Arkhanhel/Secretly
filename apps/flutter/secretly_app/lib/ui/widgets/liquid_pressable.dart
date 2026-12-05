// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter/material.dart';
import '../motion/glass_touch.dart';
import '../motion/motion.dart';
import '../motion/spring_value.dart';

/// Telegram-style "press the jelly" feedback for icons that live ON our liquid
/// glass (2026-07-19). On tap-down the child squishes to [pressedScale] fast;
/// on release it springs back with a slight overshoot (elastic) so it reads
/// like poking soft glass.
///
/// Deliberately CHEAP: one AnimationController driving a single Transform.scale
/// — no shader, no layer, no repaint of anything but this widget. Nothing like
/// the per-frame cost of the glass itself, so it is safe to wrap many icons.
class LiquidPressable extends StatefulWidget {
  const LiquidPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.86,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enabled;

  @override
  State<LiquidPressable> createState() => _LiquidPressableState();
}

/// Drop-in replacement for an [IconButton] that sits on liquid glass: same
/// 48px hit target, but the icon squishes and springs on press (iOS feel)
/// instead of a material ripple.
class LiquidIconButton extends StatelessWidget {
  const LiquidIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 24,
    this.color,
  });

  final IconData icon;

  /// `null` disables the button — it dims and stops responding, matching
  /// [IconButton]'s contract. Passing a no-op closure instead would leave it
  /// looking tappable while silently doing nothing.
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final resolved = color ?? IconTheme.of(context).color;
    final btn = LiquidPressable(
      onTap: onPressed,
      enabled: enabled,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(
          icon,
          size: size,
          color: enabled ? resolved : resolved?.withValues(alpha: 0.38),
        ),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}

class _LiquidPressableState extends State<LiquidPressable>
    with SingleTickerProviderStateMixin {
  // Значение — сам масштаб, без границ: отпускание «желе» перелетает за 1,0.
  late final AnimationController _c = AnimationController.unbounded(
    vsync: this,
    value: 1.0,
  );

  @override
  void dispose() {
    final glass = _glass;
    _glass = null;
    if (glass != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => glass.pressCancel());
    }
    _c.dispose();
    super.dispose();
  }

  // Движение v2: значок стоит на стеклянном острове — сам не сжимается,
  // а поднимает остров (GlassTouch), как кнопки Telegram iOS 26.
  GlassTouchHandle? _glass;

  void _pointerDown(PointerDownEvent e) {
    if (!widget.enabled || motionReduced(context)) return;
    final glass = GlassTouch.maybeOf(context);
    if (glass == null || !glass.acceptsPress) return;
    _glass = glass;
    glass.pressDown(e);
  }

  void _pointerMove(PointerMoveEvent e) => _glass?.pressMove(e);

  void _pointerUp(PointerEvent e) {
    final glass = _glass;
    _glass = null;
    glass?.pressUp(e);
  }

  void _down(_) {
    if (!widget.enabled || _glass != null) return;
    _c.stop();
    _c.animateTo(
      widget.pressedScale,
      duration: const Duration(milliseconds: 90), // press-in
      curve: Motion.fade,
    );
  }

  void _up() {
    if (!widget.enabled || _glass != null) return;
    if (motionV2Active) {
      // Движение v2: отпускание — пружина стекла iOS 26 (ζ 0,375): кнопка
      // перелетает на ≈ 4 % и оседает, как будто ткнул в мягкое стекло.
      _c.springTo(1.0, Springs.glassPress);
      return;
    }
    _c.animateTo(
      1.0,
      duration: const Duration(milliseconds: 320), // spring-back
      curve: Motion.popElastic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _pointerDown,
      onPointerMove: _pointerMove,
      onPointerUp: _pointerUp,
      onPointerCancel: _pointerUp,
      child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _down,
      onTapUp: (_) => _up(),
      onTapCancel: _up,
      onTap: widget.enabled ? widget.onTap : null,
      child: ScaleTransition(scale: _c, child: widget.child),
      ),
    );
  }
}
