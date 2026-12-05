// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т3.4 (п. 24): «в сети» и звонок комнаты в шапке не
// перечитываются на каждую перестройку экрана — только когда что-то
// изменилось или прошло 15 с («в сети» зависит от времени).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('шапка: будущее по changeVersion и сроку, а не в build', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, contains('future: _headerStatusFuture(),'));
    final i = chat.indexOf('Future<List<Object?>> _headerStatusFuture() {');
    final body = chat.substring(i, i + 900);
    expect(body, contains('version == _headerStatusVersion'));
    expect(body, contains('nowMs - _headerStatusAtMs < 15000'));
    expect(body, contains('isConversationPeerOnline(widget.convoId)'));
    expect(body, contains('getCachedRoomCall(widget.convoId)'));
    expect(chat, isNot(contains('final peerOnlineFuture =')));
  });
}
