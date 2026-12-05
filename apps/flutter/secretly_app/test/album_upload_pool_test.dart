// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т3.1 (п. 2): снимки альбома грузятся по два разом,
// результат — по исходному номеру; сбой не оставляет загрузки висеть.

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';

void main() {
  test('порядок по номеру при завершении вразнобой; не больше двух разом', () async {
    var running = 0;
    var peak = 0;
    final delays = [30, 5, 20, 1, 10];
    final out = await AppController.runOrderedUploadPool<String>(
      count: 5,
      concurrency: 2,
      task: (i) async {
        running++;
        if (running > peak) peak = running;
        await Future<void>.delayed(Duration(milliseconds: delays[i]));
        running--;
        return 'r$i';
      },
    );
    expect(out, ['r0', 'r1', 'r2', 'r3', 'r4']);
    expect(peak, 2);
  });

  test('отменённый (null) остаётся пустым местом', () async {
    final out = await AppController.runOrderedUploadPool<int>(
      count: 3,
      concurrency: 2,
      task: (i) async => i == 1 ? null : i,
    );
    expect(out, [0, null, 2]);
  });

  test('сбой: новые не начинаются, идущий дожидается, ошибка поднимается', () async {
    final started = <int>[];
    var slowFinished = false;
    await expectLater(
      AppController.runOrderedUploadPool<int>(
        count: 6,
        concurrency: 2,
        task: (i) async {
          started.add(i);
          if (i == 0) {
            await Future<void>.delayed(const Duration(milliseconds: 40));
            slowFinished = true;
            return 0;
          }
          await Future<void>.delayed(const Duration(milliseconds: 5));
          throw StateError('сеть');
        },
      ),
      throwsA(isA<StateError>()),
    );
    expect(slowFinished, isTrue, reason: 'идущая загрузка не брошена');
    expect(started, [0, 1], reason: 'после сбоя новые не начинались');
  });

  test('пусто и один', () async {
    expect(
      await AppController.runOrderedUploadPool<int>(
        count: 0,
        concurrency: 2,
        task: (i) async => i,
      ),
      isEmpty,
    );
    expect(
      await AppController.runOrderedUploadPool<int>(
        count: 1,
        concurrency: 2,
        task: (i) async => 7,
      ),
      [7],
    );
  });
}
