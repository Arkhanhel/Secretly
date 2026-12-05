// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// ТЗ PERF Э4 (04.12.2026): сторож связи при здоровых keys и relay не ходит
// на /health каждые 3 с — раз в 30 с. Любой сбой — снова каждый тик.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/perf/perf_switches.dart';

void main() {
  test('🔴 сторож: /health реже только при полностью здоровой связи', () {
    expect(kPerfHealthBackoff, isTrue);
    expect(kPerfHealthyCheckInterval, const Duration(seconds: 30));
    final src = File('lib/app/app_controller.dart').readAsStringSync();
    // Тик остаётся раз в 3 с (самолечение базы, переподключение relay).
    expect(
      src,
      contains('_serviceWatchdogTimer = Timer.periodic(const Duration(seconds: 3)'),
    );
    // Пропуск — только когда всё здорово и без предупреждений.
    final i = src.indexOf('final skipHealth =');
    expect(i, greaterThan(0));
    final cond = src.substring(i, src.indexOf(';', i));
    for (final part in [
      'kPerfHealthBackoff',
      '_keysOnline',
      '_relayOnline',
      '_keysHealthFailStreak == 0',
      '_startupWarning == null',
      '_keysHealthStatus?.isHealthy == true',
      'kPerfHealthyCheckInterval',
    ]) {
      expect(cond, contains(part), reason: part);
    }
    // Отметка «здоров» — только после настоящего опроса обоих.
    expect(src, contains('if (!skipHealth &&\n                    keysOk &&'));
  });
}
