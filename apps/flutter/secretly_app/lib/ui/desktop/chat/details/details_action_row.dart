// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter/material.dart';

import '../../design/tokens.dart';
import '../../primitives/hover_listener.dart';
import '../../primitives/motion_widgets.dart';

class DetailsActionItem {
  const DetailsActionItem({
    required this.icon,
    required this.label,
    this.onPressed,
    this.active = false,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Visual "on" state — e.g. Mute is currently active.
  final bool active;

  /// Use danger color (e.g. Block).
  final bool danger;
}

/// Horizontal row of round action buttons (icon over label), Telegram-style.
/// Distributes items with equal flex; items wrap labels in 2 lines if needed.
class DetailsActionRow extends StatelessWidget {
  const DetailsActionRow({super.key, required this.items});

  final List<DetailsActionItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) children.add(const SizedBox(width: 8));
      children.add(Expanded(child: _ActionTile(item: items[i])));
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      // 🔴 НЕ `stretch`. Ряд лежит в колонке с прокруткой, то есть высота у
      // него неограниченная, а `stretch` требует от детей занять её целиком —
      // «BoxConstraints forces an infinite height», и вся правая панель
      // остаётся пустой. Плиткам растягиваться и не нужно: у них своя высота
      // 56, одна на всех.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.item});

  final DetailsActionItem item;

  /// Пружина «как у iPhone» — та же, что у островов левой панели.
  static const Cubic _spring = Cubic(0.34, 1.56, 0.64, 1);

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    final disabled = item.onPressed == null;
    final accent = item.danger ? c.danger : c.accentPrimary;
    final fg = disabled ? c.textDisabled : accent;
    // Плитка — кусочек стекла, как острова (макет «Desktop Islands»): в
    // светлой теме белая заливка пропадала на светлом фоне.
    final glass = c.isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.045);
    final glassHover = c.isDark
        ? Colors.white.withValues(alpha: 0.11)
        : Colors.black.withValues(alpha: 0.075);
    return Semantics(
      button: true,
      enabled: !disabled,
      selected: item.active,
      label: item.label,
      excludeSemantics: true,
      child: HoverListener(
        onTap: item.onPressed,
        cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
        builder: (ctx, hovered, pressed) {
          final bg = item.active
              ? accent.withValues(alpha: c.isDark ? 0.20 : 0.14)
              : (!disabled && hovered
                    ? (item.danger ? accent.withValues(alpha: 0.14) : glassHover)
                    : glass);
          return AnimatedScale(
            scale: pressed && !disabled ? 0.92 : 1,
            duration: DMotion.of(
              context,
              pressed ? DMotion.press : const Duration(milliseconds: 380),
            ),
            curve: pressed ? DMotion.standard : _spring,
            child: AnimatedContainer(
              duration: DMotion.of(context, DMotion.medium),
              curve: DMotion.standard,
              height: 62,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: c.isDark
                      ? Colors.white.withValues(alpha: hovered ? 0.10 : 0.06)
                      : Colors.black.withValues(alpha: 0.04),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  DMorphIcon(item.icon, size: 21, color: fg),
                  const SizedBox(height: 5),
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DType.tiny.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: disabled
                          ? c.textDisabled
                          : (item.danger ? accent : c.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
