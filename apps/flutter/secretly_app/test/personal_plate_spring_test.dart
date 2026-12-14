// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// «Личные» на iPhone: пружина, резина, отклик на бросок (04.12.2026).
import 'dart:io';

import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chats_screen.dart';
import 'package:secretly_app/ui/motion/motion.dart';

void main() {
  group('резина iOS дальше открытой', () {
    double pull(double from, double d) =>
        personalRubberPull(from, d, max: 120, stretchMax: 90);

    test('до открытой — палец 1:1', () {
      expect(pull(0, 50), 50);
      expect(pull(100, 20), 120);
      expect(pull(120, -30), 90);
    });

    test('дальше открытой — туже с каждым шагом и не дальше предела', () {
      final a = pull(120, 20) - 120;
      final b = pull(180, 20) - 180;
      expect(a, closeTo(11, 0.01));
      expect(b, lessThan(a / 2));
      var e = 120.0;
      for (var i = 0; i < 200; i++) {
        e = pull(e, 30);
      }
      expect(e, lessThanOrEqualTo(210));
    });

    test('шаг через границу: остаток идёт в резину', () {
      expect(pull(110, 30), closeTo(120 + 20 * 0.55, 0.01));
    });

    test('вверх — без резины и не ниже нуля', () {
      expect(pull(200, -50), 150);
      expect(pull(10, -50), 0);
    });
  });

  group('отпустил палец', () {
    // 05.12.2026 (строка 4b, владелец: «чтобы больше нужно было усилий,
    // как в Telegram»): бросок открывает только после четверти хода.
    test('бросок вниз открывает после четверти хода', () {
      expect(personalReleaseOpens(0.3, 900), isTrue);
      expect(personalReleaseOpens(0.2, 900), isFalse);
      expect(personalReleaseOpens(0.3, 600), isFalse);
    });

    test('бросок вверх закрывает даже почти открытую', () {
      expect(personalReleaseOpens(0.95, -500), isFalse);
    });

    test('без броска — после 60 % хода', () {
      expect(personalReleaseOpens(0.59, 0), isFalse);
      expect(personalReleaseOpens(0.6, 0), isTrue);
      expect(personalReleaseOpens(1.4, 100), isTrue);
    });
  });

  group('отпустил в резине открытой плашки', () {
    double v(double extent, double finger) =>
        personalReleaseVelocity(extent, finger, max: 120, stretchMax: 90);

    test('наружу — скорость плашки, а не пальца', () {
      // r ≈ 1,55 (как в журнале 862): наклон резины ≈ 0,04.
      expect(v(186, 6840), lessThan(400));
      expect(v(186, 6840), greaterThan(0));
      // До открытой и к открытой — как есть.
      expect(v(100, 2000), 2000);
      expect(v(186, -2000), -2000);
    });

    test('бросок вниз из резины не упирается в предел (без застревания)', () {
      // Журнал 862: v до 6840 px/с при r 1,51–1,58.
      for (final finger in [1500.0, 3500.0, 6840.0]) {
        for (final extent in [181.0, 186.0, 190.0]) {
          final sim = SpringSimulation(
            Springs.glassMaterialize.description,
            extent,
            120,
            v(extent, finger),
          );
          var peak = extent;
          for (var t = 0.0; t < 1.5; t += 1 / 120) {
            peak = peak > sim.x(t) ? peak : sim.x(t);
          }
          expect(peak, lessThan(120 + 90 - 5), reason: 'v=$finger e=$extent');
        }
      }
    });
  });

  test('🔴 сторож: пружина, пульс и резина — iPhone и «желейный» Android', () {
    final s = File('lib/ui/chats_screen.dart').readAsStringSync();
    expect(s, contains('(defaultTargetPlatform == TargetPlatform.iOS ||'));
    expect(s, contains('(androidJellyActive && kAndroidJellyPersonal)'));
    expect(s, contains('trigger: _personalPop,'));
    expect(s, contains('? Springs.island'));
    expect(s, contains('_rubberPull(_pullExtent, d.delta.dy)'));
    // Android без «желе» (выключатель) — прежний путь 252 и флаг закрытия.
    expect(s, contains('static const double _personalPullMax = 252;'));
    expect(s, contains('_isClosingPull = !_personalSpring ||'));
  });

  test('🔴 сторож «Жидкости»: капля падает один раз за открытие', () {
    final s = File('lib/ui/chats_screen.dart').readAsStringSync();
    // Защёлка ставится при открытии и снимается только полным закрытием.
    expect(s, contains('if (!_personalDropLatched) {'));
    expect('    _personalDropLatched = false;'.allMatches(s).length, 1);
    expect(s, contains('if (fullyClosed) {'));
    // Назад из резины — пружина без отскока (не проваливается ниже открытой).
    expect(s, contains('final fromStretch = opening && _pullExtent > target;'));
    expect(s, contains('liquid: _personalSpring,'));
  });

  test('🔴 сторож: плашка без шума, кадр — только плашки, скорость своя', () {
    final s = File('lib/ui/chats_screen.dart').readAsStringSync();
    expect(s, contains('isFrostedGlass: !liquid,'));
    expect(s, contains('valueListenable: _pullFrame,'));
    expect(s, contains('_pullVelocity?.getVelocity().pixelsPerSecond.dy'));
    expect(s, contains('(_personalSpring && _pullExtent > 0.5)'));
    expect(s, contains('tolerance: _kPullTolerance,'));
  });
}
