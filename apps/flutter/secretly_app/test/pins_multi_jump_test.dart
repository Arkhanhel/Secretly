// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 30.11.2026, владелец: «два закреплённых в разных местах: первое открылось,
// на второе — „сообщение не существует“»; «на плашке убрать крестик».
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final src = File('lib/ui/chat_screen.dart').readAsStringSync();

  String body(String head, String next) {
    final a = src.indexOf(head);
    expect(a, greaterThan(0), reason: head);
    return src.substring(a, src.indexOf(next, a + head.length));
  }

  test('🔴 цель новее окна вокруг прошлого перехода — лента снова от новых', () {
    final grow = body(
      'Future<({String rowId, int index})?> _growTimelineUntilRendered(',
      'void _showMessageUnavailable(',
    );
    final anchored = grow.indexOf("FrameStats.mark('jump.anchored");
    final leave = grow.indexOf('if (_anchorUpperMs != null || _splitMs != null) {');
    final needed = grow.indexOf('chatEventWindowNeeded(');
    expect(anchored, greaterThan(0));
    expect(leave, greaterThan(anchored),
        reason: 'сначала — окно вокруг цели, если оно есть');
    expect(needed, greaterThan(leave),
        reason: 'поиск от самых новых — только в обычной ленте');
    final reset = grow.substring(leave, needed);
    expect(reset.contains('_anchorUpperMs = null;'), isTrue);
    expect(reset.contains('_splitMs = null;'), isTrue);
    expect(reset.contains('_listEpoch++;'), isTrue);
    expect(reset.contains('_waitForRenderedRow(target, keepGoing)'), isTrue);
  });

  test('плашка: без крестика, долгое нажатие — список', () {
    final bar = body(
      'Widget _buildPinnedMessageBanner(',
      'Widget _buildRoomCallReturnBanner(',
    );
    expect(bar.contains('AppIcons.close'), isFalse);
    expect(bar.contains('_clearPinnedMessage('), isFalse);
    expect(bar.contains('onLongPress: () => unawaited(_showPinnedMessagesSheet())'), isTrue);
  });
}
