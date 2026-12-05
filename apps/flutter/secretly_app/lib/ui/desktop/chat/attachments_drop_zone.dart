// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import '../../../l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../design/tokens.dart';

/// Overlay that appears when files are dragged over the thread.
/// Pure visual — wire actual drop callbacks at the caller using your
/// preferred drag-drop plugin (desktop_drop, super_drag_and_drop, etc.).
class AttachmentsDropZone extends StatelessWidget {
  const AttachmentsDropZone({super.key, required this.visible, this.message});

  final bool visible;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = DColors.of(context);
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1.0 : 0.0,
        duration: DMotion.fast,
        child: Container(
          color: c.accentPrimary.withValues(alpha: 0.10),
          padding: const EdgeInsets.all(DSpace.l),
          child: _DashedBorderBox(
            color: c.accentPrimary,
            radius: DRadii.r16,
            dash: 8,
            gap: 6,
            strokeWidth: 2,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(FluentIcons.arrow_download_24_regular,
                      size: 56, color: c.accentPrimary),
                  const SizedBox(height: DSpace.m),
                  Text(
                    message ?? l10n.desktopDropToSend,
                    style: DType.title.copyWith(color: c.accentPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.desktopDropEncrypted,
                    style: DType.caption.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Куда брошены файлы над перепиской — как в Telegram Desktop.
enum DesktopDropChoice {
  /// «Отправить без сжатия» — файлами, в исходном качестве.
  files,

  /// «Отправить быстро» — снимки и ролики со сжатием, альбомом.
  quick,
}

/// Над какой зоной точка [local] в слое размером [size]: верхняя половина —
/// «без сжатия», нижняя — «быстро» (зоны делят слой поровну).
DesktopDropChoice desktopDropChoiceAt(Offset local, Size size) =>
    local.dy < size.height / 2 ? DesktopDropChoice.files : DesktopDropChoice.quick;

/// 🔴 ДВЕ ЗОНЫ, КАК В TELEGRAM DESKTOP (02.12.2026).
///
/// Брошенное сверху уходит файлами (без сжатия), снизу — «быстро»: снимки и
/// ролики сжатые, альбомом. Решение принимается броском, а не галочкой в
/// окне отправки — её можно переключить и там.
///
/// Что именно тащат, во время перетаскивания неизвестно (`desktop_drop`
/// отдаёт файлы только при броске), поэтому зоны видны всегда; брошенное
/// «быстро» без единого снимка просто уходит файлами — как и в окне
/// отправки.
class AttachmentsDropZones extends StatelessWidget {
  const AttachmentsDropZones({
    super.key,
    required this.visible,
    required this.hovered,
  });

  final bool visible;

  /// Зона под курсором — подсвечена.
  final DesktopDropChoice? hovered;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = DColors.of(context);
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1.0 : 0.0,
        duration: DMotion.fast,
        child: Container(
          color: c.thread.withValues(alpha: 0.86),
          padding: const EdgeInsets.all(DSpace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _DropZoneCard(
                  key: const ValueKey('drop-zone-files'),
                  icon: FluentIcons.document_24_regular,
                  title: l10n.desktopDropFilesTitle,
                  hint: l10n.desktopDropFilesHint,
                  active: hovered == DesktopDropChoice.files,
                ),
              ),
              const SizedBox(height: DSpace.m),
              Expanded(
                child: _DropZoneCard(
                  key: const ValueKey('drop-zone-quick'),
                  icon: FluentIcons.image_multiple_24_regular,
                  title: l10n.desktopDropQuickTitle,
                  hint: l10n.desktopDropQuickHint,
                  active: hovered == DesktopDropChoice.quick,
                ),
              ),
              const SizedBox(height: DSpace.s),
              Text(
                l10n.desktopDropEncrypted,
                textAlign: TextAlign.center,
                style: DType.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DropZoneCard extends StatelessWidget {
  const _DropZoneCard({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.active,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    final tone = active ? c.accentPrimary : c.textSecondary;
    return AnimatedContainer(
      duration: DMotion.fast,
      decoration: BoxDecoration(
        color: c.accentPrimary.withValues(alpha: active ? 0.14 : 0.04),
        borderRadius: BorderRadius.circular(DRadii.r16),
      ),
      child: _DashedBorderBox(
        color: tone,
        radius: DRadii.r16,
        dash: 8,
        gap: 6,
        strokeWidth: active ? 2 : 1.5,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(DSpace.m),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 44, color: tone),
                const SizedBox(height: DSpace.s),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: DType.title.copyWith(
                    color: active ? c.accentPrimary : c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: DType.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderBox extends StatelessWidget {
  const _DashedBorderBox({
    required this.child,
    required this.color,
    required this.radius,
    required this.dash,
    required this.gap,
    required this.strokeWidth,
  });
  final Widget child;
  final Color color;
  final double radius;
  final double dash;
  final double gap;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRectPainter(
        color: color,
        radius: radius,
        dash: dash,
        gap: gap,
        strokeWidth: strokeWidth,
      ),
      child: child,
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  _DashedRectPainter({
    required this.color,
    required this.radius,
    required this.dash,
    required this.gap,
    required this.strokeWidth,
  });
  final Color color;
  final double radius;
  final double dash;
  final double gap;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();
    for (final m in metrics) {
      double dist = 0;
      while (dist < m.length) {
        final next = (dist + dash).clamp(0.0, m.length);
        final segment = m.extractPath(dist, next);
        canvas.drawPath(segment, paint);
        dist = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.dash != dash ||
      old.gap != gap ||
      old.strokeWidth != strokeWidth;
}
