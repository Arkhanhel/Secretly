// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import '../../../l10n/app_localizations.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import 'dart:async';

import '../app/desktop_sync_status.dart';
import '../design/tokens.dart';
import '../primitives/desktop_button.dart';
import '../primitives/desktop_tooltip.dart';
import '../primitives/hover_listener.dart';
import '../../server_auth_alert_banner.dart';
import '../services/desktop_update_service.dart';

/// Подвал панели списка: состояние связи слева, вход в архив справа.
///
/// 🔴 «СИНХРОНИЗИРОВАНО» НЕ ПОКАЗЫВАЛОСЬ НИКОГДА.
///
/// Состояние связи жило только в полосе поверх всей секции, и в спокойном
/// состоянии эта полоса рисовала пустую строку с прозрачностью ноль. То есть
/// приложение сообщало о связи ровно тогда, когда с ней что-то не так, и
/// молчало, когда всё хорошо. Для мессенджера это неверная сделка: «дошло ли
/// моё сообщение» — вопрос, который задают в спокойном состоянии.
///
/// В макете внизу панели стоит зелёная пилюля «Синхронизировано». Здесь она и
/// живёт — и в остальных состояниях говорит то же самое другими словами и
/// другим цветом, а не исчезает.
class ChatListFooter extends StatelessWidget {
  const ChatListFooter({
    super.key,
    required this.sync,
    this.onOpenArchive,
    this.archiveActive = false,
    this.compact = false,
    this.deviceRemoved = false,
    this.catchUp,
  });

  /// Сколько писем ещё разбирается после перерыва (ноль — нет догрузки).
  /// Пока больше нуля, пилюля говорит «Загрузка сообщений · N» вместо
  /// «Синхронизировано»: пять минут тишины в переписках выглядели поломкой.
  final ValueListenable<int>? catchUp;

  /// Сервер снял это устройство с аккаунта (`ownDeviceRemoved`, телефон:
  /// c1064eb7). Без предупреждения сообщения просто переставали приходить —
  /// неотличимо от тишины в переписках.
  final bool deviceRemoved;

  /// Список свёрнут в столбик портретов: вместо надписи — одна точка
  /// состояния, а сама надпись уходит в подсказку.
  final bool compact;

  /// Источник состояния. `null` — подвал показывает только архив (тесты,
  /// снимки, вызовы без оболочки).
  final DesktopSyncStatusController? sync;

  /// Открыть архив. `null` — архив пуст, кнопки нет: кнопка, ведущая в пустое
  /// место, врёт о том, что там что-то есть.
  final VoidCallback? onOpenArchive;

