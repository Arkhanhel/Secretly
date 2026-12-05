// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../design/tokens.dart';
import '../primitives/desktop_tooltip.dart';
import '../primitives/glass.dart';
import '../primitives/hover_listener.dart';
import '../primitives/motion_widgets.dart';

/// · ВЕРХНИЕ ОСТРОВА ПАНЕЛИ СПИСКА (01.12.2026, макет «Desktop Islands»).
///
/// Поиск — капсулой во всю ширину с подсказкой ⌘K справа; рядом отдельный
/// остров действий: звонки и «+». Высота у обоих одна — 44 точки, чтобы
/// они читались одной строкой.
const double kListIslandHeight = 44;

const Cubic _kSpring = Cubic(0.34, 1.56, 0.64, 1);

/// Тень острова — одна на все острова панели.
List<BoxShadow> listIslandShadow(DColorSet c) => <BoxShadow>[
  BoxShadow(
    color: Colors.black.withValues(alpha: c.isDark ? 0.35 : 0.10),
    blurRadius: 30,
    offset: const Offset(0, 8),
  ),
];

/// Поле поиска капсулой.
class ListSearchIsland extends StatefulWidget {
  const ListSearchIsland({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
    this.onOpenSpotlight,
    this.onFilters,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  /// Подсказка ⌘K — открыть общий поиск по командам.
  final VoidCallback? onOpenSpotlight;

  /// Папки — значок внутри капсулы, только в «Чатах».
  final void Function(Offset globalPosition)? onFilters;

  @override
  State<ListSearchIsland> createState() => _ListSearchIslandState();
}

class _ListSearchIslandState extends State<ListSearchIsland> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
    widget.controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(covariant ListSearchIsland old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onText);
      widget.controller.addListener(_onText);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    widget.controller.removeListener(_onText);
    super.dispose();
  }

  void _onFocus() {
    if (mounted) setState(() => _focused = widget.focusNode.hasFocus);
  }

  void _onText() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = DColors.of(context);
    final hasText = widget.controller.text.isNotEmpty;

    const radius = kListIslandHeight / 2;

    final trailing = hasText
        ? _ClearButton(
            key: const ValueKey<String>('clear'),
            tooltip: l10n.clear,
            onTap: widget.onClear,
          )
        : Row(
            key: const ValueKey<String>('chips'),
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.onFilters != null)
                _InlineIcon(
                  icon: CupertinoIcons.line_horizontal_3_decrease,
                  tooltip: l10n.desktopListFolders,
                  onTapAt: widget.onFilters!,
                ),
              if (widget.onOpenSpotlight != null) ...[
                const SizedBox(width: 4),
                _KbdChip(
                  label: Platform.isMacOS ? 'K' : 'Ctrl K',
                  command: Platform.isMacOS,
                  tooltip: l10n.search,
                  onTap: widget.onOpenSpotlight!,
                ),
              ],
            ],
          );

    return AnimatedContainer(
      duration: DMotion.of(context, DMotion.base),
      curve: DMotion.standard,
      height: kListIslandHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          ...listIslandShadow(c),
          if (_focused)
            BoxShadow(
              color: c.accentPrimary.withValues(alpha: 0.16),
              spreadRadius: 3,
            ),
        ],
      ),
      child: DesktopGlass(
        radius: radius,
        grouped: true,
        child: AnimatedContainer(
          duration: DMotion.of(context, DMotion.base),
          padding: const EdgeInsets.only(left: 14, right: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: _focused
                  ? c.accentPrimary.withValues(alpha: 0.7)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              AnimatedScale(
                scale: _focused ? 1.08 : 1,
                duration: DMotion.of(context, const Duration(milliseconds: 320)),
                curve: _kSpring,
                child: Icon(
                  CupertinoIcons.search,
                  size: 17,
                  color: _focused ? c.accentPrimary : c.textSecondary,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  onChanged: widget.onChanged,
                  cursorColor: c.accentPrimary,
                  cursorWidth: 1.6,
                  style: DType.body.copyWith(
                    color: c.textPrimary,
                    fontSize: 14.5,
                  ),
                  decoration: InputDecoration.collapsed(
                    hintText: l10n.search,
                    hintStyle: DType.body.copyWith(
                      color: c.textTertiary,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ),
              DSwapSwitcher(child: trailing),
            ],
          ),
        ),
      ),
    );
  }
}

/// Остров действий справа от поиска: звонки и «+».
class ListActionIsland extends StatefulWidget {
  const ListActionIsland({
    super.key,
    this.onOpenCalls,
    this.callsActive = false,
    this.onCompose,
  });

  final VoidCallback? onOpenCalls;
  final bool callsActive;

  /// «+» — меню «создать». Пока меню открыто, плюс повёрнут крестиком.
  final FutureOr<void> Function(Offset globalPosition)? onCompose;

  @override
  State<ListActionIsland> createState() => _ListActionIslandState();
}

class _ListActionIslandState extends State<ListActionIsland> {
  bool _menuOpen = false;

