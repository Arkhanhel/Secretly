// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Текст со «счётчиком»: меняются только те знаки, что изменились, и
/// уезжают вверх (число выросло) или вниз (уменьшилось), как
/// `AnimatedTextComponent` Telegram iOS в «Выбрано N» (движение v2,
/// docs/TZ_MOTION_TELEGRAM_2026-12.md, § 9). Остальные знаки стоят на месте.
///
/// Вне движения v2 и при «Уменьшить движение» — обычный [Text].
library;

import 'package:flutter/widgets.dart';

import 'motion.dart';

class RollingText extends StatefulWidget {
  const RollingText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<RollingText> createState() => _RollingTextState();
}

class _RollingTextState extends State<RollingText> {
  bool _up = true;

  /// Слова до числа, число, слова после: катится всё число целиком
  /// (иначе «19» → «20» оставило бы «0» стоять отдельно).
  static (String, String, String) _split(String now) {
    final m = RegExp(r'\d+').firstMatch(now);
    if (m == null) return ('', now, '');
    return (now.substring(0, m.start), m.group(0)!, now.substring(m.end));
  }

  static int? _number(String s) {
    final m = RegExp(r'\d+').firstMatch(s);
    return m == null ? null : int.tryParse(m.group(0)!);
  }

  @override
  void didUpdateWidget(RollingText old) {
    super.didUpdateWidget(old);
    if (old.text == widget.text) return;
    final a = _number(old.text);
    final b = _number(widget.text);
    _up = a == null || b == null || b >= a;
  }

  @override
  Widget build(BuildContext context) {
    if (!motionV2Active || motionReduced(context)) {
      return Text(widget.text, style: widget.style, maxLines: 1);
    }
    // Общее начало и конец стоят; катится только изменившаяся середина
    // («Выбрано 9» → «Выбрано 10»: катится «9» → «10»). Цельные куски
    // текста — без потери кернинга.
    final (head, mid, tail) = _split(widget.text);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (head.isNotEmpty) Text(head, style: widget.style, maxLines: 1),
        ClipRect(
          clipper: const _VerticalBleed(),
          child: AnimatedSize(
            duration: Springs.glassMorph.settle,
            curve: Springs.glassMorph.curve,
            alignment: Alignment.centerLeft,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              reverseDuration: const Duration(milliseconds: 220),
              switchInCurve: Springs.glassMorph.curve,
              switchOutCurve: TgCurves.ios,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.centerLeft,
                clipBehavior: Clip.none,
                children: [...previous, if (current != null) current],
              ),
              transitionBuilder: (child, anim) {
                final incoming = child.key == ValueKey<String>(mid);
                // Входящий — снизу (рост) или сверху; уходящий — в обратную.
                final from = _up == incoming ? 0.7 : -0.7;
                return FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(0, from),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                );
              },
              child: Text(
                mid,
                key: ValueKey<String>(mid),
                style: widget.style,
                maxLines: 1,
              ),
            ),
          ),
        ),
        if (tail.isNotEmpty) Text(tail, style: widget.style, maxLines: 1),
      ],
    );
  }
}

/// Обрезка только по бокам: цифры уезжают вверх и вниз за строку на
/// полвысоты и не режутся, но не наезжают на соседние слова.
class _VerticalBleed extends CustomClipper<Rect> {
  const _VerticalBleed();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-1, -size.height, size.width + 1, size.height * 2);

  @override
  bool shouldReclip(_VerticalBleed oldClipper) => false;
}