  /// Архив сейчас открыт — кнопка подсвечена.
  final bool archiveActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = DColors.of(context);
    // Б3 Э2: над подвалом — предупреждение «ответ сервера не прошёл
    // проверку». Пусто, пока отказа не было; в узкой колонке текст не
    // помещается — там его нет, есть на телефоне и в широком списке.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (deviceRemoved)
          compact
              ? Padding(
                  padding: const EdgeInsets.only(bottom: DSpace.xs),
                  child: Tooltip(
                    message: l10n.desktopOwnDeviceRemoved,
                    child: Icon(
                      FluentIcons.plug_disconnected_24_filled,
                      size: 20,
                      color: c.danger,
                    ),
                  ),
                )
              : Container(
                  margin: const EdgeInsets.fromLTRB(
                    DSpace.s,
                    0,
                    DSpace.s,
                    DSpace.s,
                  ),
                  padding: const EdgeInsets.all(DSpace.m),
                  decoration: BoxDecoration(
                    color: c.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: c.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        FluentIcons.plug_disconnected_24_filled,
                        size: 18,
                        color: c.danger,
                      ),
                      const SizedBox(width: DSpace.s),
                      Expanded(
                        child: Text(
                          l10n.desktopOwnDeviceRemoved,
                          style: DType.caption.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        if (!compact) const ServerAuthAlertBanner(compact: true),
        Container(
          height: 44,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? DSpace.xs : DSpace.m,
          ),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.borderSubtle)),
          ),
          child: Row(
            mainAxisAlignment: compact
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              if (compact) ...[
                _SyncPill(sync: sync, catchUp: catchUp, compact: true),
                const _UpdateButton(compact: true),
              ] else
                // «Обновить» — вплотную к состоянию связи: оба отвечают на
                // вопрос «в порядке ли моё приложение».
                Expanded(
                  child: Row(
                    children: [
                      Flexible(child: _SyncPill(sync: sync, catchUp: catchUp)),
                      const _UpdateButton(),
                    ],
                  ),
                ),
              if (compact && sync != null && onOpenArchive != null)
                const SizedBox(width: DSpace.xs),
              if (onOpenArchive != null)
                DesktopIconButton(
                  icon: FluentIcons.archive_24_regular,
                  tooltip: l10n.archive,
                  size: 28,
                  iconSize: 16,
                  color: archiveActive ? c.accentPrimary : null,
                  onPressed: onOpenArchive,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SyncPill extends StatelessWidget {
  const _SyncPill({required this.sync, this.catchUp, this.compact = false});

  final DesktopSyncStatusController? sync;
  final ValueListenable<int>? catchUp;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = sync;
    if (s == null) return const SizedBox.shrink();
    final backlog = catchUp;
    return AnimatedBuilder(
      animation: backlog == null ? s : Listenable.merge([s, backlog]),
      builder: (ctx, _) => _pill(ctx, s.value.phase, backlog?.value ?? 0),
    );
  }

  Widget _pill(BuildContext context, DesktopSyncPhase phase, int backlog) {
    final l10n = AppLocalizations.of(context)!;
    final c = DColors.of(context);
    final loading = backlog > 0 &&
        (phase == DesktopSyncPhase.online || phase == DesktopSyncPhase.syncing);
    final (Color tone, String label) = loading
        ? (c.accentPrimary, l10n.desktopSyncLoadingMessages(backlog))
        : switch (phase) {
            DesktopSyncPhase.online => (c.success, l10n.desktopSyncDone),
            DesktopSyncPhase.syncing => (
              c.accentPrimary,
              l10n.desktopSyncSyncing,
            ),
            DesktopSyncPhase.connecting => (
              c.textSecondary,
              l10n.desktopRailConnecting,
            ),
            DesktopSyncPhase.reconnecting => (
              c.warning,
              l10n.desktopSyncReconnecting,
            ),
            DesktopSyncPhase.offline => (c.danger, l10n.desktopRailOffline),
          };
    if (compact) {
      return DesktopTooltip(
        message: label,
        child: Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
            ),
            const SizedBox(width: 7),
            // «Загрузка сообщений · 312» длиннее «Синхронизировано»: в узком
            // списке рядом с «Обновить» и архивом надпись ужимается, а не
            // вылезает за пилюлю.
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: DType.tiny.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  // Буквы светлее пятна: на плёнке в 12 % тот же цвет, что у
                  // точки, читается тускло.
                  color: _lighten(tone),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _lighten(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness(hsl.lightness < 0.72 ? 0.72 : hsl.lightness)
        .toColor();
  }
}

/// Кнопка «Обновить» — появляется, когда вышла новая версия.
///
/// 🔴 ЗАЧЕМ (24.09.2026, указание владельца). Обновление находилось, но
/// узнавал о нём человек, только если Sparkle сам решал показать окно. Теперь
/// найденная версия видна всё время, пока её не поставили: кнопка цвета
/// акцента рядом с «Синхронизировано», подсказка называет номер. На Mac
/// нажатие открывает окно Sparkle (скачает, проверит подпись, поставит), на
/// Windows — установщик: скачать, проверить подпись, поставить тихо (с
/// 26.09.2026). Пока он работает, кнопка показывает этап; если не вышло —
/// ведёт на страницу загрузки.
class _UpdateButton extends StatelessWidget {
  const _UpdateButton({this.compact = false});

  /// Свёрнутый список: одна круглая кнопка со значком, подпись — в подсказке.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final service = DesktopUpdateService.instance;
    return ValueListenableBuilder<DesktopUpdateOffer?>(
      valueListenable: service.available,
      builder: (ctx, offer, _) => ValueListenableBuilder<DesktopUpdateProgress?>(
        valueListenable: service.progress,
        builder: (ctx, progress, _) => _build(ctx, offer, progress),
      ),
    );
  }

  Widget _build(
    BuildContext ctx,
    DesktopUpdateOffer? offer,
    DesktopUpdateProgress? progress,
  ) {
    if (offer == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(ctx)!;
    final c = DColors.of(ctx);
    final failed = progress?.phase == DesktopUpdatePhase.failed;
    final busy = progress != null && !failed;
    final label = switch (progress?.phase) {
      DesktopUpdatePhase.downloading => l10n.desktopUpdateDownloading(
        ((progress?.fraction ?? 0) * 100).round(),
      ),
      DesktopUpdatePhase.verifying => l10n.desktopUpdateVerifying,
      DesktopUpdatePhase.launching => l10n.desktopUpdateInstalling,
      DesktopUpdatePhase.failed => l10n.desktopUpdateManual,
      null => l10n.desktopUpdateNow,
    };
    final hint = failed
        ? l10n.desktopUpdateFailedHint
        : l10n.desktopUpdateAvailable(offer.version);
    return Padding(
      padding: EdgeInsets.only(left: compact ? DSpace.xs : 6),
      child: DesktopTooltip(
        message: hint,
        child: Semantics(
          button: !busy,
          label: '$label. $hint',
          child: ExcludeSemantics(
            child: HoverListener(
              onTap: busy
                  ? null
                  : () => unawaited(DesktopUpdateService.instance.install()),
              builder: (ctx, hovered, pressed) => Container(
                height: 28,
                width: compact ? 28 : null,
                padding: compact
                    ? EdgeInsets.zero
                    : const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: pressed
                      ? c.accentPrimary.withValues(alpha: 0.8)
                      : (hovered ? c.accentPrimaryAlt : c.accentPrimary),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      FluentIcons.arrow_download_16_filled,
                      size: 14,
                      color: Colors.white,
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: DType.tiny.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
