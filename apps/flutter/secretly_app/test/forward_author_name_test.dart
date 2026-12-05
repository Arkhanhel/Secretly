// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/message_command_utils.dart';

/// 29.11.2026, владелец: «Женя переслал чужое сообщение, а у меня написано,
/// что оно от "Вы"».
void main() {
  String who({
    String name = '',
    String? pid,
    String me = 'ME',
    String sender = 'Женя',
    String? known,
  }) =>
      resolveForwardAuthorName(
        authorName: name,
        authorProfileId: pid,
        myProfileId: me,
        selfLabel: 'Вы',
        eventSenderName: sender,
        unknownLabel: 'Неизвестный',
        knownNameForPid: known,
      );

  test('«Вы» — только если автор я', () {
    expect(who(name: 'Юра', pid: 'ME'), 'Вы');
    expect(who(name: 'Вы', pid: 'ME'), 'Вы');
  });

  test('автор по профилю — именем из моих контактов', () {
    expect(who(name: 'Sasha', pid: 'P1', known: 'Саша работа'), 'Саша работа');
    // Контакта нет (resolveConvoTitle вернул сам id) — записанное имя.
    expect(who(name: 'Sasha', pid: 'P1', known: 'P1'), 'Sasha');
  });

  test('старое «Вы» без профиля — тот, кто прислал (пересылал своё)', () {
    for (final w in ['Вы', 'вы', 'Ви', 'You', 'Vous', 'Sie', 'Tú', 'Você']) {
      expect(who(name: w), 'Женя', reason: w);
    }
    expect(who(name: 'Вы', sender: ''), 'Неизвестный');
  });

  test('обычное имя без профиля остаётся; пустое — «Неизвестный»', () {
    expect(who(name: 'Вика'), 'Вика');
    expect(who(name: 'Вы­сокий'), 'Вы­сокий');
    expect(who(), 'Неизвестный');
  });

  test('отправка: своё — ником и профилем, повторная — исходный автор', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    final i = chat.indexOf('Future<(String, String?)> forwardOrigin(');
    expect(i, greaterThan(0));
    final body = chat.substring(i, i + 900);
    expect(body.contains('widget.controller.myNickname'), isTrue);
    expect(body.contains('widget.controller.profileId'), isTrue);
    expect(chat.contains('isLegacySelfForwardLabel(fwd.authorName)'), isTrue);
    expect(chat.contains('!await widget.controller.canForwardFromProfile(fwdPid)'),
        isTrue);
    expect(chat.contains('forwardedFrom = resolveForwardAuthorName('), isTrue);
    final desk =
        File('lib/ui/desktop/app/desktop_chats_section.dart').readAsStringSync();
    expect(desk.contains('authorProfileId: originPid,'), isTrue);
    expect(desk.contains('forwardedFrom: resolveForwardAuthorName('), isTrue);
  });
}
