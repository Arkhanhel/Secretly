// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';

/// 🔴 СТАРЫЙ КОНВЕРТ НЕ ЛЕЧИТ ЗДОРОВУЮ СЕССИЮ (28.11.2026).
///
/// Поле (Android владельца, 07:53): 10 конвертов в карантине от Жени, второго
/// профиля и ещё одного устройства — отложены давно, ключа к ним нет. Каждый
/// запуск, переподключение и раз в час их переигровка проваливалась и слала
/// NACK + «сбрось сессию» (`replay_reset_ping dev=25c9730b failures=3`). Телефон
/// собеседника пересобирал здоровую сессию — и его свежая отметка «прочитано»,
/// попав в это окно, приходила на минуты позже: «2 серые галочки, хотя Женя
/// прочитала».
///
/// Правило: конверт, отложенный ДО рождения текущей сессии с отправителем, —
/// мёртвая история. Без NACK и без сброса; провалив свои попытки — снимается
/// (Fix C). То же правило уже стояло в уборке восстановления (ворота 2).
void main() {
  group('правило', () {
    test('старше сессии — да; моложе, ровесник или нет данных — нет', () {
      expect(
        AppController.quarantineWireStale(sessionEpochMs: 2000, wireParkedMs: 1000),
        isTrue,
      );
      expect(
        AppController.quarantineWireStale(sessionEpochMs: 1000, wireParkedMs: 2000),
        isFalse,
        reason: 'отложен в ТЕКУЩЕЙ сессии — она, может, и сломана: лечить',
      );
      expect(
        AppController.quarantineWireStale(sessionEpochMs: 1000, wireParkedMs: 1000),
        isFalse,
      );
      expect(
        AppController.quarantineWireStale(sessionEpochMs: 0, wireParkedMs: 1000),
        isFalse,
        reason: 'нет сессии v3 — путь прежний',
      );
      expect(
        AppController.quarantineWireStale(sessionEpochMs: 2000, wireParkedMs: 0),
        isFalse,
      );
    });

    test('совпадает с воротами уборки восстановления', () {
      // Уборка не лечит, если сессия родилась не раньше старейшего конверта.
      expect(
        AppController.quarantineSweepResetDecline(
          relayOnline: true,
          sessionEpochMs: 2000,
          oldestParkedMs: 1000,
          lastResetAtMs: 0,
          nowMs: 10 * 60 * 1000,
        ),
        'already_healed',
      );
    });
  });

  group('проводка', () {
    final src = File('lib/app/app_controller.dart').readAsStringSync();

    test('🔴 каждая переигровка сообщает, когда конверт лёг в карантин', () {
      final calls = 'fromQuarantineReplay: true'.allMatches(src).toList();
      expect(calls.length, greaterThanOrEqualTo(2));
      for (final c in calls) {
        final tail = src.substring(c.end, c.end + 160);
        expect(
          tail.contains('replayWireParkedMs:'),
          isTrue,
          reason: 'без времени отказ старого конверта снова лечит сессию',
        );
      }
    });

    test('🔴 отказ переигровки: старый конверт — без NACK и без сброса', () {
      final i = src.indexOf('final supersededQuiet = await _replayWireSuperseded(');
      expect(i, greaterThan(0));
      final after = src.substring(i, i + 1400);
      expect(
        after.contains('if (e is! EpochAheadException && !supersededQuiet) {'),
        isTrue,
        reason: 'и NACK, и сброс живут внутри этого условия',
      );
      final block = after.substring(after.indexOf('!supersededQuiet) {'));
      expect(block.contains('_nackQuarantinedWireOnce(msgId, senderDeviceId)'), isTrue);
    });

    test('🔴 пауза безнадёжных: старый конверт не пере-NACK-ается в обоих заходах',
        () {
      // Перед каждым пере-NACK из паузы стоит проверка «старше сессии».
      final nacks = RegExp(
        r'reNackAfterMs: _quarantineHopelessRetryMs',
      ).allMatches(src).toList();
      var guarded = 0;
      for (final m in nacks) {
        // Вся ветка паузы: от проверки «рано» до пере-NACK.
        final branch = src.substring(
          src.lastIndexOf('_quarantineReplayTooSoon(', m.start),
          m.start,
        );
        if (branch.contains('_quietStaleHopelessWire(')) guarded++;
      }
      expect(guarded, greaterThanOrEqualTo(2), reason: 'заход по отправителю и общий');
    });

    test('🔴 общий заход тоже снимает мёртвые конверты (Fix C)', () {
      final i = src.indexOf('Future<void> _replayAllQuarantine()');
      final end = src.indexOf('\n  Future<', i + 10);
      final body = src.substring(i, end);
      expect(body.contains('quarantineWireSuperseded('), isTrue);
      expect(body.contains('inboxQuarantineDelete(qMsgId)'), isTrue);
      expect(body.contains("'quarantine_retired_superseded'"), isTrue);
    });
  });
}
