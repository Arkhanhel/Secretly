// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 29.11.2026 (владелец): аватар в списке → профиль → «Чат» возвращал в список,
/// а не в чат: кнопка считала, что профиль всегда открыт поверх чата.
void main() {
  final list = File('lib/ui/chats_screen.dart').readAsStringSync();
  final contact = File('lib/ui/contact_details_screen.dart').readAsStringSync();
  final room = File('lib/ui/room_details_screen.dart').readAsStringSync();

  test('список передаёт в оба профиля, как открыть чат', () {
    final i = list.indexOf('Widget chatFromProfile() =>');
    final j = list.indexOf('void openAvatarDetails() {');
    expect(i, greaterThan(0));
    expect(j, greaterThan(i));
    expect('chatRouteBuilder: chatFromProfile,'.allMatches(list).length, 2,
        reason: 'профиль комнаты и профиль человека');
  });

  test('«Чат» в профиле человека открывает чат, если его дали', () {
    final i = contact.indexOf('void _openChatAction(_ContactDetailsVm vm) {');
    final body = contact.substring(i, i + 600);
    final push = body.indexOf('final chatRoute = widget.chatRouteBuilder;');
    final pop = body.indexOf('if (!widget.openChatByPush) {');
    expect(push, greaterThan(0));
    expect(pop, greaterThan(push));
  });

  test('«Чат» в профиле комнаты открывает комнату, если её дали', () {
    final i = room.indexOf("ru: 'Чат',");
    final body = room.substring(i, i + 1400);
    expect(body.contains('widget.chatRouteBuilder;'), isTrue);
    expect(body.contains('.pushReplacement('), isTrue);
    expect(body.contains('.pop(false);'), isTrue,
        reason: 'поверх чата комнаты — прежний возврат');
  });
}
