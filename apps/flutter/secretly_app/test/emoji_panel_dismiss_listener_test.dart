// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 27.11.2026: панель эмодзи / стикеров / GIF закрывается нажатием по ленте и
// пальцем вниз — даже когда нажатие забирает строка ленты.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/emoji_panel/emoji_panel_dismiss_listener.dart';

void main() {
  late bool shown;
  late int dismissed;
  late int rowTaps;
  late int rowLongPresses;

  Future<void> pump(WidgetTester tester) async {
    shown = true;
    dismissed = 0;
    rowTaps = 0;
    rowLongPresses = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: EmojiPanelDismissListener(
          isPanelShown: () => shown,
          onDismiss: () {
            dismissed++;
            shown = false;
          },
          child: ListView(
            reverse: true,
            children: [
              for (var i = 0; i < 40; i++)
                GestureDetector(
                  // Как строка ленты: своё нажатие, долгое и двойное.
                  onTap: () => rowTaps++,
                  onLongPress: () => rowLongPresses++,
                  onDoubleTap: () {},
                  child: SizedBox(height: 60, child: Text('row $i')),
                ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('нажатие по строке закрывает панель, строка своё получает',
      (tester) async {
    await pump(tester);
    await tester.tap(find.text('row 3'));
    // У строки есть двойное нажатие: одиночное приходит после его ожидания.
    await tester.pump(const Duration(milliseconds: 400));
    expect(dismissed, 1);
    expect(rowTaps, 1);
  });

  testWidgets('палец вниз закрывает', (tester) async {
    await pump(tester);
    await tester.drag(find.text('row 3'), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(dismissed, 1);
  });

  testWidgets('палец вверх (к новым) не закрывает', (tester) async {
    await pump(tester);
    await tester.drag(find.text('row 3'), const Offset(0, -120));
    await tester.pumpAndSettle();
    expect(dismissed, 0);
  });

  testWidgets('долгое нажатие (меню сообщения) не закрывает', (tester) async {
    await pump(tester);
    await tester.longPress(find.text('row 3'));
    await tester.pumpAndSettle();
    expect(rowLongPresses, 1);
    expect(dismissed, 0);
  });

  testWidgets('панель закрыта — ничего не вызывается', (tester) async {
    await pump(tester);
    shown = false;
    await tester.tap(find.text('row 3'));
    await tester.drag(find.text('row 5'), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(dismissed, 0);
  });

  testWidgets('щипок двумя пальцами не закрывает', (tester) async {
    await pump(tester);
    final c = tester.getCenter(find.text('row 3'));
    final g1 = await tester.startGesture(c);
    final g2 = await tester.startGesture(c + const Offset(0, 40));
    await g1.moveBy(const Offset(0, -30));
    await g2.moveBy(const Offset(0, 30));
    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();
    expect(dismissed, 0);
  });

  test('лента чата обёрнута, поиск под лупой — 2000 строк', () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(
      src.contains(
        'isPanelShown: _inlineEmojiPanelShown,\n'
        '                                          onDismiss: _closeInlineEmojiPanel,\n'
        '                                          child: NotificationListener<ScrollNotification>(',
      ),
      isTrue,
    );
    final search =
        File('lib/ui/home/home_search_panel.dart').readAsStringSync();
    expect(search.contains('scanLimit: 2000,'), isTrue);
  });
}
