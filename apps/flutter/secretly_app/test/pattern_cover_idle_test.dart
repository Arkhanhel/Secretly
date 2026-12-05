// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Нагрев на профилях с узором (Xiaomi 04.12.2026: 108 к/с без касаний,
// видеочип 100 %): узор в покое не должен заказывать кадр на каждое
// обновление экрана.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/motion/decoration_pacer.dart';
import 'package:secretly_app/ui/profile/pattern_cover.dart';
import 'package:secretly_app/ui/profile/profile_motion.dart';

void main() {
  testWidgets('узор в покое идёт по общему таймеру украшений, не 120 к/с', (
    t,
  ) async {
    DecorationPacer.debugEnable();
    addTearDown(DecorationPacer.debugReset);
    await t.pumpWidget(
      MaterialApp(
        home: SizedBox(
          height: 460,
          child: PatternCoverView(style: PatternCoverStyle.values.first),
        ),
      ),
    );
    // Полосы встают за несколько кадров.
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 8));
    }
    // Покой: кадр не заказан, ждёт общий таймер украшений.
    expect(t.binding.hasScheduledFrame, isFalse);
    expect(debugPacerTimersPending, 1);
    // Таймер срабатывает — один шаг узора, и снова ждёт.
    await t.pump(const Duration(milliseconds: 20));
    await t.pump();
    expect(debugPacerTimersPending, 1);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    expect(debugPacerTimersPending, 0);
  });

  test('🔴 сторож: выключатель покоя узора на месте', () {
    expect(kPatternCoverIdlePaced, isTrue);
  });
}
