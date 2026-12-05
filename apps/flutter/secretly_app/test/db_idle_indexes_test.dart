// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Частичные индексы под запросы покоя (03.12.2026,
// docs/PERF_DB_IDLE_2026-12-03.md). Индекс только ускоряет поиск: выборки
// остаются прежними, а сбой его создания не мешает открыть базу.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

Future<String> _plan(AppDb db, String sql, [List<Object?>? args]) async {
  final rows = await db.rawQueryForTesting('EXPLAIN QUERY PLAN $sql', args);
  return rows.map((r) => r['detail']).join(' | ');
}

Future<Set<Object?>> _indexNames(AppDb db) async {
  final rows = await db.rawQueryForTesting(
    "SELECT name FROM sqlite_master WHERE type = 'index'",
  );
  return rows.map((r) => r['name']).toSet();
}

Future<void> _outboxRow(
  AppDb db,
  String id, {
  required String state,
  int deliverAtMs = 0,
  int? lockedAtMs,
}) => db.rawInsertForTesting(
  'INSERT INTO outbox (msg_id, to_device_id, ciphertext_b64, ttl_seconds, '
  'state, attempt_count, next_retry_at_ms, created_at_ms, deliver_at_ms, '
  'locked_by_worker, locked_at_ms) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
  [
    id, 'dev', 'x', 60, state, 0, 0, 1, deliverAtMs,
    lockedAtMs == null ? null : 'w', lockedAtMs,
  ],
);

void main() {
  final now = DateTime.now().millisecondsSinceEpoch;

  test('новая база: три индекса созданы, выключатель включён', () async {
    final db = await AppDb.openForTesting();
    expect(AppDb.kDbIdleIndexes, isTrue);
    expect(await _indexNames(db), containsAll(AppDb.idleIndexes.keys));
  });

  test('запросы покоя берут новые индексы, остальные — прежние', () async {
    final db = await AppDb.openForTesting();
    expect(
      await _plan(
        db,
        'UPDATE outbox SET locked_by_worker = NULL, locked_at_ms = NULL '
        'WHERE locked_at_ms IS NOT NULL AND locked_at_ms <= ?',
        [now],
      ),
      contains('USING INDEX outbox_locked_at_idx'),
    );
    expect(
      await _plan(
        db,
        'SELECT msg_id FROM outbox WHERE deliver_at_ms > ? AND state = ? '
        'AND deliver_at_ms > 0 ORDER BY deliver_at_ms ASC LIMIT 100',
        [now, 'sent'],
      ),
      contains('USING INDEX outbox_held_deliver_idx'),
    );
    for (final group in ["NOT LIKE 'group:%' AND convo_id NOT LIKE 'req:%'",
        "LIKE 'group:%'"]) {
      expect(
        await _plan(
          db,
          'SELECT * FROM events WHERE local_state = ? '
          'AND scheduled_at_ms IS NOT NULL AND scheduled_at_ms <= ? '
          'AND convo_id $group ORDER BY scheduled_at_ms ASC, rowid ASC LIMIT 50',
          ['scheduled', now],
        ),
        contains('USING INDEX events_scheduled_due_idx'),
      );
    }
    // Очередь отправки и лента: новые индексы их не перехватывают.
    expect(
      await _plan(
        db,
        "SELECT * FROM outbox WHERE state IN ('pending','retry','sending') "
        'AND next_retry_at_ms <= ? ORDER BY priority DESC, created_at_ms ASC '
        'LIMIT 50',
        [now],
      ),
      contains('USING INDEX outbox_state_retry_idx'),
    );
    expect(
      await _plan(
        db,
        'SELECT * FROM events WHERE convo_id = ? '
        'ORDER BY created_at_ms DESC LIMIT 50',
        ['c'],
      ),
      contains('USING INDEX events_convo_created_idx'),
    );
  });

  test('выборки те же: отложенные в очереди и зависшие аренды', () async {
    final db = await AppDb.openForTesting();
    await _outboxRow(db, 'now', state: 'sent');
    await _outboxRow(db, 'held', state: 'sent', deliverAtMs: now + 60000);
    await _outboxRow(db, 'past', state: 'sent', deliverAtMs: now - 1);
    await _outboxRow(db, 'pend', state: 'pending', deliverAtMs: now + 60000);
    final held = await db.outboxHeldScheduledRows(nowMs: now);
    expect(held.map((r) => r['msg_id']), ['held']);

    await _outboxRow(db, 'stale', state: 'sending', lockedAtMs: now - 50000);
    await _outboxRow(db, 'fresh', state: 'sending', lockedAtMs: now);
    expect(
      await db.outboxRecoverStaleLeases(olderThanMs: now - 45000),
      1,
    );
    final locked = await db.rawQueryForTesting(
      'SELECT msg_id FROM outbox WHERE locked_at_ms IS NOT NULL',
    );
    expect(locked.map((r) => r['msg_id']), ['fresh']);
  });

  test('старая база без индексов получает их при открытии', () async {
    final dir = await Directory.systemTemp.createTemp('idle_idx');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/app.db';
    final first = await AppDb.openForTesting(path: path);
    for (final name in AppDb.idleIndexes.keys) {
      await first.rawQueryForTesting('DROP INDEX IF EXISTS $name');
    }
    expect(await _indexNames(first), isNot(contains('outbox_locked_at_idx')));
    await first.close();

    final second = await AppDb.openForTesting(path: path);
    expect(await _indexNames(second), containsAll(AppDb.idleIndexes.keys));
    await second.close();
  });

  test('сбой создания индекса не ломает открытие', () async {
    ffi.sqfliteFfiInit();
    // Нет таблиц outbox/events — каждый CREATE INDEX падает, а вызов — нет.
    final raw = await ffi.databaseFactoryFfi.openDatabase(
      ffi.inMemoryDatabasePath,
    );
    await expectLater(AppDb.ensureIdleIndexes(raw), completes);
    await raw.close();
  });

  test('baseOpen чинит индексы при каждом открытии', () {
    final src = File('lib/storage/app_db.dart').readAsStringSync();
    final base = src.indexOf('Future<void> baseOpen(Database db) async {');
    expect(base, greaterThan(0));
    expect(
      src.indexOf('await ensureIdleIndexes(db);', base),
      greaterThan(base),
    );
  });
}
