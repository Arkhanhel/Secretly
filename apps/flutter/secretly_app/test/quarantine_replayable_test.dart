// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т1.1 (п. 35 аудита): 500 «остывающих» безнадёжных строк
// карантина закрывали окно выборки — свежая строка (например, из NSE iOS без
// отправителя) не пробовалась никогда.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/storage/app_db.dart';

void main() {
  const hopeless = 3;
  const retryMs = 3600000;

  test('остывающие не закрывают окно; курсор; часы назад', () async {
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    const now = 10000000;
    for (var i = 0; i < 520; i++) {
      final id = 'old${i.toString().padLeft(4, '0')}';
      await db.inboxQuarantineUpsert(
        msgId: id,
        senderDeviceId: 'peer',
        ciphertextB64: 'x',
        nowMs: 1000 + i,
      );
      for (var a = 0; a < hopeless; a++) {
        await db.inboxQuarantineMarkAttempt(msgId: id, nowMs: now - 1000);
      }
    }
    // Свежая строка из NSE: без отправителя, позже всех.
    await db.inboxQuarantineUpsert(
      msgId: 'nse1',
      senderDeviceId: null,
      ciphertextB64: 'y',
      nowMs: now,
    );

    // Как было: 500 старейших — свежей среди них нет.
    final old = await db.inboxQuarantineListAll(limit: 500);
    expect(old.map((r) => r['msg_id']), isNot(contains('nse1')));

    final ready = await db.inboxQuarantineListReplayable(
      nowMs: now,
      hopelessAfterAttempts: hopeless,
      retryMs: retryMs,
    );
    expect(ready.map((r) => r['msg_id']), ['nse1']);

    // Решение запроса совпадает с прежней проверкой в Dart по каждой строке.
    for (final r in await db.inboxQuarantineListAll(limit: 2000)) {
      final tooSoon = AppController.quarantineReplayTooSoonForRow(r, nowMs: now);
      expect(ready.any((x) => x['msg_id'] == r['msg_id']), !tooSoon);
    }

    // Пауза вышла — остывшие снова в выборке; курсор продолжает с места.
    final later = now + retryMs + 1;
    final page1 = await db.inboxQuarantineListReplayable(
      nowMs: later,
      hopelessAfterAttempts: hopeless,
      retryMs: retryMs,
      limit: 300,
    );
    expect(page1.length, 300);
    final last = page1.last;
    final page2 = await db.inboxQuarantineListReplayable(
      nowMs: later,
      hopelessAfterAttempts: hopeless,
      retryMs: retryMs,
      afterCreatedAtMs: last['created_at_ms'] as int,
      afterMsgId: last['msg_id'] as String,
      limit: 300,
    );
    expect(page2.length, 221);
    expect(page2.last['msg_id'], 'nse1');
    expect(
      {...page1.map((r) => r['msg_id']), ...page2.map((r) => r['msg_id'])}.length,
      521,
    );

    // Часы ушли назад — пробуем, а не молчим (как прежняя проверка).
    final back = await db.inboxQuarantineListReplayable(
      nowMs: now - 5000,
      hopelessAfterAttempts: hopeless,
      retryMs: retryMs,
      limit: 2000,
    );
    expect(back.length, 521);

    // Остывающие — для напоминания отправителю.
    final cooling = await db.inboxQuarantineListCooling(
      nowMs: now,
      hopelessAfterAttempts: hopeless,
      retryMs: retryMs,
    );
    expect(cooling.length, 200);
  });

  test('своя уборка — по отправителю, без предела 500', () async {
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    for (var i = 0; i < 600; i++) {
      await db.inboxQuarantineUpsert(
        msgId: 'p$i',
        senderDeviceId: 'peer',
        ciphertextB64: 'x',
        nowMs: i,
      );
    }
    await db.inboxQuarantineUpsert(
      msgId: 'self1',
      senderDeviceId: 'me',
      ciphertextB64: 'x',
      nowMs: 9999,
    );
    expect(await db.inboxQuarantineDeleteBySender('me'), 1);
    expect(await db.inboxQuarantineCountAll(), 600);
  });
}
