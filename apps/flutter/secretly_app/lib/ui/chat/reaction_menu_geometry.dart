// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Где стоит меню реакций, когда оно раскрывается (⌄, «все эмодзи», «кто
/// прочитал»).
///
/// 🔴 27.11.2026 (владелец: «если список развернуть, в каких-то положениях
/// он прыгает вверх экрана»). Раньше место раскрытия считалось под ПОЛНЫЙ
/// набор эмодзи (55 % экрана, 280–560 точек), даже когда показана короткая
/// сетка в 3–4 ряда, и по правилу «над пальцем, иначе под ним, иначе к верху
/// экрана»: высокое не помещалось ни там, ни там — меню улетало наверх.
///
/// Теперь, как у Telegram: полоса реакций остаётся, где была, меню растёт
/// вниз; не хватает места — сдвигается вверх ровно на нехватку и не выше
/// безопасной зоны. Высота — того, что на самом деле показано.
library;

import 'dart:math' as math;

/// Верх раскрытого меню высотой [height]: прежний [collapsedTop], сдвинутый
/// вверх ровно настолько, чтобы низ не ушёл за [bottomLimit], и не выше
/// [minTop]. Не помещается совсем — от [minTop] (высоту ограничивает
/// вызывающий).
double reactionMenuExpandedTop({
  required double collapsedTop,
  required double height,
  required double minTop,
  required double bottomLimit,
}) {
  final maxTop = math.max(minTop, bottomLimit - height);
  return collapsedTop.clamp(minTop, maxTop).toDouble();
}

/// Высота короткой сетки реакций: [itemCount] ячеек по 8 в ряд, ряд 34,
/// между рядами 6, поля 8 со всех сторон (+2 на рамку стекла).
double reactionCuratedGridHeight(int itemCount) {
  if (itemCount <= 0) return 18;
  final rows = (itemCount + 7) ~/ 8;
  return 16 + rows * 34.0 + (rows - 1) * 6.0 + 2;
}
