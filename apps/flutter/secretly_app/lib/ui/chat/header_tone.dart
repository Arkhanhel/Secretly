// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Тон шапки чата как в стеклянной шапке Telegram iOS (04.12.2026, владелец:
/// «проанализируй цвета в их коде… подровнять цвета, толщину шрифтов»).
///
/// Числа сверены с исходниками Telegram-iOS (master, 01.12.2026):
/// `ChatTitleComponent.swift` (имя semibold 17 цвета текста, подзаголовок
/// regular 12, 50 %), `ChatPinnedMessageTitlePanelNode.swift` (заголовок
/// закрепа medium 15, текст regular 15, линия и значок цвета текста, дорожка
/// линии 50 %), `NavigationBarBackButtonView.swift` (шеврон обводкой 2 pt).
/// Цвет текста — белый в тёмной теме и чёрный в светлой (onSurface); акцент
/// остаётся только у состояний («в сети», «печатает», звонок).
///
/// Откат одной строкой: [kTelegramHeaderTone] = false — прежние цвета и
/// шрифты.
library;

import 'package:flutter/material.dart';

/// Выключатель тона шапки.
const bool kTelegramHeaderTone = true;

/// Подзаголовок шапки (статус «был недавно», участники комнаты).
/// [accent] — состояние («в сети», идёт звонок): цвет акцента.
TextStyle? chatHeaderSubtitleStyle(
  BuildContext context, {
  bool accent = false,
  FontWeight? accentWeight = FontWeight.w600,
  FontWeight? plainWeight,
}) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final base = theme.textTheme.labelSmall;
  if (!kTelegramHeaderTone) {
    return base?.copyWith(
      color: accent ? cs.primary : cs.onSurface.withValues(alpha: 0.75),
      fontWeight: accent ? accentWeight : plainWeight,
    );
  }
  return base?.copyWith(
    fontSize: 12,
    height: 1.25,
    letterSpacing: 0,
    color: accent ? cs.primary : cs.onSurface.withValues(alpha: 0.5),
    fontWeight: accent ? FontWeight.w500 : FontWeight.w400,
  );
}

/// Значки-пометки рядом со статусом (колокольчик «без звука»).
double get chatHeaderMarkAlpha => kTelegramHeaderTone ? 0.5 : 0.6;

/// Толщина шеврона «назад» в шапке: 2 pt, как у Telegram (было 2,19).
double get chatHeaderBackStrokeScale => kTelegramHeaderTone ? 2.0 / 1.75 : 1.25;
