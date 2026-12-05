// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../design/tokens.dart';
import '../primitives/avatar.dart';
import '../primitives/desktop_tooltip.dart';
import '../primitives/glass.dart';
import '../primitives/hover_listener.dart';
import '../primitives/motion_widgets.dart';
import '../primitives/size_reporter.dart';
import 'sidebar.dart' show ConnectionStatus, DesktopSection;

/// · ЛЕВАЯ ПАНЕЛЬ ОСТРОВАМИ ВМЕСТО РЕЙКИ ЗНАЧКОВ (01.12.2026, макет владельца
/// «Secretly Desktop Islands»).
///
/// Рейка слева ушла: её разделы стали островами внизу панели списка — как на
/// телефоне. Слева «Профиль · Настройки», справа «Чаты · Комнаты» с ползущей
/// подсветкой. Звонки — кнопкой в верхнем острове рядом с поиском, контакты —
/// пунктом меню «+» (и по-прежнему Cmd 4).
///
/// 🔴 Обратная правка — одна константа: `false` возвращает рейку целиком,
/// старый код рейки не тронут.
const bool kDesktopIslandsNav = true;

/// Отступы островов от краёв панели.
const double kNavIslandSide = 14;
const double kNavIslandSideCompact = 10;
const double kNavIslandBottom = 16;

/// Высота островов в развёрнутой панели.
const double kNavIslandHeight = 62;

/// Сколько места снизу занимают острова — на столько список отступает, чтобы
/// последняя строка выезжала из-под стекла.
double navIslandsInset({required bool compact}) {
  if (!compact) return kNavIslandBottom + kNavIslandHeight + 12;
  // Два вертикальных острова по две кнопки.
  return kNavIslandBottom + 2 * _kCompactIslandH + 10 + 14;
}

const double _kCompactBtn = 46;
const double _kCompactIslandH = _kCompactBtn * 2 + 10;

/// Пружина «как у iPhone»: лёгкий перелёт и успокоение.
const Cubic _kSpring = Cubic(0.34, 1.3, 0.64, 1);
const Duration _kIndicator = Duration(milliseconds: 460);

/// Данные островов — то, что прежде получала рейка.
class NavIslandsData {
  const NavIslandsData({
    this.chatsUnread = 0,
    this.roomsUnread = 0,
    this.selfName = '',
    this.selfAvatarPath,
    this.selfFrameId,
    this.supportUnread = 0,
    this.supportAwaiting = false,
    this.connectionStatus = ConnectionStatus.connected,
  });

  final int chatsUnread;
  final int roomsUnread;
  final String selfName;
  final String? selfAvatarPath;
  final String? selfFrameId;
  final int supportUnread;
  final bool supportAwaiting;
  final ConnectionStatus connectionStatus;
}

/// Нижние острова панели списка.
class DesktopNavIslands extends StatelessWidget {
  const DesktopNavIslands({
    super.key,
    required this.active,
    required this.onSelect,
    required this.data,
    this.compact = false,
    this.onOpenProfile,
    this.onOpenSettings,
  });

  final DesktopSection active;
  final ValueChanged<DesktopSection> onSelect;
  final NavIslandsData data;
  final bool compact;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = DColors.of(context);
    final (dotColor, statusLabel) = switch (data.connectionStatus) {
      ConnectionStatus.connected => (c.success, l10n.desktopRailConnected),
      ConnectionStatus.connecting => (c.warning, l10n.desktopRailConnecting),
      ConnectionStatus.offline => (c.danger, l10n.desktopRailOffline),
    };

