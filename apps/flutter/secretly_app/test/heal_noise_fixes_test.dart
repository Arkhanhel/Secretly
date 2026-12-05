// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/storage/app_db.dart';

/// Н-9, Н-10, Н-11 (28.11.2026, docs/TZ_DELIVERED_WHEN_CLOSED_2026-11-28.md):
/// лишние «лечения» сессии, найденные живой проверкой 779.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ctl = File('lib/app/app_controller.dart').readAsStringSync();

  group('Н-11: молчание считается после нашей отправки', () {
    const now = 100 * 60 * 1000;
    const inbound = now - 10 * 60 * 1000; // собеседник писал 10 мин назад

    bool decide({int? firstAfter, required int lastOut}) =>
        SilenceRecoveryPlanner.shouldRecover(
          hasSentToPeer: true,
          lastInboundAtMs: inbound,
          lastOutboundAtMs: lastOut,
          lastRecoveryAttemptAtMs: null,
          nowMs: now,
          firstOutboundAfterInboundAtMs: firstAfter,
        );

    test('написали 5 с назад — ждём ответа, сессию не трогаем (случай 779)', () {
      expect(decide(firstAfter: now - 5000, lastOut: now - 5000), isFalse);
    });

    test('первое сообщение без ответа 3 мин — лечим, даже если пишем дальше', () {
      expect(decide(firstAfter: now - 3 * 60 * 1000, lastOut: now - 1000), isTrue);
    });

    test('первая отправка неизвестна — по последней, как раньше', () {
      expect(decide(lastOut: now - 8 * 60 * 1000), isTrue);
      expect(decide(lastOut: now - 30 * 1000), isFalse);
    });

    test('ответил после нашей отправки — не молчит', () {
      expect(
        SilenceRecoveryPlanner.shouldRecover(
          hasSentToPeer: true,
          lastInboundAtMs: now - 1000,
          lastOutboundAtMs: now - 3 * 60 * 1000,
          lastRecoveryAttemptAtMs: null,
          nowMs: now,
        ),
        isFalse,
      );
    });

    test('первая своя отправка после входящего — из базы', () async {
      final db = await AppDb.openForTesting();
      try {
        for (final (id, at, dev) in [
          ('e1', 1000, 'me'),
          ('e2', 5000, 'peer'),
          ('e3', 7000, 'me'),
          ('e4', 9000, 'me'),
        ]) {
          await db.insertEvent(
            eventId: id,
            convoId: 'P',
            type: 'msg',
            senderDeviceId: dev,
            ciphertextB64: 'x',
            createdAtMs: at,
          );
        }
        expect(
          await db.earliestOwnEventAtMsForConvoAfter(
            convoId: 'P', senderDeviceId: 'me', afterMs: 5000,
          ),
          7000,
        );
        expect(
          await db.earliestOwnEventAtMsForConvoAfter(
            convoId: 'P', senderDeviceId: 'me', afterMs: 9000,
          ),
          isNull,
        );
      } finally {
        await db.close();
      }
    });

    test('детектор передаёт первую отправку после входящего', () {
      final i = ctl.indexOf('Future<bool> _maybeRunSilenceRecoveryForPeer(');
      final body = ctl.substring(i, i + 2500);
      expect(body.contains('earliestOwnEventAtMsForConvoAfter('), isTrue);
      expect(
        body.contains('firstOutboundAfterInboundAtMs: firstOutboundAfterInboundAtMs,'),
        isTrue,
      );
    });
  });

  group('Н-10: повтор принятого сообщения — «доставлено» заново', () {
    test('в ветке повтора ставится отчёт до подтверждения', () {
      final end = ctl.indexOf('return true; // already applied under another relay msg_id');
      final start = ctl.lastIndexOf("DiagLog.event('inbox', 'apply_dedup_payload'", end);
      expect(start > 0 && end > start, isTrue);
      final branch = ctl.substring(start, end);
      expect(branch.contains('await db.pendingReceiptUpsert('), isTrue);
      expect(branch.contains('status: MessageReceiptState.delivered,'), isTrue);
      expect(branch.contains("'redelivered_on_dup'"), isTrue);
      expect(branch.contains('!isOwnDeviceId(dupSenderDev)'), isTrue);
    });
  });

  group('Н-9: NACK — только устройству-отправителю', () {
    test('адресно без условия на NACK v2; нет отправителя — заявку убрать', () {
      expect(ctl.contains('final nackOnlyToSender = isNackRecord;'), isTrue);
      expect(ctl.contains('_nackV2Active &&\n            targetDeviceIds.isNotEmpty &&'), isFalse);
      final i = ctl.indexOf('if (isNackRecord && targetDeviceIds.isEmpty) {');
      expect(i, greaterThan(0));
      expect(ctl.substring(i, i + 300).contains('dropOwnOnly.add(record);'), isTrue);
    });

    test('у отправителя нет набора ключей — заявки к нему удаляются', () {
      final i = ctl.indexOf("if (failReason == 'not_found') {");
      expect(i, greaterThan(0));
      final body = ctl.substring(i, i + 800);
      expect(body.contains('pendingReceiptDeleteRecords(deadNacks)'), isTrue);
      expect(body.contains("'nack_drop_dead_sender'"), isTrue);
    });
  });
}
