// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Владелец, 06.12.2026 (снимки Telegram с iPhone 11): строка списка «как в
// Telegram» — портрет 60, имя вверху, у чата текст до двух строк, у комнаты
// три ряда (название, кто написал, текст), мини-превью фото и видео.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/ui/apple_controls.dart';
import 'package:secretly_app/ui/chat/plain_preview_text.dart';
import 'package:secretly_app/ui/chats_screen.dart' show kPersonalRowHeight, kPersonalRowLiquid;
import 'package:secretly_app/ui/chat/chat_list_row_parts.dart';

void main() {
  test('портрет 60, а высота строки прежняя (76)', () {
    expect(kChatListTelegramRows, isTrue);
    expect(chatListAvatarSize, 60);
    expect(chatListRowPadV, 8);
    expect(chatListPreviewLines, 2);
    expect(chatListAvatarSize + 2 * chatListRowPadV, 52 + 2 * 12);
  });

  testWidgets('текст под именем, счётчик — по середине ряда превью', (t) async {
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 300,
          height: 60,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20, child: Text('Имя')),
              chatListSubtitleSlot(Row(children: [
                Expanded(child: chatListPreviewAlign(const Text('текст'))),
                const SizedBox(key: Key('badge'), width: 20, height: 20),
              ])),
            ],
          ),
        ),
      ),
    ));
    final text = t.getTopLeft(find.text('текст'));
    expect(text.dy, 20, reason: 'текст прижат к имени, а не к низу строки');
    final badge = t.getCenter(find.byKey(const Key('badge')));
    expect(badge.dy, closeTo(40, 0.5), reason: 'середина места под именем');
  });

  test('видео в превью — со своей миниатюрой и признаком видео', () {
    const empty = ChatListPreview.empty();
    expect(empty.thumbB64, isNull);
    expect(empty.isVideo, isFalse);
    final ctl = File('lib/app/app_controller.dart').readAsStringSync();
    final i = ctl.indexOf("if (mime.startsWith('video/'))");
    expect(i, greaterThan(0));
    final branch = ctl.substring(i, ctl.indexOf("startsWith('audio/')", i));
    expect(branch, contains('isVideo: true'));
    expect(branch, contains('thumbB64: payload.thumbB64'));
  });

  test('🔴 обе вкладки передают две строки превью; «Личные» не тронуты', () {
    for (final f in ['lib/ui/chats_screen.dart', 'lib/ui/groups_screen.dart']) {
      expect(File(f).readAsStringSync(), contains('lines:\n'),
          reason: f);
      expect(File(f).readAsStringSync(), contains('chatListPreviewLines'),
          reason: f);
    }
    expect(File('lib/ui/personal_chats_screen.dart').readAsStringSync(),
        isNot(contains('chatListPreviewLines')));
  });

  test('миниатюра в строке декодируется уменьшенной', () {
    final src =
        File('lib/ui/widgets/chat_list_subtitle_preview.dart').readAsStringSync();
    final i = src.indexOf('class _ListMediaThumbState');
    expect(i, greaterThan(0));
    expect(src.substring(i), contains('cacheWidth: px'));
  });

  testWidgets('строка в покое не обрезает свечение рамки; при смахивании — обрезает',
      (t) async {
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 300,
            height: 76,
            child: AppleSwipeActions(
              trailing: [
                AppleSwipeAction(
                  label: 'Удалить',
                  icon: Icons.delete,
                  color: Colors.red,
                  onPressed: () {},
                ),
              ],
              child: const ColoredBox(color: Colors.blue, child: SizedBox.expand()),
            ),
          ),
        ),
      ),
    ));
    Clip clipNow() => t
        .widget<ClipRect>(find.descendant(
          of: find.byType(AppleSwipeActions),
          matching: find.byType(ClipRect),
        ).first)
        .clipBehavior;
    expect(clipNow(), Clip.none);
    await t.drag(find.byType(AppleSwipeActions), const Offset(-120, 0));
    await t.pumpAndSettle();
    expect(clipNow(), Clip.hardEdge);
  });

  test('🔴 линия-разделитель под строкой — на отступ строки', () {
    for (final f in ['lib/ui/chats_screen.dart', 'lib/ui/groups_screen.dart']) {
      expect(File(f).readAsStringSync(),
          contains('bottomOverhang: chatListRowPadV'), reason: f);
    }
  });

  test('сообщение в две строки — в превью две строки, пустые выброшены', () {
    expect(chatPreviewLines('Привет\n\n  как   дела?\n'), 'Привет\nкак дела?');
    expect(chatPreviewLines('один'), 'один');
    expect(chatPreviewLines('||секрет||\nвторая'), '▒▒▒\nвторая');
  });

  test('🔴 длинное слово рвётся по буквам, эмодзи и короткие слова целы', () {
    const zw = '\u200B';
    expect(chatPreviewBreakable('привет мир'), 'привет мир');
    final long = 'Лслсдчдчдчдслсдчлчлчлчлчлдччддчлччд';
    final b = chatPreviewBreakable('ok $long');
    expect(b.replaceAll(zw, ''), 'ok $long');
    expect(b.split(zw).length, long.length);
    const emoji = '👨‍👩‍👧‍👦👨‍👩‍👧‍👦👨‍👩‍👧‍👦👨‍👩‍👧‍👦';
    expect(chatPreviewBreakable(emoji), emoji);
  });

  test('«Личные» — той же высоты, что строки чатов', () {
    expect(kPersonalRowHeight, chatListAvatarSize + 2 * chatListRowPadV);
    final src = File('lib/ui/chats_screen.dart').readAsStringSync();
    expect(src, contains('kChatListTelegramRows ? chatListAvatarSize : 48.0'));
  });

  test('«Личные»: капля цвета падает в кружок, как у прежней плашки', () {
    expect(kPersonalRowLiquid, isTrue);
    final src = File('lib/ui/chats_screen.dart').readAsStringSync();
    final call = src.indexOf('return _PersonalRow4b(');
    expect(src.substring(call, call + 300), contains('liquidDrop:'));
    expect(src, contains('class _PersonalRowLiquid'));
  });
}
