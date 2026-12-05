// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Плашка закреплённых сообщений (30.11.2026, слово владельца: «как у
// Telegram, но в нашем стиле; крутые айфоновские анимации, иконки, которые
// перетекают одна в другую, пружинные»).
//
// Устройство — как у Telegram: слева деления (по одному на закреплённое,
// текущее подсвечено), мини-фото, если в сообщении фото или видео, заголовок
// «Закреплённое 2 из 3» и строка текста; справа — значок списка, когда
// закреплённых больше одного. Всё, что меняется, меняется движением:
//   • деления: подсветка переезжает пружиной;
//   • мини-фото: старое уменьшается и гаснет, новое «выпрыгивает» с отскоком;
//   • заголовок и текст: въезжают сверху (к более давнему) или снизу;
//   • значок: скрепка ↔ список — замена как у символов iOS (размытие,
//     сжатие, отскок), нажатие — «подпрыгивание».

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'header_tone.dart';

/// Пружинная кривая с перелётом (как отскок у iOS).
const Curve kPinSpring = Cubic(0.34, 1.56, 0.64, 1.0);

/// Длительность смены содержимого плашки.
const Duration kPinSwap = Duration(milliseconds: 420);

/// Что показывает плашка сейчас.
class PinnedBarData {
  const PinnedBarData({
    required this.id,
    required this.title,
    required this.text,
    this.thumb,
    this.kindIcon,
  });

  /// Ключ закреплённого — по нему понятно, что содержимое сменилось.
  final String id;
  final String title;
  final String text;

  /// Мини-фото (фото, видео, GIF) — уже готовый виджет 36×36.
  final Widget? thumb;

  /// Значок вида сообщения без картинки (голосовое, файл, стикер…).
  final IconData? kindIcon;
}

/// Плашка. Не рисует стекло — это делает островок вокруг неё.
class PinnedBar extends StatelessWidget {
  const PinnedBar({
    super.key,
    required this.data,
    required this.count,
    required this.position,
    required this.towardsOlder,
    required this.pinIcon,
    required this.listIcon,
    this.onTap,
    this.onLongPress,
    this.onList,
    this.listTooltip,
    this.trailing,
  });

  /// Доп. значок перед кнопкой (например, время отложенной отправки).
  final Widget? trailing;

  final PinnedBarData data;

  /// Сколько всего закреплённых.
  final int count;

  /// Номер показанного по времени сообщения: 0 — самое давнее.
  final int position;

  /// Сменили на более давнее (содержимое въезжает сверху).
  final bool towardsOlder;
  final IconData pinIcon;
  final IconData listIcon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onList;
  final String? listTooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Тон Telegram (header_tone.dart): линия, заголовок и значок — цвета
    // текста, не акцента.
    final accent = kTelegramHeaderTone
        ? theme.colorScheme.onSurface
        : theme.colorScheme.primary;
    final multi = count > 1;
    final visual = data.thumb ??
        (data.kindIcon == null
            ? null
            : _KindTile(icon: data.kindIcon!, color: accent));
    final slideFrom = towardsOlder ? -0.6 : 0.6;
    // Две строки в ячейке 50: крупный системный шрифт растит текст не больше
    // чем в 1,15 раза — иначе строки вылезли бы за пластину.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: _body(context, theme, accent, multi, visual, slideFrom),
    );
  }

  Widget _body(
    BuildContext context,
    ThemeData theme,
    Color accent,
    bool multi,
    Widget? visual,
    double slideFrom,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
          child: Row(
            children: [
              PinSegments(
                count: count,
                position: position,
                color: accent,
                height: 34,
              ),
              const SizedBox(width: 8),
              // Мини-фото: появляется и исчезает с пружиной по ширине.
              AnimatedSize(
                duration: kPinSwap,
                curve: kPinSpring,
                alignment: Alignment.centerLeft,
                child: visual == null
                    ? const SizedBox(width: 0, height: 36)
                    : Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SizedBox(
                          width: 36,
                          height: 36,
                          child: AnimatedSwitcher(
                            duration: kPinSwap,
                            switchInCurve: kPinSpring,
                            switchOutCurve: Curves.easeIn,
                            // Ячейка 36×36 — мини-фото заполняет её целиком.
                            layoutBuilder: (current, previous) => Stack(
                              fit: StackFit.expand,
                              children: [
                                ...previous,
                                if (current != null) current,
                              ],
                            ),
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim.drive(
                                CurveTween(curve: const Interval(0, 0.6)),
                              ),
                              child: ScaleTransition(
                                scale: anim.drive(Tween(begin: 0.55, end: 1.0)),
                                child: child,
                              ),
                            ),
                            child: KeyedSubtree(
                              key: ValueKey<String>('thumb:${data.id}'),
                              child: visual,
                            ),
                          ),
                        ),
                      ),
              ),
              Expanded(
                child: _SlideSwap(
                  id: data.id,
                  from: slideFrom,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: kTelegramHeaderTone
                            // Telegram: medium 15 цвета текста.
                            ? theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                height: 1.1,
                                letterSpacing: 0,
                                color: accent,
                              )
                            : theme.textTheme.labelMedium?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                              ),
                      ),
                      SizedBox(height: kTelegramHeaderTone ? 0 : 1),
                      Text(
                        data.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: kTelegramHeaderTone
                            // Telegram: regular 15 цвета текста.
                            ? theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                height: 1.1,
                                letterSpacing: 0,
                                color: theme.colorScheme.onSurface,
                              )
                            : theme.textTheme.bodyMedium?.copyWith(
                                height: 1.2,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 6), trailing!],
              const SizedBox(width: 4),
              // Скрепка ↔ список: одна закреплённая — скрепка (некуда
              // листать), несколько — список. Замена как у символов iOS.
              BounceOnTap(
                onTap: multi ? onList : onLongPress,
                tooltip: multi ? listTooltip : null,
                child: SymbolReplace(
                  child: Icon(
                    multi ? listIcon : pinIcon,
                    key: ValueKey<bool>(multi),
                    size: 20,
                    color: kTelegramHeaderTone || !multi
                        ? accent
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Заголовок и текст: новое въезжает сверху или снизу и проявляется, старое
/// уезжает в обратную сторону.
class _SlideSwap extends StatelessWidget {
  const _SlideSwap({required this.id, required this.from, required this.child});

  final String id;
  final double from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: kPinSwap,
        switchInCurve: kPinSpring,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.centerLeft,
          children: [...previous, if (current != null) current],
        ),
        transitionBuilder: (child, anim) {
          final incoming = child.key == ValueKey<String>(id);
          final offset = Tween<Offset>(
            begin: Offset(0, incoming ? from : -from),
            end: Offset.zero,
          ).animate(anim);
          return FadeTransition(
            opacity: anim,
            child: SlideTransition(position: offset, child: child),
          );
        },
        child: KeyedSubtree(key: ValueKey<String>(id), child: child),
      ),
    );
  }
}

