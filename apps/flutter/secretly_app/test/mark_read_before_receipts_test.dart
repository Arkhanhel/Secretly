// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 29.11.2026, жалоба: «прочитал, вышел на главный — там ещё счётчик
// непрочитанных, через несколько секунд гаснет».
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('🔴 прочитано у себя — раньше отправки квитанций', () {
    final src = File('lib/app/app_controller.dart').readAsStringSync();
    final start = src.indexOf('Future<void> _markChatReadOnce(');
    final body = src.substring(start, src.indexOf('/// Announces "everything in', start));
    final persist = body.indexOf('await _persistPendingReceiptIntents(');
    final mark = body.indexOf('await db.markEventsReadByIds(eventIds, readAtMs: now);');
    final flush = body.indexOf('await _flushPendingReceiptsBestEffort();');
    expect(persist, greaterThan(0));
    expect(mark, greaterThan(persist), reason: 'намерения квитанций записаны до отметки');
    expect(flush, greaterThan(mark), reason: 'счётчик не ждёт шифрования и сети');
    expect(body.substring(mark, flush).contains('_changed.add(null);'), isTrue,
        reason: 'список чатов узнаёт сразу');
  });
}
