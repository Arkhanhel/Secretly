// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Верхние острова главного экрана, v3: слева название приложения — нажатие
/// открывает меню (бывший «⋯»), шеврон поворачивается; справа «+» (что
/// создать — зависит от раздела) и «Контакты». Поиск переехал вниз.
///
/// Это только СОДЕРЖИМОЕ островков: сами стеклянные рамки и их превращение в
/// режим выделения остаются у `MorphingSelectionIslands` каждого раздела.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../animations/dialog_transitions.dart';
import '../icons/app_icons.dart';
import '../motion/glyph_swap.dart';
import '../motion/marmalade_icons.dart';
import '../motion/motion.dart' show motionV2Active;
import '../motion/press_feedback.dart';
import '../widgets/apple_menu.dart';
import 'home_islands.dart' show HomeTab;
import 'home_shell_scope.dart';

/// Ширина правого островка с «+» и «Контакты».
const double kHomeTopActionsWidth = 100;

/// Ширина правого островка без «+» (раздел профиля).
const double kHomeTopActionsNarrowWidth = 56;

/// Пункт меню «+».
class HomePlusAction {
  const HomePlusAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

/// Левый островок: название приложения + шеврон.
class HomeTitleIslandContent extends StatelessWidget {
  const HomeTitleIslandContent({
    super.key,
    required this.brand,
    required this.onTap,
    required this.menuOpen,
    required this.semanticLabel,
  });

  final Widget brand;
  final VoidCallback onTap;
  final bool menuOpen;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      button: true,
      expanded: menuOpen,
      label: semanticLabel,
      child: PressFeedback(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: brand),
              const SizedBox(width: 6),
              // v2: шеврон выворачивается — середина ведёт, концы догоняют.
              if (motionV2Active)
                MarmaladeIcon(
                  MarmaladeKind.chevron,
                  size: 14,
                  open: menuOpen,
                  strokeScale: 2.1,
                  color: color.withValues(alpha: 0.7),
                )
              else
                AnimatedRotation(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  turns: menuOpen ? 0.5 : 0,
                  child: Icon(
                    AppIcons.chevronDown,
                    size: 14,
                    color: color.withValues(alpha: 0.7),
                  ),
                ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}

/// Правый островок: «+» и «Контакты».
class HomeTopActionsContent extends StatefulWidget {
  const HomeTopActionsContent({
    super.key,
    required this.plus,
    required this.contactsActive,
    required this.onContacts,
    required this.plusLabel,
    required this.contactsLabel,
  });

  /// Пусто — «+» нет (раздел профиля).
  final List<HomePlusAction> plus;
  final bool contactsActive;
  final VoidCallback onContacts;
  final String plusLabel;
  final String contactsLabel;

  @override
  State<HomeTopActionsContent> createState() => _HomeTopActionsContentState();
}

class _HomeTopActionsContentState extends State<HomeTopActionsContent> {
  bool _plusOpen = false;

