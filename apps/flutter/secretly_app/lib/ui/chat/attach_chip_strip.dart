// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Ряд категорий в листе скрепки, движение v2 (макет «Мармелад», решение
/// владельца 03.12.2026): квадратные кнопки — крупный живой значок сверху,
/// мелкая подпись снизу по центру. Капля выбора перетекает между разделами
/// пружиной стекла и вытягивается в полёте; под каплей значок и подпись
/// белые. Действия (Опрос, Тема, Событие) каплю не двигают.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion/marmalade_icons.dart';
import '../motion/motion.dart';
import '../motion/press_feedback.dart';
import '../motion/spring_value.dart';

/// Кнопка ряда.
class AttachChipItem {
  const AttachChipItem({
    required this.kind,
    required this.label,
    required this.onTap,
    this.tab = false,
  });

  final MarmaladeKind kind;
  final String label;

  /// `null` — недоступна (лист занят).
  final VoidCallback? onTap;

  /// Раздел листа (каплю двигает), а не действие.
  final bool tab;
}

/// Квадратная сторона кнопки при доступной ширине [width] и [count] кнопках:
/// 58, на тесном экране — меньше, но не меньше 52 (дальше ряд листается).
double attachChipSide(double width, int count) {
  if (count <= 0) return 58;
  const gap = AttachChipStrip.gap;
  final fit = (width - gap * (count - 1)) / count;
  return fit.clamp(52.0, 58.0);
}

class AttachChipStrip extends StatefulWidget {
  const AttachChipStrip({
    super.key,
    required this.items,
    required this.selected,
    required this.actionTop,
    required this.actionBottom,
  });

  final List<AttachChipItem> items;

  /// Номер выбранного раздела в [items]; −1 — капли нет.
  final int selected;
  final Color actionTop;
  final Color actionBottom;

  static const double gap = 4;
  static const double padding = 4;

  @override
  State<AttachChipStrip> createState() => _AttachChipStripState();
}

class _AttachChipStripState extends State<AttachChipStrip>
    with SingleTickerProviderStateMixin {
  late final SpringValue _pill = SpringValue(
    vsync: this,
    spring: Springs.glassMorph,
    value: math.max(0, widget.selected).toDouble(),
  );

  @override
  void didUpdateWidget(covariant AttachChipStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected && widget.selected >= 0) {
      final target = widget.selected.toDouble();
      if (motionReduced(context)) {
        _pill.snap(target);
      } else {
        _pill.to(target);
      }
    }
  }

  @override
  void dispose() {
    _pill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final n = widget.items.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final avail = math.max(
          0.0,
          constraints.maxWidth - AttachChipStrip.padding * 2,
        );
        final side = attachChipSide(avail, n);
        const gap = AttachChipStrip.gap;
        final rowW = side * n + gap * math.max(0, n - 1);
        final step = side + gap;
        final row = SizedBox(
                width: rowW,
                height: side,
                child: AnimatedBuilder(
                  animation: _pill.animation,
                  builder: (context, _) {
                    final x = _pill.value;
                    final pillOn = widget.selected >= 0;
                    // Капля в полёте вытягивается и чуть сплющивается.
                    final v = _pill.velocity * step;
                    final st = _tanh(v.abs() / 900);
                    final pw = side * (1 + 0.12 * st);
                    final ph = side * (1 - 0.1 * st);
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        if (pillOn)
                          Positioned(
                            left: x * step + (side - pw) / 2,
                            top: (side - ph) / 2,
                            width: pw,
                            height: ph,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      widget.actionTop,
                                      widget.actionBottom,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        for (var i = 0; i < n; i++)
                          Positioned(
                            left: i * step,
                            top: 0,
                            width: side,
                            height: side,
                            child: _tile(
                              cs,
                              widget.items[i],
                              selected: i == widget.selected,
                              // Насколько капля под кнопкой.
                              under: pillOn
                                  ? (1 - (x - i).abs()).clamp(0.0, 1.0)
                                  : 0.0,
                            ),
                          ),
                      ],
                    );
                  },
                ),
        );
        // Помещаются — остров по кнопкам (3 категории в личном чате —
        // маленький, по центру); нет — ряд листается во всю ширину.
        if (rowW <= avail + 0.5) {
          return Align(
            widthFactor: 1,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.all(AttachChipStrip.padding),
              child: row,
            ),
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(AttachChipStrip.padding),
          child: row,
        );
      },
    );
  }

  Widget _tile(
    ColorScheme cs,
    AttachChipItem item, {
    required bool selected,
    required double under,
  }) {
    final icon = Color.lerp(
      cs.onSurface.withValues(alpha: 0.72),
      Colors.white,
      under,
    )!;
    final text = Color.lerp(
      cs.onSurface.withValues(alpha: 0.78),
      Colors.white,
      under,
    )!;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
    return Semantics(
      button: true,
      selected: item.tab && selected,
      label: item.label,
      excludeSemantics: true,
      child: PressFeedback(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: item.onTap,
          // Без своей подложки (владелец, 03.12.2026: «матовый фон под
          // кнопками — неправильно»): кнопка — значок и подпись прямо на
          // стекле острова, выделяет только капля.
          child: MarmaladeTapArea(
            child: SizedBox.expand(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MarmaladeIcon(item.kind, size: 24, color: icon),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.label,
                        maxLines: 1,
                        softWrap: false,
                        textScaler: scaler,
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                          color: text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static double _tanh(double x) {
    final e = math.exp(-2 * x);
    return (1 - e) / (1 + e);
  }
}
