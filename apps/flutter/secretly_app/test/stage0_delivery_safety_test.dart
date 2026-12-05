// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/client3_flags.dart';
import 'package:secretly_app/entitlements/entitlement_signature.dart';
import 'package:secretly_app/messages/message_delivery_state.dart';
import 'package:secretly_app/storage/app_db.dart';

/// Этап 0 ТЗ «доставлено при закрытом приложении» (28.11.2026,
/// docs/TZ_DELIVERED_WHEN_CLOSED_2026-11-28.md): п. 2–4 и блок `client3`.
/// П. 1 (атомарная запись сессии) — `ratchet_cas_persist_test.dart`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ctl = File('lib/app/app_controller.dart').readAsStringSync();

  group('п. 2: фон не шифрует отчёты (Н-3)', () {
    test('слив отчётов в фоне выходит сразу, кто бы его ни позвал', () {
      final i = ctl.indexOf('Future<int> _flushPendingReceiptsBestEffort()');
      final head = ctl.substring(i, i + 700);
      final guard = head.indexOf('if (_backgroundInboundMode) {');
      expect(guard, greaterThan(0));
      expect(
        guard < head.indexOf('_pendingReceiptFlushInFlight'),
        isTrue,
        reason: 'защита — первым делом, до любых чтений и шифрования',
      );
    });

    test('путь комнат больше не обходит защиту личных', () {
      final i = ctl.indexOf('convoId: groupId,\n                  status: MessageReceiptState.delivered');
      expect(i, greaterThan(0));
      final after = ctl.substring(i, i + 1400);
      expect(after.contains('if (_backgroundInboundMode) {'), isTrue);
      expect(
        after.indexOf('if (_backgroundInboundMode) {') <
            after.indexOf('unawaited(_flushPendingReceiptsBestEffort())'),
        isTrue,
      );
    });
  });

  group('п. 3: фон перепроверяет и продлевает аренду (Н-4)', () {
    test('перед каждым конвертом — продление; не продлилась — стоп', () {
      final src = File('lib/push/background_decrypt.dart').readAsStringSync();
      final fn = src.substring(src.indexOf('Future<bool> yieldOrLeaseLost()'));
      expect(fn.contains('acquireDecryptLease('), isTrue);
      expect(fn.contains("'bg_decrypt_lease_lost'"), isTrue);
      expect(src.contains('shouldYield: yieldOrLeaseLost,'), isTrue);
    });

    test('продление своей аренды удаётся, после захвата основным — нет', () async {
      final db = await AppDb.openForTesting();
      try {
        const ttl = 20000;
        var now = 1000;
        expect(await db.acquireDecryptLease(holder: 'bg-inbox', nowMs: now, ttlMs: ttl), isTrue);
        now += 5000;
        expect(await db.acquireDecryptLease(holder: 'bg-inbox', nowMs: now, ttlMs: ttl), isTrue,
            reason: 'своя — продлевается');
        await db.forceDecryptLease(holder: 'main', nowMs: now, ttlMs: 30000);
        expect(await db.acquireDecryptLease(holder: 'bg-inbox', nowMs: now + 1, ttlMs: ttl), isFalse,
            reason: 'основной забрал — фон обязан остановиться');
      } finally {
        await db.close();
      }
    });
  });

  group('п. 4: NACK сохраняется только под долей (Н-5)', () {
    test('без разрешения выбрасывается (как было), с разрешением — сохраняется', () async {
      final db = await AppDb.openForTesting();
      try {
        const now = 1000;
        await db.pendingReceiptUpsert(
          peerDeviceId: 'devX', peerProfileId: 'P', payloadEventId: 'm-old',
          convoId: null, status: MessageReceiptState.nackUndecryptable,
          createdAtMs: now, updatedAtMs: now,
        );
        await db.pendingReceiptUpsert(
          peerDeviceId: 'devX', peerProfileId: 'P', payloadEventId: 'm-new',
          convoId: null, status: MessageReceiptState.nackUndecryptable,
          createdAtMs: now, updatedAtMs: now, allowNack: true,
        );
        final rows = await db.pendingReceiptList(limit: 50);
        expect(rows.map((r) => r.payloadEventId), ['m-new']);
        expect(rows.single.status, MessageReceiptState.nackUndecryptable);
      } finally {
        await db.close();
      }
    });

    test('решает доля nack_store_share; без неё — только счётчик замера', () {
      final i = ctl.indexOf('if (!_client3On(Client3Feature.nackStore)) {');
      expect(i, greaterThan(0));
      final block = ctl.substring(i, i + 900);
      expect(block.contains("localKvCounterInc('nack_would_send')"), isTrue);
      expect(block.contains('allowNack: true'), isTrue);
    });
  });

  group('блок client3', () {
    test('без проверенной подписи — все доли 0', () {
      final f = Client3Flags.fromConfigResponse(
        {'client3': {'ratchet_cas_share': 100, 'nack_store_share': 100}},
        verified: false,
      );
      for (final x in Client3Feature.values) {
        expect(f.shareOf(x), 0);
      }
    });

    test('доли читаются и делятся по устройству стабильно', () {
      final f = Client3Flags.fromConfigResponse(
        {'client3': {'ratchet_cas_share': 100, 'nack_store_share': 0, 'bg_receipts_share': 37}},
        verified: true,
      );
      expect(f.enabledFor(Client3Feature.ratchetCas, 'dev-1'), isTrue);
      expect(f.enabledFor(Client3Feature.nackStore, 'dev-1'), isFalse);
      expect(
        f.enabledFor(Client3Feature.bgReceipts, 'dev-1'),
        f.enabledFor(Client3Feature.bgReceipts, 'dev-1'),
      );
      expect(f.enabledFor(Client3Feature.ratchetCas, ''), isFalse);
    });

    test('подписываемая строка — порядок перечисления, как у Rust', () {
      expect(
        client3SigningMessage(sharesInOrder: [5, 0, 25], issuedAtMs: 1700),
        'secretly-client3-v1|5|0|25|1700',
      );
      expect(
        Client3Feature.values.map((f) => f.key).toList(),
        ['ratchet_cas_share', 'nack_store_share', 'bg_receipts_share'],
      );
    });

    test('флаг шифрования ставит только основной изолят', () {
      final i = ctl.indexOf('void _applyClient3Flags(Client3Flags next, {bool resolved = false}) {');
      final body = ctl.substring(i, i + 700);
      expect(body.contains('if (!_backgroundInboundMode) {'), isTrue);
      expect(body.contains('RatchetSessionManagerV3.casPersistEnabled'), isTrue);
    });
  });
}