  Future<void> _compose(Offset at) async {
    final compose = widget.onCompose;
    if (compose == null) return;
    setState(() => _menuOpen = true);
    try {
      await compose(at);
    } finally {
      if (mounted) setState(() => _menuOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = DColors.of(context);
    const radius = kListIslandHeight / 2;
    final buttons = <Widget>[
      if (widget.onOpenCalls != null)
        IslandIconButton(
          icon: CupertinoIcons.phone,
          activeIcon: CupertinoIcons.phone_fill,
          active: widget.callsActive,
          tooltip: '${l10n.desktopPrivacyCalls} · ${Platform.isMacOS ? '⌘' : 'Ctrl+'}3',
          onTap: (_) => widget.onOpenCalls!(),
        ),
      if (widget.onCompose != null)
        IslandIconButton(
          icon: CupertinoIcons.plus,
          tooltip: l10n.desktopListCreate,
          turns: _menuOpen ? 0.125 : 0,
          active: _menuOpen,
          onTap: _compose,
        ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: listIslandShadow(c),
      ),
      child: DesktopGlass(
        radius: radius,
        grouped: true,
        padding: const EdgeInsets.all(3),
        child: Row(mainAxisSize: MainAxisSize.min, children: buttons),
      ),
    );
  }
}

/// Круглая кнопка внутри острова: контурный значок, у выбранной — залитый.
/// Нажатие проседает и возвращается с пружиной.
class IslandIconButton extends StatelessWidget {
  const IslandIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.activeIcon,
    this.active = false,
    this.turns = 0,
    this.size = 38,
    this.iconSize = 20,
    this.dot = false,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String tooltip;
  final void Function(Offset globalPosition) onTap;
  final bool active;

  /// Поворот значка (в оборотах) — «+» становится «×».
  final double turns;
  final double size;
  final double iconSize;

  /// Красная точка — пропущенный звонок и т. п.
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    return DesktopTooltip(
      message: tooltip,
      child: Builder(
        builder: (btnCtx) => HoverListener(
          onTap: () {
            final box = btnCtx.findRenderObject();
            final at = box is RenderBox
                ? box.localToGlobal(box.size.bottomLeft(Offset.zero))
                : Offset.zero;
            onTap(at);
          },
          builder: (ctx, hovered, pressed) {
            final fill = active
                ? c.accentPrimary.withValues(alpha: c.isDark ? 0.20 : 0.14)
                : (hovered
                      ? (c.isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.05))
                      : Colors.transparent);
            final color = active ? c.accentPrimary : c.textPrimary;
            return AnimatedScale(
              scale: pressed ? 0.84 : 1,
              duration: DMotion.of(
                context,
                pressed ? DMotion.press : const Duration(milliseconds: 380),
              ),
              curve: pressed ? DMotion.standard : _kSpring,
              child: AnimatedContainer(
                duration: DMotion.of(context, DMotion.medium),
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedRotation(
                      turns: turns,
                      duration: DMotion.of(
                        context,
                        const Duration(milliseconds: 420),
                      ),
                      curve: _kSpring,
                      child: DMorphIcon(
                        active || pressed ? (activeIcon ?? icon) : icon,
                        size: iconSize,
                        color: color,
                      ),
                    ),
                    if (dot)
                      Positioned(
                        top: size * 0.16,
                        right: size * 0.18,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: c.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Вертикальный остров свёрнутой панели: поиск, звонки, «+», папки.
class CompactListIsland extends StatelessWidget {
  const CompactListIsland({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: listIslandShadow(c),
      ),
      child: DesktopGlass(
        radius: 26,
        grouped: true,
        padding: const EdgeInsets.all(4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 2),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({super.key, required this.tooltip, required this.onTap});

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    return Semantics(
      button: true,
      label: tooltip,
      child: HoverListener(
        onTap: onTap,
        builder: (ctx, hovered, pressed) => DPressScale(
          pressed: pressed,
          scale: 0.85,
          child: Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            child: Icon(
              CupertinoIcons.xmark_circle_fill,
              size: 18,
              color: hovered ? c.textSecondary : c.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

class _InlineIcon extends StatelessWidget {
  const _InlineIcon({
    required this.icon,
    required this.tooltip,
    required this.onTapAt,
  });

  final IconData icon;
  final String tooltip;
  final void Function(Offset globalPosition) onTapAt;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    return DesktopTooltip(
      message: tooltip,
      child: Builder(
        builder: (btnCtx) => HoverListener(
          onTap: () {
            final box = btnCtx.findRenderObject();
            final at = box is RenderBox
                ? box.localToGlobal(box.size.bottomLeft(Offset.zero))
                : Offset.zero;
            onTapAt(at);
          },
          builder: (ctx, hovered, pressed) => DPressScale(
            pressed: pressed,
            scale: 0.85,
            child: AnimatedContainer(
              duration: DMotion.fast,
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: hovered
                    ? (c.isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.05))
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 17, color: c.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}

class _KbdChip extends StatelessWidget {
  const _KbdChip({
    required this.label,
    required this.tooltip,
    required this.onTap,
    this.command = false,
  });

  final String label;

  /// Знак ⌘ значком: в шрифте интерфейса его нет, а подмена из системного
  /// шрифта ложится чужим кеглем.
  final bool command;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    return DesktopTooltip(
      message: tooltip,
      child: HoverListener(
        onTap: onTap,
        builder: (ctx, hovered, pressed) => DPressScale(
          pressed: pressed,
          scale: 0.9,
          child: AnimatedContainer(
            duration: DMotion.fast,
            height: 26,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.isDark
                  ? Colors.white.withValues(alpha: hovered ? 0.14 : 0.08)
                  : Colors.black.withValues(alpha: hovered ? 0.09 : 0.05),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (command) ...[
                  Icon(
                    CupertinoIcons.command,
                    size: 11.5,
                    color: c.textSecondary,
                  ),
                  const SizedBox(width: 2),
                ],
                Text(
                  label,
                  style: DType.label.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
