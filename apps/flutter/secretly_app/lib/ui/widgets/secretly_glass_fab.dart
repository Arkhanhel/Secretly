// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:ui';

import 'package:flutter/material.dart';

import '../motion/glass_touch.dart';
import '../motion/press_feedback.dart';

class SecretlyGlassFabButton extends StatelessWidget {
  const SecretlyGlassFabButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.dimension = 56,
    this.cornerRadius = 26,
    this.blurSigma = 20,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double dimension;
  final double cornerRadius;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // v2: вся круглая кнопка — стекло (рост +20 pt, блик, «желе»);
    // PressFeedback внутри отдаёт ей нажатие. Иначе — как было.
    return GlassTouch(
      shape: const CircleBorder(),
      listen: false,
      child: SizedBox.square(
      dimension: dimension,
      // Кнопка — круг, и размытие обрезается по кругу: со скруглённым
      // квадратом (26 при 56) по углам вокруг круга был светлый ореол.
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary.withValues(alpha: 0.90),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.30),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.14),
                  blurRadius: 8,
                  spreadRadius: -2,
                  offset: const Offset(-1, -1),
                ),
              ],
            ),
            child: PressFeedback(child: IconButton(
              tooltip: tooltip,
              color: colors.onPrimary,
              onPressed: onPressed,
              icon: icon,
            )),
          ),
        ),
      ),
    ),
    );
  }
}