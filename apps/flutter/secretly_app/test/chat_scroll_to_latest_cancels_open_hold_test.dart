// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 27.11.2026: стрелка «вниз» сразу после открытия на первом непрочитанном
// дёргала чат и не ехала вниз — удержание строки ([_holdRowAt], 2,5 с) каждый
// кадр возвращало ленту назад. Нажатие обязано прекращать выбор места
// открытия ДО прокрутки.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final src = File('lib/ui/chat_screen.dart').readAsStringSync();
  final body = src.substring(
    src.indexOf('  Future<void> _scrollToLatest() async {'),
    src.indexOf('  /// Receipt counter under an outgoing ROOM bubble.'),
  );

  test('🔴 стрелка вниз прекращает удержание места открытия', () {
    final stop = body.indexOf('_jumpAttempts.begin();');
    final firstScroll = body.indexOf('_scroll.jumpTo(');
    expect(stop, greaterThan(0), reason: 'без новой попытки удержание живо');
    expect(stop, lessThan(firstScroll), reason: 'сначала стоп, потом прокрутка');
    expect(
      body.contains('if (_openPositionPending) _openInterruptedByUser = true;'),
      isTrue,
    );
  });

  test('удержание слушает и флаг, и номер попытки', () {
    expect(
      src.contains(
        'mounted && !_openInterruptedByUser && _jumpAttempts.isLatest(attempt);',
      ),
      isTrue,
    );
    final hold = src.substring(
      src.indexOf('  Future<void> _holdRowAt('),
      src.indexOf('  /// Листая вниз от первого непрочитанного'),
    );
    expect(hold.contains('if (!keepGoing() || !_scroll.hasClients) return;'),
        isTrue);
  });
}
