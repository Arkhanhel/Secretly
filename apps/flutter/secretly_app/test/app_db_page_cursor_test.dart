// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Аудит 27.11.2026, п. 27: порядок страниц — `created_at_ms DESC, rowid
// DESC`, а курсор был только временем. Строки той же миллисекунды за
// границей страницы пропадали (на ПК — до перезагрузки, в синхронизации
// истории с телефона — навсегда).
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/sync/peer_history_protocol.dart';

void main() {
  Future<AppDb> seed() async {
    final db = await AppDb.openForTesting();
    Future<void> put(String id, int t) => db.insertEvent(
      eventId: id,
      convoId: 'c',
      type: 'msg',
      senderDeviceId: 'd',
      ciphertextB64: '',
      createdAtMs: t,
    );
    await put('a', 100);
    await put('b', 200);
    await put('t1', 300);
    await put('t2', 300);
    await put('t3', 300);
    await put('d', 400);
    await put('e', 500);
    return db;
  }

  List<String> ids(List<Map<String, Object?>> rows) =>
      rows.map((r) => r['event_id'] as String).toList();

  test('ПК: страницы с одинаковой миллисекундой на границе — без дыр', () async {
    final db = await seed();
    addTearDown(db.close);
    final page1 = await db.listEvents('c', limit: 4);
    expect(ids(page1), ['e', 'd', 't3', 't2']);
    final last = page1.last;

    // Как было: курсор только по времени — t1 теряется.
    final old = await db.listEvents(
      'c',
      limit: 4,
      beforeCreatedAtMs: last['created_at_ms'] as int,
    );
    expect(ids(old), ['b', 'a']);

    final page2 = await db.listEvents(
      'c',
      limit: 4,
      beforeCreatedAtMs: last['created_at_ms'] as int,
      beforeEventId: last['event_id'] as String,
    );
    expect(ids(page2), ['t1', 'b', 'a']);
  });

  test('синхронизация истории: составной курсор и его разбор', () async {
    final db = await seed();
    addTearDown(db.close);
    final seen = <String>[];
    String? cursor;
    for (var i = 0; i < 10; i++) {
      final c = parsePeerHistoryCursor(cursor);
      final rows = await db.listRecentEventsForPeerSync(
        beforeCreatedAtMs: c?.ms,
        beforeEventId: c?.eventId,
        limit: 2,
      );
      seen.addAll(ids(rows));
      if (rows.length < 2) break;
      cursor = formatPeerHistoryCursor(
        rows.last['created_at_ms'] as int,
        rows.last['event_id'] as String,
      );
    }
    expect(seen, ['e', 'd', 't3', 't2', 't1', 'b', 'a']);

    // Прежний формат (ПК шлёт его при «загрузить старее») — как раньше.
    expect(parsePeerHistoryCursor('300'), (ms: 300, eventId: null));
    expect(parsePeerHistoryCursor('300:local:x'), (ms: 300, eventId: 'local:x'));
    expect(parsePeerHistoryCursor(''), isNull);
    expect(parsePeerHistoryCursor('abc'), isNull);
    expect(formatPeerHistoryCursor(300, null), '300');
  });

  test('строка-курсор удалена — как прежде, строго старше времени', () async {
    final db = await seed();
    addTearDown(db.close);
    final rows = await db.listEvents(
      'c',
      limit: 10,
      beforeCreatedAtMs: 300,
      beforeEventId: 'missing',
    );
    expect(ids(rows), ['b', 'a']);
  });
}
