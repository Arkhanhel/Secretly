// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 30.11.2026, владелец: «текст в 2 ряда не помещается — увеличь, и чтобы при
// склеивании с другими островками ничего не сломалось».
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/pinned_bar.dart';
import 'package:secretly_app/ui/widgets/frosted_header_island.dart';

PinnedBar _bar() => PinnedBar(
  data: PinnedBarData(
    id: 'a',
    title: 'Закреплённое 2 из 3',
    text: 'Очень длинный текст закреплённого сообщения, который не влезает',
    thumb: const ColoredBox(color: Colors.red),
  ),
  count: 3,
  position: 1,
  towardsOlder: true,
  pinIcon: Icons.push_pin,
  listIcon: Icons.menu,
);

Future<void> _pump(WidgetTester t, double scale) async {
  await t.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              child: LiquidIslandRows(
                seamColor: Colors.black12,
                rows: [
                  LiquidIslandRow(id: 'pinned', height: 50, child: _bar()),
                  const LiquidIslandRow(
                    id: 'player',
                    height: 38,
                    child: ColoredBox(key: ValueKey('player'), color: Colors.blue),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('склейка «закреплённое 50 + плеер 38», шрифт ×$scale — без вылезания', (t) async {
      await _pump(t, scale);
      expect(t.takeException(), isNull, reason: 'нет переполнения строк');
      expect(t.getSize(find.byType(LiquidIslandRows)).height, 50 + 0.5 + 38);
      expect(t.getSize(find.byKey(const ValueKey('player'))).height, 38,
          reason: 'соседний островок не растянулся');
      // Обе строки плашки внутри своей ячейки.
      final bar = t.getRect(find.byType(PinnedBar));
      final title = t.getRect(find.text('Закреплённое 2 из 3'));
      final text = t.getRect(find.textContaining('Очень длинный'));
      expect(title.top, greaterThanOrEqualTo(bar.top));
      expect(text.bottom, lessThanOrEqualTo(bar.bottom));
    });
  }

  test('высота шапки — сумма строк, у закреплённых своя', () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(src.contains('const double _kChatPinnedIslandHeight = 50;'), isTrue);
    expect(src.contains("id: 'pinned',\n          height: _kChatPinnedIslandHeight,"), isTrue);
    final h = src.substring(
      src.indexOf('double _headerBottomHeight() {'),
      src.indexOf('Widget _buildHeaderIslandGroup('),
    );
    expect(h.contains('sum += r.height;'), isTrue);
    expect(h.contains('strips * _kChatIslandHeight'), isFalse);
  });
}