/// Значок вида сообщения на месте мини-фото.
class _KindTile extends StatelessWidget {
  const _KindTile({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Center(child: Icon(icon, size: 19, color: color)),
    );
  }
}

/// Деления слева: по одному на закреплённое, текущее — ярким. Больше
/// четырёх — видно окно из четырёх, оно едет за текущим (как у Telegram).
/// Подсветка переезжает пружиной.
class PinSegments extends StatelessWidget {
  const PinSegments({
    super.key,
    required this.count,
    required this.position,
    required this.color,
    this.height = 34,
  });

  final int count;
  final int position;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final n = count < 1 ? 1 : count;
    // Как в ленте: сверху — самое давнее, внизу — последнее.
    final target = position.clamp(0, n - 1).toDouble();
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: target),
      duration: kPinSwap,
      curve: kPinSpring,
      builder: (context, active, _) => CustomPaint(
        size: Size(3, height),
        painter: _SegmentsPainter(count: n, active: active, color: color),
      ),
    );
  }
}

class _SegmentsPainter extends CustomPainter {
  _SegmentsPainter({
    required this.count,
    required this.active,
    required this.color,
  });

  final int count;
  final double active;
  final Color color;

  static const int _window = 4;
  static const double _gap = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final shown = count < _window ? count : _window;
    final seg = (size.height - _gap * (shown - 1)) / shown;
    final step = seg + _gap;
    // Окно едет так, чтобы текущее было видно.
    final first = count <= _window
        ? 0.0
        : (active - (_window - 1) / 2).clamp(0.0, (count - _window).toDouble());
    final r = Radius.circular(size.width / 2);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // Дорожка линии: Telegram — 50 % цвета отрезка.
    final dim = Paint()
      ..color = color.withValues(alpha: kTelegramHeaderTone ? 0.5 : 0.28);
    for (var i = 0; i < count; i++) {
      final top = (i - first) * step;
      if (top > size.height || top + seg < 0) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, top, size.width, seg), r),
        dim,
      );
    }
    final top = (active - first) * step;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, top, size.width, seg), r),
      Paint()..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SegmentsPainter old) =>
      old.count != count || old.active != active || old.color != color;
}

/// Замена значка как у символов iOS: старый сжимается и размывается, новый
/// проявляется из размытия с отскоком. Ребёнку нужен свой ключ.
class SymbolReplace extends StatelessWidget {
  const SymbolReplace({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 460),
      switchInCurve: kPinSpring,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => AnimatedBuilder(
        animation: anim,
        child: child,
        builder: (context, child) {
          final t = anim.value;
          final blur = (1 - t).clamp(0.0, 1.0) * 6;
          return Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 0.4 + 0.6 * t,
              child: blur < 0.05
                  ? child
                  : ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                      child: child,
                    ),
            ),
          );
        },
      ),
      child: child,
    );
  }
}

/// Нажатие на значок — «подпрыгивание» (как `.bounce` у символов iOS).
class BounceOnTap extends StatefulWidget {
  const BounceOnTap({super.key, required this.child, this.onTap, this.tooltip});

  final Widget child;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  State<BounceOnTap> createState() => _BounceOnTapState();
}

class _BounceOnTapState extends State<BounceOnTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tap() {
    _c.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap == null ? null : _tap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            child: widget.child,
            builder: (context, child) {
              // Вниз до 0,8 и пружиной обратно с перелётом.
              final t = _c.value;
              final s = t < 0.25
                  ? 1 - 0.2 * Curves.easeOut.transform(t / 0.25)
                  : 0.8 + 0.2 * kPinSpring.transform((t - 0.25) / 0.75);
              return Transform.scale(scale: s, child: child);
            },
          ),
        ),
      ),
    );
    final tip = widget.tooltip;
    return tip == null ? button : Tooltip(message: tip, child: button);
  }
}
