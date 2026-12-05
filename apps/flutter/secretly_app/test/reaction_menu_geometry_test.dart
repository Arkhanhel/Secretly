// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 27.11.2026: раскрытое меню реакций не прыгает к верху экрана — остаётся,
// где было, и сдвигается вверх ровно на нехватку места.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/reaction_menu_geometry.dart';

void main() {
  const minTop = 55.0; // безопасная зона + 8
  const bottom = 810.0; // экран 844 − безопасная зона − 8

  test('помещается — стоит на месте', () {
    expect(
      reactionMenuExpandedTop(
        collapsedTop: 300,
        height: 220,
        minTop: minTop,
        bottomLimit: bottom,
      ),
      300,
    );
  });

  test('не хватает снизу — вверх ровно на нехватку, а не к верху экрана', () {
    // низ был бы 600 + 400 = 1000 → нужно на 190 выше.
    expect(
      reactionMenuExpandedTop(
        collapsedTop: 600,
        height: 400,
        minTop: minTop,
        bottomLimit: bottom,
      ),
      410,
    );
  });

  test('выше безопасной зоны не уходит', () {
    expect(
      reactionMenuExpandedTop(
        collapsedTop: 20,
        height: 200,
        minTop: minTop,
        bottomLimit: bottom,
      ),
      minTop,
    );
    // Выше экрана целиком — от верхней границы, без перевёрнутых пределов.
    expect(
      reactionMenuExpandedTop(
        collapsedTop: 500,
        height: 2000,
        minTop: minTop,
        bottomLimit: bottom,
      ),
      minTop,
    );
  });

  test('сдвиг монотонный: чем ниже нажатие, тем ниже меню (без скачков)', () {
    var prev = -1.0;
    for (var t = minTop; t <= 760; t += 5) {
      final top = reactionMenuExpandedTop(
        collapsedTop: t,
        height: 260,
        minTop: minTop,
        bottomLimit: bottom,
      );
      expect(top, greaterThanOrEqualTo(prev));
      expect(top + 260, lessThanOrEqualTo(bottom + 0.001));
      prev = top;
    }
  });

  test('высота короткой сетки — по рядам', () {
    expect(reactionCuratedGridHeight(8), 16 + 34 + 2);
    expect(reactionCuratedGridHeight(9), 16 + 2 * 34 + 6 + 2);
    expect(reactionCuratedGridHeight(24), 16 + 3 * 34 + 2 * 6 + 2);
  });

  test('чат считает место по показанному, а не по полному набору', () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(src.contains('? fullPickerTop'), isTrue);
    expect(src.contains('reactionCuratedGridHeight(\n'), isTrue);
    // Прежнего правила «над пальцем, иначе под, иначе к верху» больше нет.
    expect(src.contains('expandedTop = belowTop <= expandedMaxTop'), isFalse);
    expect(src.contains('whoReadTop = belowTop <= whoReadMaxTop'), isFalse);
  });
}
