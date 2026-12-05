// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Превью без разметки (29.11.2026): уведомления, список чатов, черновик,
// поиск в чате.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/plain_preview_text.dart';

void main() {
  test('жирный, курсив, зачёркнутый, код — только текст', () {
    expect(chatPlainPreview('**жирный** и __курсив__'), 'жирный и курсив');
    expect(chatPlainPreview('~~старое~~ новое'), 'старое новое');
    expect(chatPlainPreview('команда `ls -la` тут'), 'команда ls -la тут');
    expect(chatPlainPreview('a ```\nfn main() {}\n``` b'), 'a fn main() {} b');
    // Внутри кода разметка не работает.
    expect(chatPlainPreview('`**x**`'), '**x**');
    // Вложенное снимается целиком.
    expect(chatPlainPreview('**жир __кур__**'), 'жир кур');
  });

  test('🔴 спойлер не утекает никогда', () {
    expect(chatPlainPreview('пароль ||1234||'), 'пароль ▒▒▒');
    expect(chatPlainPreview('||a|| и ||b||'), '▒▒▒ и ▒▒▒');
    expect(chatPlainPreview('**жирно ||тайна|| тут**'), 'жирно ▒▒▒ тут');
    expect(chatPlainPreview('||строка\nдругая||'), '▒▒▒');
    expect(chatPlainPreview('x ||y||', spoilerMask: '•••'), 'x •••');
    expect(chatPlainPreview('**жирно ||тайна|| тут**'), isNot(contains('тайна')));
  });

  test('ссылки [текст](адрес) — текстом; адреса с __ — целыми', () {
    expect(chatPlainPreview('см. [доку](https://a.com/x)'), 'см. доку');
    expect(chatPlainPreview('[**важно**](https://a.com)'), 'важно');
    expect(chatPlainPreview('https://a.com/__x__'), 'https://a.com/__x__');
    const fb =
        'https://www.facebook.com/x/posts/1?__cft__[0]=AZW&__tn__=%2CO%2CP-R';
    expect(chatPlainPreview('**важно** $fb __тут__'), 'важно $fb тут');
    expect(chatPlainPreview('**https://x.com**'), 'https://x.com');
    expect(chatPlainPreview('[https://a.com](https://a.com)'), 'https://a.com');
  });

  test('цитаты строк > снимаются, в коде — нет', () {
    expect(chatPlainPreview('> цитата\nответ'), 'цитата ответ');
    expect(chatPlainPreview('> > двойная'), 'двойная');
    expect(chatPlainPreview('a -> b'), 'a -> b');
    expect(chatPlainPreview('```\n> не цитата\n```'), '> не цитата');
    expect(
      chatPlainPreview('> строка\n>\nдальше', singleLine: false),
      'строка\n\nдальше',
    );
  });

  test('одинокие знаки и непарные — как есть', () {
    expect(chatPlainPreview('2*3 = 6'), '2*3 = 6');
    expect(chatPlainPreview('snake_case'), 'snake_case');
    expect(chatPlainPreview('file__name'), 'file__name');
    expect(chatPlainPreview('a ** b'), 'a ** b');
    expect(chatPlainPreview('****'), '****');
    expect(chatPlainPreview('a || b'), 'a || b');
    // Пары — как у ленты: без проверки границ слова.
    expect(chatPlainPreview('a__b__c'), 'abc');
  });

  test('упоминания и обычный текст не трогаются', () {
    expect(chatPlainPreview('@anna, **смотри**'), '@anna, смотри');
    expect(chatPlainPreview('  привет \n  мир '), 'привет мир');
    expect(chatPlainPreview(''), '');
  });

  test('поиск: без разметки, спойлер своим текстом, строки на месте', () {
    expect(chatSearchableText('wo**rd**'), 'word');
    expect(chatSearchableText('код ||тайна||'), 'код тайна');
    expect(chatSearchableText('> a\nb'), 'a\nb');
  });

  test('поиск: места совпадения переносятся в вид со скрытым спойлером', () {
    final v = chatSearchableView('**жир** ||тайна|| хвост');
    expect(v.searchable, 'жир тайна хвост');
    expect(v.masked, 'жир ▒▒▒ хвост');
    final i = v.searchable.indexOf('хвост');
    expect(v.masked.substring(v.toMasked(i), v.toMasked(i + 5, isEnd: true)), 'хвост');
    // Совпадение внутри спойлера — на всю маску, текст спойлера не виден.
    final j = v.searchable.indexOf('тай');
    expect(
      v.masked.substring(v.toMasked(j), v.toMasked(j + 3, isEnd: true)),
      '▒▒▒',
    );
    final k = v.searchable.indexOf('жир');
    expect(v.toMasked(k), 0);
    expect(v.toMasked(k + 3, isEnd: true), 3);
  });

  test('🔴 подключено: уведомления, список, черновик, поиск', () {
    final app = File('lib/app/app_controller.dart').readAsStringSync();
    final row = File('lib/ui/chat/chat_list_row_parts.dart').readAsStringSync();
    expect(app, contains('final t = chatPlainPreview(previewText);'));
    expect(app, contains('return chatPlainPreview(text);'));
    expect(app, contains('final text = chatPlainPreview(rawText);'));
    expect(app, isNot(contains('_maskSpoilerMarkersForPreview')));
    expect(app, contains('final view = chatSearchableView(text);'));
    expect(app, contains('text: view.masked,'));
    expect(row, contains('final oneLine = chatPlainPreview(text);'));
  });
}