  Future<void> _openPlus() async {
    HapticFeedback.selectionClick();
    setState(() => _plusOpen = true);
    final picked = await showFrostedPopup<int>(
      context: context,
      alignment: Alignment.topRight,
      builder: (context) {
        return SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              Positioned(
                top: 58,
                right: 10,
                child: FrostedPopupContainer(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 220,
                      maxWidth: 260,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < widget.plus.length; i++)
                          AppMenuRow(
                            title: widget.plus[i].label,
                            icon: widget.plus[i].icon,
                            onTap: () => Navigator.of(context).pop(i),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted) return;
    setState(() => _plusOpen = false);
    if (picked != null && picked >= 0 && picked < widget.plus.length) {
      widget.plus[picked].onTap();
    }
  }

  /// v2: касание кнопки встряхивает значок («желе»).
  Widget _tapArea(Widget child) =>
      motionV2Active ? MarmaladeTapArea(child: child) : child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final onSurface = cs.onSurface;
    Widget button({
      required String label,
      required Widget icon,
      required VoidCallback onTap,
      bool active = false,
    }) {
      return Semantics(
        button: true,
        selected: active,
        label: label,
        child: PressFeedback(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: _tapArea(AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 44,
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: active
                    ? onSurface.withValues(alpha: 0.12)
                    : Colors.transparent,
              ),
              alignment: Alignment.center,
              child: icon,
            )),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.plus.isNotEmpty)
          button(
            label: widget.plusLabel,
            active: _plusOpen,
            onTap: _openPlus,
            // v2: «+» ↔ «×» — две черты на своих пружинах, вторая отстаёт.
            icon: motionV2Active
                ? MarmaladeIcon(
                    MarmaladeKind.plus,
                    size: 26,
                    open: _plusOpen,
                    color: cs.primary,
                  )
                : AnimatedRotation(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    turns: _plusOpen ? 0.125 : 0,
                    child: Icon(AppIcons.add, size: 26, color: cs.primary),
                  ),
          ),
        button(
          label: widget.contactsLabel,
          active: widget.contactsActive,
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onContacts();
          },
          // v2: «Мармелад» — выбранный наливается каплей изнутри контура.
          icon: motionV2Active
              ? MarmaladeIcon(
                  MarmaladeKind.contacts,
                  size: 22,
                  filled: widget.contactsActive,
                  color: widget.contactsActive ? cs.primary : onSurface,
                )
              : GlyphSwap.wrap(
            Icon(
              widget.contactsActive
                  ? AppIcons.contactsFilled
                  : AppIcons.contacts,
              key: ValueKey<bool>(widget.contactsActive),
              size: 22,
              color: widget.contactsActive ? cs.primary : onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

/// Название раздела в отдельном островке посередине шапки (21.11, решение
/// владельца): между названием приложения и «+».
///
/// Занимает только свободное место между боковыми островками. Длинное
/// название («Discussions», «Kontakte») не вылезает: надпись плавно
/// уменьшается целиком; на совсем узком месте (крупный шрифт на маленьком
/// экране) островок не показывается вовсе, а не мнётся.
class HomeSectionIsland extends StatelessWidget {
  const HomeSectionIsland({
    super.key,
    required this.title,
    required this.island,
    this.rowTitles,
  });

  final String title;

  /// v2: названия ряда [Чаты, Комнаты]. Островок шириной в самое длинное
  /// из них (одинаковый в обоих разделах), а надпись катится за пальцем
  /// при листании — шапка стоит, меняется только слово.
  final List<String>? rowTitles;

  /// Рамка островка той же формы, что у соседних (стекло/матовое).
  final Widget Function(Widget child) island;

  /// Меньше этого места — островка нет.
  static const double minWidth = 64;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < minWidth) return const SizedBox.shrink();
        // Текст не крупнее 1,3 от обычного: островок фиксированной высоты.
        final scaler = MediaQuery.textScalerOf(
          context,
        ).clamp(maxScaleFactor: 1.3);
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: c.maxWidth),
            child: Semantics(
              header: true,
              label: title,
              excludeSemantics: true,
              child: island(
                // По центру по высоте; не помещается — плавно уменьшается
                // целиком (без многоточия и обрезки).
                Align(
                  widthFactor: 1,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: rowTitles != null && rowTitles!.length == 2
                        ? HomeRowTitle(
                            titles: rowTitles!,
                            scaler: scaler,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: color,
                            ),
                          )
                        : Text(
                            title,
                            maxLines: 1,
                            softWrap: false,
                            textScaler: scaler,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: color,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Шапка ряда Чаты | Комнаты (движение v2, 03.12.2026) ─────────────────────

/// Положение ряда по самому листанию страниц: 0 — Чаты, 1 — Комнаты
/// (дробное — посреди свайпа). `null` — не в ряду или размеров ещё нет.
///
/// Берётся из прокрутки самого `TabBarView`, а не из `TabController`:
/// по нажатию на вкладку контроллер и страницы идут разными кривыми, и
/// шапка, приколотая по контроллеру, дрожала бы.
double? homeRowPageOf(ScrollPosition? p) {
  if (p == null || !p.hasPixels || !p.hasViewportDimension) return null;
  final w = p.viewportDimension;
  if (w <= 0) return null;
  return p.pixels / w;
}

ScrollPosition? _rowScroll(BuildContext context) =>
    Scrollable.maybeOf(context, axis: Axis.horizontal)?.position;

/// Название раздела, катящееся за пальцем: «Чаты» уходит вверх и гаснет,
/// «Комнаты» приходит снизу. Ширина — по самому длинному названию, поэтому
/// островок одного размера в обоих разделах.
class HomeRowTitle extends StatelessWidget {
  const HomeRowTitle({
    super.key,
    required this.titles,
    required this.style,
    required this.scaler,
  });

  final List<String> titles;
  final TextStyle style;
  final TextScaler scaler;

  @override
  Widget build(BuildContext context) {
    final pos = _rowScroll(context);
    final home = HomeShellScope.maybeOf(context);
    final rest = home?.tab == HomeTab.rooms ? 1.0 : 0.0;
    Widget at(double p) {
      final t = p.clamp(0.0, 1.0);
      Widget word(int i, double dy, double opacity) => Transform.translate(
        offset: Offset(0, dy),
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Text(
            titles[i],
            maxLines: 1,
            softWrap: false,
            textScaler: scaler,
            style: style,
          ),
        ),
      );
      return Stack(
        alignment: Alignment.center,
        children: [
          word(0, -t * 12, (0.7 - t) / 0.5),
          word(1, (1 - t) * 12, (t - 0.3) / 0.5),
        ],
      );
    }

    if (pos == null) return at(rest);
    return ListenableBuilder(
      listenable: pos,
      builder: (context, _) => at(homeRowPageOf(pos) ?? rest),
    );
  }
}

/// Порог передачи шапки ряда, pt от покоя на Чатах: ближе — видна шапка
/// Чатов, дальше — Комнат. Ровно одна в любой кадр; 1 pt — страница Комнат
/// в этот миг ещё точно в ряду (при долях пикселя её уже нет).
const double kHomeRowHandoffPx = 1.0;

/// Шапка раздела в ряду Чаты | Комнаты: при листании она СТОИТ — острова не
/// уезжают вместе со страницей, меняется только название посередине
/// (решение владельца 03.12.2026). Обе шапки одинаковы по форме, поэтому
/// видна одна: Комнаты — всё время, пока ряд сдвинут дальше порога
/// [kHomeRowHandoffPx] (их страница рисуется последней — шапка поверх обеих),
/// Чаты — только в покое на Чатах. Вне v2, вне ряда или без листания — шапка как была.
class HomeRowHeader extends StatelessWidget implements PreferredSizeWidget {
  const HomeRowHeader({super.key, required this.page, required this.child});

  /// 0 — Чаты, 1 — Комнаты.
  final int page;
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => child.preferredSize;

  @override
  Widget build(BuildContext context) {
    if (!motionV2Active || HomeShellScope.maybeOf(context) == null) {
      return child;
    }
    final pos = _rowScroll(context);
    if (pos == null) return child;
    return ListenableBuilder(
      listenable: pos,
      child: child,
      builder: (context, child) {
        final p = homeRowPageOf(pos);
        final dx = p == null ? 0.0 : (p - page) * pos.viewportDimension;
        // 🔴 Строго одна: у самой цели (последние доли пикселя торможения
        // Комнаты → Чаты) обе шапки рисовались одна над другой — двойное
        // стекло вспыхивало (владелец, 03.12.2026: «что-то моргает»).
        final px = p == null ? 0.0 : p * pos.viewportDimension;
        final shown = p == null ||
            (page == 0 ? px <= kHomeRowHandoffPx : px > kHomeRowHandoffPx);
        // Форма дерева постоянна: шапка не пересоздаётся при листании.
        return IgnorePointer(
          ignoring: !shown,
          child: Opacity(
            opacity: shown ? 1 : 0,
            child: Transform.translate(offset: Offset(dx, 0), child: child),
          ),
        );
      },
    );
  }
}