    final profile = _NavButton(
      label: l10n.tabProfile,
      tooltip: l10n.desktopRailProfile(statusLabel),
      compact: compact,
      onTap: onOpenProfile,
      iconBuilder: (active, size) => _SelfAvatar(
        name: data.selfName,
        avatarPath: data.selfAvatarPath,
        frameId: data.selfFrameId,
        dotColor: dotColor,
        // 🔴 Портрет крупный (01.12.2026, владелец: «у моего профиля рамка, она
        // должна быть поверх заметна»): на 26 точках кольцо рамки терялось.
        size: compact ? 38 : 42,
      ),
    );
    final settings = _NavButton(
      label: l10n.settingsTitle,
      tooltip: l10n.desktopRailSettings,
      compact: compact,
      onTap: onOpenSettings,
      icon: CupertinoIcons.gear_alt,
      activeIcon: CupertinoIcons.gear_alt_fill,
      badge: data.supportUnread,
      badgeDot: data.supportAwaiting,
      spinOnPress: true,
    );
    final tabs = <_TabSpec>[
      _TabSpec(
        section: DesktopSection.chats,
        label: l10n.chatsTitle,
        icon: CupertinoIcons.chat_bubble_2,
        activeIcon: CupertinoIcons.chat_bubble_2_fill,
        badge: data.chatsUnread,
        shortcut: 'Cmd 1',
      ),
      _TabSpec(
        section: DesktopSection.rooms,
        label: l10n.desktopChatsRooms,
        icon: CupertinoIcons.person_3,
        activeIcon: CupertinoIcons.person_3_fill,
        badge: data.roomsUnread,
        shortcut: 'Cmd 2',
      ),
    ];

    final tabsIsland = _TabsIsland(
      tabs: tabs,
      active: active,
      onSelect: onSelect,
      compact: compact,
    );

