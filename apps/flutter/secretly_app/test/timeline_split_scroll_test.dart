// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 🔴 29.11.2026, владелец: «после перехода к закреплённому листаю вниз —
// прыгает в самый низ, потом вверх; с 3–4 раза перестаёт».
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/timeline_scroll_view.dart';

void main() {
  // Строки разной высоты, как в чате (текст, фото, голосовые).
  double heightOf(int id) => 40.0 + (id * 37) % 160;

  Widget app(ScrollController c, List<int> ids, int? newerCount) {
    final byKey = <Key, int>{
      for (var i = 0; i < ids.length; i++) ValueKey<int>(ids[i]): i,
    };
    return MaterialApp(
      home: Scaffold(
        body: buildTimelineScrollView(
          key: const ValueKey<int>(1),
          controller: c,
          reverse: true,
          physics: const ClampingScrollPhysics(),
          cacheExtent: 300,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
          findChildIndexCallback: (k) => byKey[k],
          padding: const EdgeInsets.fromLTRB(0, 30, 0, 70),
          itemCount: ids.length,
          newerCount: newerCount,
          itemBuilder: (context, i) => SizedBox(
            key: ValueKey<int>(ids[i]),
            height: heightOf(ids[i]),
            child: Text('m${ids[i]}'),
          ),
        ),
      ),
    );
  }

  double topOf(WidgetTester t, int id) => t.getTopLeft(find.text('m$id')).dy;

  testWidgets('догрузка новее снизу ничего не сдвигает, прокрутка вниз — без рывков', (t) async {
    final c = ScrollController();
    addTearDown(c.dispose);
    // Окно вокруг давнего сообщения: id 1000 (новее) … 1199 (старше);
    // список перевёрнут — индекс 0 самый новый.
    final window = [for (var id = 1000; id < 1200; id++) id];
    await t.pumpWidget(app(c, window, 0));
    c.jumpTo(600);
    await t.pump();
    final seen = window.firstWhere((id) => find.text('m$id').evaluate().isNotEmpty);
    final before = topOf(t, seen);

    // Догрузили 60 новее (id 940…999) — они встают в начало списка.
    final grown = [for (var id = 940; id < 1000; id++) id, ...window];
    await t.pumpWidget(app(c, grown, 60));
    await t.pump();
    expect(topOf(t, seen), before, reason: 'на экране ничего не сдвинулось');
    expect(c.position.minScrollExtent, lessThan(0), reason: 'новое — ниже точки отсчёта');

    // Листаем вниз шагами пальца: каждый шаг сдвигает строку ровно на шаг.
    var last = topOf(t, seen);
    for (var step = 0; step < 12; step++) {
      await t.drag(find.byType(CustomScrollView), const Offset(0, -90));
      await t.pump();
      if (find.text('m$seen').evaluate().isEmpty) break;
      final now = topOf(t, seen);
      expect((last - now - 90).abs(), lessThan(1.5),
          reason: 'шаг $step: строка ушла на ${last - now} вместо 90 — рывок');
      last = now;
    }
    // Дошли до самого низа: самая новая строка над нижним отступом.
    // Высоту нижнего куска Flutter уточняет по мере раскладки.
    for (var i = 0; i < 4; i++) {
      c.jumpTo(c.position.minScrollExtent);
      await t.pump();
    }
    final screenH = t.getSize(find.byType(CustomScrollView)).height;
    final rowBottom = t.getTopLeft(find.text('m940')).dy + heightOf(940);
    expect(rowBottom, closeTo(screenH - 70, 1), reason: 'под самой новой — нижний отступ');
    expect(topOf(t, 941), lessThan(topOf(t, 940)), reason: 'порядок: 941 над 940');
  });

  testWidgets('без окна — обычный список, как раньше', (t) async {
    final c = ScrollController();
    addTearDown(c.dispose);
    await t.pumpWidget(app(c, [for (var id = 0; id < 50; id++) id], null));
    expect(find.byType(ListView), findsOneWidget);
    expect(c.position.minScrollExtent, 0);
  });

  test('проводка в чате', () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(src.contains('child: buildTimelineScrollView('), isTrue);
    expect(src.contains('newerCount: newerCount,'), isTrue);
    expect(src.contains('_splitMs = upper;'), isTrue, reason: 'точка — верх окна при переходе');
    expect(src.contains('_splitMs = null;'), isTrue);
    expect(src.contains('if (_anchorUpperMs != null || _splitMs != null) _goLive();'), isTrue);
    expect(src.contains('_scheduleMergeSplitAtBottom();'), isTrue);
    final ext = src.substring(
      src.indexOf('Future<void> _extendAnchoredWindowNewer() async {'),
      src.indexOf('/// 🔴 29.11.2026 (замер на Xiaomi, чат с Женей)'),
    );
    expect(ext.contains('_scroll.jumpTo'), isFalse, reason: 'поправка места больше не нужна');
    expect(src.contains('return _distanceFromLatest <= 96;'), isTrue);
  });
}
