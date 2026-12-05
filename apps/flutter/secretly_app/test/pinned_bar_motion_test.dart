// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Плашка закреплённых (30.11.2026): «как у Telegram, в нашем стиле, с
// айфоновскими анимациями».
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/pinned_bar.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: SizedBox(width: 360, height: 56, child: child))),
);

PinnedBar _bar({
  required String id,
  required int count,
  required int position,
  bool older = true,
  Widget? thumb,
  VoidCallback? onList,
  VoidCallback? onTap,
}) => PinnedBar(
  data: PinnedBarData(id: id, title: 'Закреплённое ${position + 1} из $count', text: 'текст $id', thumb: thumb),
  count: count,
  position: position,
  towardsOlder: older,
  pinIcon: Icons.push_pin,
  listIcon: Icons.menu,
  onList: onList,
  onTap: onTap,
);

void main() {
  testWidgets('одно закреплённое — скрепка; два — значок перетекает в список', (t) async {
    await t.pumpWidget(_host(_bar(id: 'a', count: 1, position: 0)));
    expect(find.byIcon(Icons.push_pin), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsNothing);
    await t.pumpWidget(_host(_bar(id: 'a', count: 2, position: 1)));
    await t.pump(const Duration(milliseconds: 120));
    // Посреди замены видны оба — старый уходит, новый проявляется.
    expect(find.byIcon(Icons.push_pin), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.push_pin), findsNothing);
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  testWidgets('смена закреплённого: текст въезжает, старый уезжает', (t) async {
    await t.pumpWidget(_host(_bar(id: 'b', count: 3, position: 2)));
    await t.pumpWidget(_host(_bar(id: 'a', count: 3, position: 1)));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('текст a'), findsOneWidget);
    expect(find.text('текст b'), findsOneWidget);
    // К более давнему — новое сверху: оно выше своего места.
    final mid = t.getTopLeft(find.text('текст a')).dy;
    await t.pumpAndSettle();
    expect(find.text('текст b'), findsNothing);
    expect(t.getTopLeft(find.text('текст a')).dy, greaterThan(mid));
    expect(find.text('Закреплённое 2 из 3'), findsOneWidget);
  });

  testWidgets('мини-фото появляется пружиной; нажатие на список — колбэк', (t) async {
    var lists = 0;
    var taps = 0;
    await t.pumpWidget(_host(_bar(id: 'a', count: 2, position: 0, onList: () => lists++, onTap: () => taps++)));
    await t.pumpWidget(_host(_bar(
      id: 'b',
      count: 2,
      position: 1,
      thumb: const ColoredBox(key: ValueKey('thumb'), color: Colors.red),
      onList: () => lists++,
      onTap: () => taps++,
    )));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('thumb')), findsOneWidget);
    expect(t.getSize(find.byKey(const ValueKey('thumb'))), const Size(36, 36));
    await t.tap(find.byIcon(Icons.menu));
    await t.pumpAndSettle();
    expect(lists, 1);
    expect(taps, 0, reason: 'значок списка не переходит к сообщению');
    await t.tap(find.text('текст b'));
    expect(taps, 1);
  });

  testWidgets('деления: подсветка переезжает, а не прыгает', (t) async {
    await t.pumpWidget(_host(const PinSegments(count: 3, position: 0, color: Colors.blue)));
    await t.pumpWidget(_host(const PinSegments(count: 3, position: 2, color: Colors.blue)));
    await t.pump(const Duration(milliseconds: 80));
    final mid = t.widget<TweenAnimationBuilder<double>>(
      find.byType(TweenAnimationBuilder<double>),
    );
    expect(mid.tween.end, 2);
    await t.pumpAndSettle();
  });

  test('проводка в чате', () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    final bar = src.substring(
      src.indexOf('Widget _buildPinnedMessageBanner('),
      src.indexOf('Widget _buildRoomCallReturnBanner('),
    );
    expect(bar.contains('PinnedBar('), isTrue);
    expect(bar.contains('AppIcons.close'), isFalse, reason: 'крестика нет');
    expect(bar.contains('_ReplyMediaThumb('), isTrue, reason: 'мини-фото — как в цитате');
    // Порядок — по времени сообщения; после перехода — следующее давнее.
    final tap = src.substring(
      src.indexOf('Future<void> _handlePinnedMessageTap('),
      src.indexOf('Future<void> _openPinnedMessageFromSheet('),
    );
    expect(tap.contains('_pinsInChatOrder()'), isTrue);
    expect(tap.contains('(at + 1) % order.length'), isTrue);
    // 03.12.2026 (владелец): как у Telegram — нажатие ведёт к ПОКАЗАННОМУ,
    // после прибытия плашка показывает следующее давнее; до прибытия не
    // меняется.
    expect(tap.contains('_pinRowOnScreen'), isFalse);
    final scroll = tap.indexOf('await _scrollToReply(pinnedMessage.eventId');
    final set = tap.indexOf('_setShownPin(next.eventId)');
    expect(scroll, greaterThan(0));
    expect(set, greaterThan(scroll));
    expect(tap.indexOf('_setShownPin('), set, reason: 'до доезда плашка не меняется');
    // Сверка с прокруткой не возвращает плашку к открытому, пока лента стоит.
    expect(tap.contains('_pinTapLandedOffset = '), isTrue);
    // Плашка следит за лентой, но не во время перехода.
    expect(src.contains('_schedulePinScrollSync();'), isTrue);
    final sync = src.substring(
      src.indexOf('void _syncShownPinToScroll() {'),
      src.indexOf('_PinInfo? _pinInfoOf(String id) {'),
    );
    expect(sync.contains('_jumpInProgress'), isTrue);
    expect(sync.contains('final pin = pinIds[rowId] ?? pinIds[e.event.eventId];'), isTrue,
        reason: 'видимое закреплённое — на плашке');
    expect(sync.contains('if (at <= centerMs) {'), isTrue);
    // Список: смахнуть — открепить, «Открепить все» с подтверждением.
    expect(src.contains('direction: DismissDirection.endToStart'), isTrue);
    expect(src.contains('await _confirmUnpinAll(sheetContext)'), isTrue);
  });
}
