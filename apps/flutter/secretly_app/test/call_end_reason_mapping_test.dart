// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter_test/flutter_test.dart';

import 'package:secretly_app/calls/call_event.dart';
import 'package:secretly_app/calls/call_failure.dart';
import 'package:secretly_app/calls/call_state.dart';

void main() {
  group('callRecordResultFromEndReason', () {
    test('maps remote superseded attempts to failed result', () {
      expect(
        callRecordResultFromEndReason(
          reason: CallEndReason.remoteSuperseded,
          didConnect: false,
          direction: CallRecordDirection.outgoing,
        ),
        CallRecordResult.failed,
      );
    });

    test('keeps remote hangup semantics unchanged', () {
      expect(
        callRecordResultFromEndReason(
          reason: CallEndReason.remoteHangup,
          didConnect: true,
          direction: CallRecordDirection.outgoing,
        ),
        CallRecordResult.completed,
      );
    });

    // 🔴 Чья это лента (07.08.2026, поле: «есть пузырь о "Отменённом звонке",
    // а не пропущенном»). Один и тот же обрыв означает разное с разных сторон,
    // и раньше обе стороны получали точку зрения звонившего.
    test('входящий без соединения — ПРОПУЩЕННЫЙ, кто бы ни оборвал', () {
      for (final reason in const [
        CallEndReason.remoteHangup, // звонивший передумал
        CallEndReason.localHangup, // я убрал звонок, не приняв
      ]) {
        expect(
          callRecordResultFromEndReason(
            reason: reason,
            didConnect: false,
            direction: CallRecordDirection.incoming,
          ),
          CallRecordResult.missed,
          reason: '$reason',
        );
      }
    });

    test('исходящий без соединения остаётся ОТМЕНЁННЫМ', () {
      // Обратная защёлка: «отменил» — это про того, кто звонил. Утащить сюда
      // «пропущенный» значило бы сказать человеку, что он пропустил свой
      // собственный звонок.
      expect(
        callRecordResultFromEndReason(
          reason: CallEndReason.localHangup,
          didConnect: false,
          direction: CallRecordDirection.outgoing,
        ),
        CallRecordResult.canceled,
      );
    });

    test('осознанный отказ остаётся ОТКЛОНЁННЫМ, а не пропущенным', () {
      // Граница правки: «Отклонить» приходит своей причиной и обязано остаться
      // отказом. Иначе разница между «не услышал» и «не захотел» исчезает.
      expect(
        callRecordResultFromEndReason(
          reason: CallEndReason.localDecline,
          didConnect: false,
          direction: CallRecordDirection.incoming,
        ),
        CallRecordResult.declined,
      );
    });
  });

  // Разбор пузырей 30.11.2026: звонок Dima, который просто не взял трубку,
  // у звонившей показался «Ошибкой связи». Таблица исходов — по строкам.
  group('пузыри звонков: все исходы (30.11.2026)', () {
    CallRecordResult r(
      CallEndReason reason, {
      required CallRecordDirection direction,
      bool didConnect = false,
      bool? answered,
      bool remoteBusy = false,
    }) => callRecordResultFromEndReason(
      reason: reason,
      didConnect: didConnect,
      direction: direction,
      answered: answered,
      remoteBusy: remoteBusy,
    );
    const out = CallRecordDirection.outgoing;
    const inc = CallRecordDirection.incoming;

    test('3: не ответили за 45 с — «Нет ответа» у звонящего, пропущенный у собеседника', () {
      final result = r(CallEndReason.timeout, direction: out, answered: false);
      expect(result, CallRecordResult.canceled);
      expect(
        callRecordIsNoAnswer(result: result, direction: out, endReason: 'timeout'),
        isTrue,
      );
      expect(
        callRecordResultLabel(
          result,
          isRu: true,
          direction: out,
          isVideo: false,
          endReason: 'timeout',
        ),
        'Нет ответа',
      );
      expect(r(CallEndReason.timeout, direction: inc, answered: false), CallRecordResult.missed);
    });

    test('2: сброс звонящим до ответа — по-прежнему «Отменённый», не «Нет ответа»', () {
      final result = r(CallEndReason.localHangup, direction: out, answered: false);
      expect(result, CallRecordResult.canceled);
      expect(
        callRecordResultLabel(
          result,
          isRu: true,
          direction: out,
          isVideo: false,
          endReason: 'localHangup',
        ),
        'Отменённый звонок',
      );
    });

    test('5: собеседник занят — «Абонент занят»; обычный отказ — «Отклонённый»', () {
      expect(r(CallEndReason.remoteDecline, direction: out, remoteBusy: true), CallRecordResult.busy);
      expect(r(CallEndReason.remoteDecline, direction: out), CallRecordResult.declined);
    });

    test('6: ответили, но связь не поднялась — «Ошибка связи» с обеих сторон', () {
      expect(r(CallEndReason.timeout, direction: out, answered: true), CallRecordResult.failed);
      expect(r(CallEndReason.timeout, direction: inc, answered: true), CallRecordResult.failed);
    });

    test('7: поговорили и связь оборвалась — разговор с длительностью', () {
      expect(r(CallEndReason.error, direction: out, didConnect: true, answered: true), CallRecordResult.completed);
      expect(r(CallEndReason.error, direction: inc, didConnect: true, answered: true), CallRecordResult.completed);
    });

    test('8: ошибка у собеседника до ответа — для него звонок пропущен', () {
      expect(r(CallEndReason.error, direction: inc, answered: false), CallRecordResult.missed);
      expect(r(CallEndReason.error, direction: out, answered: false), CallRecordResult.failed);
    });

    test('без признака «ответили» (записи задним числом) — прежние правила', () {
      expect(r(CallEndReason.timeout, direction: out), CallRecordResult.failed);
      expect(r(CallEndReason.timeout, direction: inc), CallRecordResult.missed);
      expect(r(CallEndReason.error, direction: inc), CallRecordResult.failed);
    });

    test('«Нет ответа» не цепляет входящие и прочие причины', () {
      expect(
        callRecordIsNoAnswer(result: CallRecordResult.canceled, direction: inc, endReason: 'timeout'),
        isFalse,
      );
      expect(
        callRecordIsNoAnswer(result: CallRecordResult.canceled, direction: out, endReason: 'remoteHangup'),
        isFalse,
      );
      expect(
        callRecordIsNoAnswer(result: CallRecordResult.canceled, direction: out),
        isFalse,
      );
    });
  });

  group('call reason parsers', () {
    test('parseCallEndReason accepts known values and rejects unknown ones', () {
      expect(parseCallEndReason('timeout'), CallEndReason.timeout);
      expect(parseCallEndReason('remoteHangup'), CallEndReason.remoteHangup);
      expect(parseCallEndReason(''), isNull);
      expect(parseCallEndReason('not-a-reason'), isNull);
    });

    test('parseCallFailureCode accepts known values and rejects unknown ones', () {
      expect(
        parseCallFailureCode('connectionInterrupted'),
        CallFailureCode.connectionInterrupted,
      );
      expect(
        parseCallFailureCode('signalingConflict'),
        CallFailureCode.signalingConflict,
      );
      expect(parseCallFailureCode(''), isNull);
      expect(parseCallFailureCode('not-a-code'), isNull);
    });
  });
}