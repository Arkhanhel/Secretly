// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/calls/call_manager.dart';

/// ТЗ звонков этап 2, п. 2.1 `recovery_backoff` (30.11.2026).
///
/// Прод 29.11: одна пара за 4,3 мин дала 2 352 отброшенных сигнала — опрос
/// раз в 1,5 с запускал новую попытку на КАЖДОМ тике. Модель ниже повторяет
/// этот случай: сети нет 4 мин, каждая попытка «висит» до своего конца.
void main() {
  group('паузы восстановления', () {
    test('первая попытка сразу, дальше 2, 4, 8, 8… с', () {
      expect(CallManager.recoveryBackoffDelayMs(0), 0);
      expect(CallManager.recoveryBackoffDelayMs(1), 2000);
      expect(CallManager.recoveryBackoffDelayMs(2), 4000);
      expect(CallManager.recoveryBackoffDelayMs(3), 8000);
      expect(CallManager.recoveryBackoffDelayMs(12), 8000);
      expect(CallManager.recoveryResendGapMs(0), 2000);
      expect(CallManager.recoveryResendGapMs(1), 4000);
      expect(CallManager.recoveryResendGapMs(5), 8000);
    });

    test('идущую попытку моложе 12 с не трогаем', () {
      expect(
        CallManager.recoveryPollShouldKick(
          inFlight: true,
          inFlightAgeMs: 11999,
          msSinceLastKick: 60000,
          attemptsSoFar: 1,
        ),
        isFalse,
      );
      expect(
        CallManager.recoveryPollShouldKick(
          inFlight: true,
          inFlightAgeMs: 12000,
          msSinceLastKick: 60000,
          attemptsSoFar: 1,
        ),
        isTrue,
        reason: 'зависшую — освобождаем',
      );
      expect(
        CallManager.recoveryPollShouldKick(
          inFlight: false,
          inFlightAgeMs: 0,
          msSinceLastKick: 0,
          attemptsSoFar: 0,
        ),
        isTrue,
        reason: 'первая попытка — без паузы',
      );
    });

    test('модель шторма 29.11: за 4 мин без сети — единицы попыток, не сотни', () {
      const tickMs = 1500; // интервал опроса — как в 817
      const attemptLastsMs = 3600; // попытка идёт до 3,6 с (задержка 600*n)
      const totalMs = 4 * 60 * 1000;
      var attempts = 0;
      var lastKick = -1 << 30;
      var inFlightSince = -1;
      var oldStyleKicks = 0;
      for (var t = 0; t <= totalMs; t += tickMs) {
        oldStyleKicks++; // 817: новая попытка на каждом тике
        if (inFlightSince >= 0 && t - inFlightSince >= attemptLastsMs) {
          inFlightSince = -1; // попытка закончилась неудачей
        }
        if (CallManager.recoveryPollShouldKick(
          inFlight: inFlightSince >= 0,
          inFlightAgeMs: inFlightSince >= 0 ? t - inFlightSince : 0,
          msSinceLastKick: t - lastKick,
          attemptsSoFar: attempts,
        )) {
          attempts++;
          lastKick = t;
          inFlightSince = t;
        }
      }
      // Предел 12 попыток в _autoRestartIce дальше не пустит; модель
      // показывает темп: ≈ 0 + 2 + 4 + 8·n с.
      expect(oldStyleKicks, greaterThan(150));
      expect(attempts, lessThanOrEqualTo(32));
      expect(attempts, greaterThanOrEqualTo(25),
          reason: 'попытки продолжаются, но с паузой 8 с');
    });
  });
}
