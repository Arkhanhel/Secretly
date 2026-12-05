// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 29.11.2026, владелец: «выделение снизу вверх — вверху сильно прыгает».
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/composer_scroll_controller.dart';

void main() {
  testWidgets('🔴 палец на экране: не дальше строки за шаг и не чаще 90 мс', (t) async {
    var now = Duration.zero;
    final c = ComposerScrollController(clock: () => now);
    addTearDown(c.dispose);
    final text = TextEditingController(text: List.generate(40, (i) => 'строка $i').join('\n'));
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 300,
            child: TextField(
              controller: text,
              scrollController: c,
              maxLines: 6,
              style: const TextStyle(fontSize: 16, height: 22 / 16),
            ),
          ),
        ),
      ),
    ));
    final bottom = c.position.maxScrollExtent;
    c.jumpTo(bottom);
    expect(c.position.pixels, bottom, reason: 'без пальца — мгновенно');

    final g = await t.startGesture(const Offset(5, 5));
    // Петля Flutter: каждое событие касания просит прокрутить к самому верху.
    c.jumpTo(0);
    expect(c.position.pixels, bottom - 22, reason: 'один шаг — одна строка');
    c.jumpTo(0);
    now += const Duration(milliseconds: 30);
    c.jumpTo(0);
    expect(c.position.pixels, bottom - 22, reason: 'чаще 90 мс — ждём');
    now += const Duration(milliseconds: 90);
    c.jumpTo(0);
    expect(c.position.pixels, bottom - 44);
    // Подровнять на полстроки — сразу.
    c.jumpTo(bottom - 50);
    expect(c.position.pixels, bottom - 50);
    await g.up();
    c.jumpTo(0);
    expect(c.position.pixels, 0, reason: 'палец убран — снова мгновенно');
  });

  test('поле ввода чата носит этот контроллер', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat.contains('scrollController: _composerScroll,'), isTrue);
    expect(chat.contains('_composerScroll.dispose();'), isTrue);
  });
}
