// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Аудит 27.11.2026, п. 18: галерея и «Хранилище» длинной переписки брали
// 5 000 самых СТАРЫХ событий — свежих вложений не было видно, а «удалить
// медиа чата» оставляло их на диске.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/storage/app_db.dart';

void main() {
  test('последние N событий, по возрастанию, свежее вложение на месте',
      () async {
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    Future<void> put(String id, int t, String type, {String convo = 'c'}) =>
        db.insertEvent(
          eventId: id,
          convoId: convo,
          type: type,
          senderDeviceId: 'd',
          ciphertextB64: '',
          createdAtMs: t,
        );
    for (var i = 0; i < 50; i++) {
      await put('m$i', 1000 + i, 'msg');
    }
    await put('a-old', 10, 'att');
    await put('a-new', 5000, 'att');
    // Та же миллисекунда — порядок по вставке, как у listEventsChronological.
    await put('a-tie', 5000, 'att');
    await put('other', 9000, 'att', convo: 'x');

    // Старый запрос в окне 20 не видит свежего вложения — так было.
    final oldest = await db.listEventsChronological('c', limit: 20);
    expect(oldest.map((r) => r['event_id']), isNot(contains('a-new')));

    final newest = await db.listNewestEventsChronological('c', limit: 20);
    final ids = newest.map((r) => r['event_id']).toList();
    expect(ids.length, 20);
    expect(ids.sublist(18), ['a-new', 'a-tie']);
    expect(ids, isNot(contains('other')));
    final times = newest.map((r) => r['created_at_ms'] as int).toList();
    expect(times, [...times]..sort());

    final atts = await db.listNewestEventsChronological(
      'c',
      limit: 5000,
      type: 'att',
    );
    expect(atts.map((r) => r['event_id']), ['a-old', 'a-new', 'a-tie']);
  });
}