    if (compact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          tabsIsland,
          const SizedBox(height: 10),
          _Island(
            compact: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [settings, profile],
            ),
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (ctx, box) {
        // Левый остров — две кнопки без подписей (01.12.2026, владелец:
        // «убрать надписи, значки крупнее»).
        // Во время сворачивания уходящая широкая раскладка на миг стоит в
        // столбике — она держит свою ширину и обрезается, а не сминается.
        const minW = 232.0;
        final w = box.maxWidth < minW ? minW : box.maxWidth;
        final leftW = ((w - 12) * 0.38).clamp(112.0, 128.0);
        final row = Row(
          children: [
            SizedBox(
              width: leftW,
              child: _Island(
                child: Row(
                  children: [
                    Expanded(child: profile),
                    Expanded(child: settings),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: tabsIsland),
          ],
        );
        if (box.maxWidth >= minW) return row;
        return SizedBox(
          height: kNavIslandHeight,
          child: ClipRect(
            child: OverflowBox(
              minWidth: w,
              maxWidth: w,
              alignment: Alignment.centerLeft,
              child: row,
            ),
          ),
        );
      },
    );
  }
}

/// Рамка панели списка: сам список во всю высоту, острова плавают над его
/// нижним краем, а под ними — затенение цветом панели.
///
/// Список узнаёт об островах через `MediaQuery.padding.bottom`: так строки
/// доезжают до самого низа и уходят под стекло, а последняя всё равно
/// прокручивается выше островов.
class DesktopNavFrame extends StatefulWidget {
  const DesktopNavFrame({
    super.key,
    required this.list,
    required this.islands,
    required this.compact,
    this.callIsland,
  });

  final Widget list;
  final Widget islands;
  final bool compact;

  /// Идущий звонок — островом над нижними (см. `DesktopActiveCallBar.island`).
  /// Сам сворачивается в ноль, когда звонка нет.
  final Widget? callIsland;

  @override
  State<DesktopNavFrame> createState() => _DesktopNavFrameState();
}

class _DesktopNavFrameState extends State<DesktopNavFrame> {
  /// Высота столбика островов — мерится, а не угадывается: остров звонка
  /// появляется и исчезает, и список должен отступать ровно на столько.
  double? _islandsHeight;

  @override
  void didUpdateWidget(DesktopNavFrame old) {
    super.didUpdateWidget(old);
    if (old.compact != widget.compact) _islandsHeight = null;
  }

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    final compact = widget.compact;
    final measured = _islandsHeight;
    final inset = measured == null
        ? navIslandsInset(compact: compact)
        : kNavIslandBottom + measured + 12;
    final mq = MediaQuery.of(context);
    final side = compact ? kNavIslandSideCompact : kNavIslandSide;
    return Stack(
      children: [
        Positioned.fill(
          child: MediaQuery(
            data: mq.copyWith(
              padding: mq.padding.copyWith(bottom: mq.padding.bottom + inset),
            ),
            child: widget.list,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: inset + 36,
          child: DesktopEdgeShade(color: c.chatList, fromTop: false),
        ),
        Positioned(
          left: side,
          right: side,
          bottom: kNavIslandBottom,
          // Свернуть/развернуть — без рывка: новая раскладка проявляется на
          // месте прежней.
          child: DesktopSizeReporter(
            onSize: (s) {
              if (!mounted) return;
              final h = s.height;
              if (_islandsHeight != null &&
                  (h - _islandsHeight!).abs() < 0.5) {
                return;
              }
              setState(() => _islandsHeight = h);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ?widget.callIsland,
                AnimatedSwitcher(
            duration: DMotion.of(context, DMotion.medium),
            switchInCurve: DMotion.decelerate,
            switchOutCurve: DMotion.accelerate,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1).animate(a),
                alignment: Alignment.bottomCenter,
                child: child,
              ),
            ),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.bottomCenter,
              children: [...previous, if (current != null) current],
            ),
            child: KeyedSubtree(
              key: ValueKey<bool>(compact),
              child: widget.islands,
            ),
          ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Остров ─────────────────────────────────────────────────────────────────

class _Island extends StatelessWidget {
  const _Island({required this.child, this.compact = false});

  final Widget child;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    final radius = compact ? 28.0 : kNavIslandHeight / 2;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: c.isDark ? 0.45 : 0.12),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: DesktopGlass(
        radius: radius,
        padding: const EdgeInsets.all(5),
        child: SizedBox(
          height: compact ? null : kNavIslandHeight - 10,
          width: compact ? _kCompactBtn : null,
          child: child,
        ),
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec({
    required this.section,
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.badge,
    required this.shortcut,
  });

  final DesktopSection section;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badge;
  final String shortcut;
}

/// «Чаты · Комнаты» с подсветкой, которая переползает пружиной.
///
/// В разделах, которых здесь нет (звонки, контакты), подсветка гаснет на
/// месте, а не уезжает: так видно, откуда человек ушёл.
class _TabsIsland extends StatelessWidget {
  const _TabsIsland({
    required this.tabs,
    required this.active,
    required this.onSelect,
    required this.compact,
  });

  final List<_TabSpec> tabs;
  final DesktopSection active;
  final ValueChanged<DesktopSection> onSelect;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    final index = tabs.indexWhere((t) => t.section == active);
    final shown = index >= 0;
    final reduce = DMotion.reduced(context);

    final buttons = [
      for (final t in tabs)
        _NavButton(
          label: t.label,
          tooltip: '${t.label} · ${t.shortcut}',
          compact: compact,
          active: t.section == active,
          icon: t.icon,
          activeIcon: t.activeIcon,
          badge: t.badge,
          onTap: () => onSelect(t.section),
        ),
    ];

    return _Island(
      compact: compact,
      child: LayoutBuilder(
        builder: (ctx, box) {
          final n = tabs.length;
          final pillW = compact ? _kCompactBtn : box.maxWidth / n;
          final pillH = compact ? _kCompactBtn : box.maxHeight;
          final at = (index < 0 ? 0 : index).toDouble();
          final pill = AnimatedPositioned(
            duration: reduce ? Duration.zero : _kIndicator,
            curve: _kSpring,
            left: compact ? 0 : at * pillW,
            top: compact ? at * (_kCompactBtn + 10) : 0,
            width: pillW,
            height: pillH,
            child: AnimatedOpacity(
              duration: DMotion.of(context, DMotion.medium),
              opacity: shown ? 1 : 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(
                    compact ? _kCompactBtn / 2 : pillH / 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              pill,
              if (compact)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [buttons[0], const SizedBox(height: 10), buttons[1]],
                )
              else
                Row(
                  children: [for (final b in buttons) Expanded(child: b)],
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Кнопка острова: значок над подписью; в свёрнутой панели — один значок с
/// подсказкой.
///
/// Нажатие «как у iPhone»: значок проседает, а отпущенный — возвращается с
/// лёгким перелётом. Выбранный раздел меняет контурный значок на залитый.
class _NavButton extends StatefulWidget {
  const _NavButton({
    required this.label,
    required this.tooltip,
    required this.compact,
    this.onTap,
    this.icon,
    this.activeIcon,
    this.iconBuilder,
    this.active = false,
    this.badge = 0,
    this.badgeDot = false,
    this.spinOnPress = false,
  });

  final String label;
  final String tooltip;
  final bool compact;
  final VoidCallback? onTap;
  final IconData? icon;
  final IconData? activeIcon;
  final Widget Function(bool active, double size)? iconBuilder;
  final bool active;
  final int badge;
  final bool badgeDot;

  /// Шестерёнка проворачивается на нажатии.
  final bool spinOnPress;

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  int _turns = 0;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    final color = widget.active ? c.accentPrimary : c.textPrimary;
    // Без подписей — значки крупнее (подпись осталась в подсказке и для
    // экранного диктора).
    final iconSize = widget.compact ? 25.0 : 28.0;

    return DesktopTooltip(
      message: widget.tooltip,
      preferBelow: false,
      child: Semantics(
        button: true,
        selected: widget.active,
        label: widget.label,
        child: HoverListener(
          onTap: widget.onTap == null
              ? null
              : () {
                  if (widget.spinOnPress) setState(() => _turns++);
                  widget.onTap!();
                },
          builder: (ctx, hovered, pressed) {
            Widget glyph;
            if (widget.iconBuilder != null) {
              glyph = widget.iconBuilder!(widget.active, iconSize);
            } else {
              glyph = DMorphIcon(
                widget.active || (pressed && !widget.spinOnPress)
                    ? (widget.activeIcon ?? widget.icon!)
                    : widget.icon!,
                size: iconSize,
                color: color,
              );
              if (widget.spinOnPress) {
                glyph = AnimatedRotation(
                  turns: _turns / 6,
                  duration: DMotion.of(context, const Duration(milliseconds: 520)),
                  curve: _kSpring,
                  child: glyph,
                );
              }
            }
            glyph = Stack(
              clipBehavior: Clip.none,
              children: [
                glyph,
                if (widget.badge > 0)
                  Positioned(
                    left: iconSize - 8,
                    top: -7,
                    child: _Badge(count: widget.badge),
                  )
                else if (widget.badgeDot)
                  Positioned(
                    right: -3,
                    top: -2,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: c.unreadRail,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            );
            final scale = pressed ? 0.86 : (hovered ? 1.04 : 1.0);
            final body = AnimatedScale(
              scale: scale,
              duration: DMotion.of(
                context,
                pressed ? DMotion.press : const Duration(milliseconds: 380),
              ),
              curve: pressed ? DMotion.standard : DMotion.easeOutBack,
              child: widget.compact
                  ? SizedBox(
                      width: _kCompactBtn,
                      height: _kCompactBtn,
                      child: Center(child: glyph),
                    )
                  : SizedBox.expand(child: Center(child: glyph)),
            );
            return AnimatedContainer(
              duration: DMotion.of(context, DMotion.fast),
              decoration: BoxDecoration(
                color: hovered && !widget.active
                    ? (c.isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.04))
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(26),
              ),
              child: body,
            );
          },
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        // Счётчик раздела — цветом акцента, как на макете: красный остаётся
        // за пропущенным и ошибками.
        color: c.accentPrimary,
        borderRadius: BorderRadius.circular(9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: DMorphText(
        count > 99 ? '99+' : '$count',
        alignment: Alignment.center,
        style: const TextStyle(
          fontFamily: DType.family,
          fontSize: 10,
          height: 1.0,
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SelfAvatar extends StatelessWidget {
  const _SelfAvatar({
    required this.name,
    required this.avatarPath,
    required this.frameId,
    required this.dotColor,
    required this.size,
  });

  final String name;
  final String? avatarPath;
  final String? frameId;
  final Color dotColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Avatar(
          name: name.isEmpty ? '?' : name,
          image: Avatar.fileImage(avatarPath),
          frameId: frameId,
          allowAnimatedFrame: true,
          size: size,
        ),
        // Точка связи — на самом краю, чтобы не закрывать кольцо рамки.
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.black.withValues(alpha: 0.55),
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
