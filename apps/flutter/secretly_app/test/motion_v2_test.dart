// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Движение v2 (docs/TZ_MOTION_TELEGRAM_2026-12.md): пружины «отклик +
// отскок», пружинное значение с переносом скорости, замена значка, пульс
// капсулы, кружок выбора, меню сообщения, «желе» стеклянной кнопки.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:secretly_app/ui/chat/reaction_fx.dart';
import 'package:secretly_app/ui/motion/capsule_pulse.dart';
import 'package:secretly_app/ui/motion/glass_match.dart';
import 'package:secretly_app/ui/motion/glass_touch.dart';
import 'package:secretly_app/ui/motion/glyph_swap.dart';
import 'package:secretly_app/ui/motion/marmalade_icons.dart' show kMarmaladeBounce;
import 'package:secretly_app/ui/motion/press_feedback.dart';
import 'package:secretly_app/ui/motion/motion.dart';
import 'package:secretly_app/ui/motion/selection_check.dart';
import 'package:secretly_app/ui/motion/spring_value.dart';
import 'package:secretly_app/ui/widgets/liquid_pressable.dart';

double _overshoot(double zeta) =>
    zeta >= 1 ? 0 : math.exp(-math.pi * zeta / math.sqrt(1 - zeta * zeta));

class _Host extends StatefulWidget {
  const _Host({required this.builder});
  final Widget Function(TickerProvider vsync) builder;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) => widget.builder(this);
}

Widget _app(Widget child) => MaterialApp(home: Center(child: child));

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  group('пружины «отклик + отскок»', () {
    test('пересчёт как у SwiftUI/Telegram', () {
      final d = Springs.glassMorph.description;
      expect(d.mass, 1);
      expect(d.stiffness, closeTo(228.1, 0.1));
      expect(d.damping, closeTo(22.66, 0.01));
      expect(Springs.glassMorph.dampingRatio, closeTo(0.75, 1e-9));
      // iOS 26 Telegram: k 555,027, c 47,118.
      final c = Springs.content.description;
      expect(c.stiffness, closeTo(555.0, 0.5));
      expect(c.damping, closeTo(47.12, 0.05));
      // Меню: масса 5, жёсткость 900, демпфирование 104 → на массу 1.
      final m = Springs.menu.description;
      expect(m.stiffness, closeTo(180, 0.5));
      expect(m.damping, closeTo(20.8, 0.05));
    });

    test('🔴 потолок отскока положения — 6,5 % (кроме «желе» и пульса)', () {
      for (final s in [
        Springs.content,
        Springs.glassMorph,
        Springs.glassMaterialize,
        Springs.lensLift,
        Springs.lensDrop,
        Springs.menu,
        Springs.expand,
        Springs.pop,
        Springs.glyph,
      ]) {
        expect(
          _overshoot(s.dampingRatio),
          lessThanOrEqualTo(0.066),
          reason: '$s',
        );
      }
    });

    test('🔴 нижние острова и значки — отскок 0,39 (владелец 04.12.2026)', () {
      expect(Springs.island.bounce, 0.39);
      expect(Springs.island.response, Springs.glassMorph.response);
      expect(kMarmaladeBounce, closeTo(0.39 * 1.35, 1e-12));
      final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
      expect('Springs.island.'.allMatches(chat).length, 6,
          reason: 'поле вниз и две панели выделения внизу чата');
      final chats = File('lib/ui/chats_screen.dart').readAsStringSync();
      expect(chats, contains('c.springTo(target, Springs.island);'));
    });

    test('компьютер: движение v2 не действует', () {
      for (final p in [
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
      ]) {
        debugDefaultTargetPlatformOverride = p;
        expect(motionV2Active, isFalse, reason: '$p');
      }
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(motionV2Active, kMotionV2 && kTelegramMotion);
    });
  });

  testWidgets('SpringValue: новая цель подхватывает скорость — без скачка', (
    tester,
  ) async {
    late SpringValue v;
    await tester.pumpWidget(
      _Host(
        builder: (vsync) {
          v = SpringValue(vsync: vsync, spring: Springs.glassMorph);
          return const SizedBox();
        },
      ),
    );
    v.to(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final before = v.value;
    final speed = v.velocity;
    expect(speed, greaterThan(0));
    v.to(0); // передумал
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    // Продолжает по инерции вверх, а не прыгает вниз.
    expect(v.value, greaterThan(before));
    await tester.pump(const Duration(seconds: 2));
    expect(v.value, closeTo(0, 0.01));
    expect(v.isAnimating, isFalse);
    v.dispose();
  });

  group('GlyphSwap', () {
    Widget swap(bool b, {GlyphSwapStyle style = GlyphSwapStyle.replace}) =>
        _app(
          GlyphSwap(
            style: style,
            child: Icon(
              b ? Icons.close : Icons.arrow_back,
              key: ValueKey<bool>(b),
            ),
          ),
        );

    testWidgets('старый уходит, новый приходит, в покое — один значок', (
      tester,
    ) async {
      await tester.pumpWidget(swap(false));
      expect(find.byType(Icon), findsOneWidget);
      await tester.pumpWidget(swap(true));
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.byType(Icon), findsNWidgets(2));
      await tester.pumpAndSettle();
      expect(find.byType(Icon), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      // В покое — без слоёв прозрачности и матриц вокруг значка.
      expect(
        find.ancestor(
          of: find.byIcon(Icons.close),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('A → B → A быстро: A разворачивается, не пересоздаётся', (
      tester,
    ) async {
      await tester.pumpWidget(swap(false, style: GlyphSwapStyle.rotate));
      await tester.pumpWidget(swap(true, style: GlyphSwapStyle.rotate));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.pumpWidget(swap(false, style: GlyphSwapStyle.rotate));
      await tester.pump(const Duration(milliseconds: 16));
      // Не три значка — два: прежний A вернулся.
      expect(find.byType(Icon), findsNWidgets(2));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('«Уменьшить движение» — замена сразу', (tester) async {
      Widget wrap(bool b) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: swap(b),
      );
      await tester.pumpWidget(wrap(false));
      await tester.pumpWidget(wrap(true));
      await tester.pump();
      expect(find.byType(Icon), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('компьютер — замена сразу', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await tester.pumpWidget(swap(false));
      await tester.pumpWidget(swap(true));
      await tester.pump();
      expect(find.byType(Icon), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  testWidgets('CapsulePulse: капсула раздувается и оседает, затем покой', (
    tester,
  ) async {
    Widget pulse(bool t) => _app(
      CapsulePulse(
        trigger: t,
        child: const SizedBox(width: 44, height: 44),
      ),
    );
    double scale() {
      final tr = tester.widget<Transform>(
        find.descendant(
          of: find.byType(CapsulePulse),
          matching: find.byType(Transform),
        ),
      );
      return tr.transform.getMaxScaleOnAxis();
    }

    await tester.pumpWidget(pulse(false));
    expect(scale(), 1);
    await tester.pumpWidget(pulse(true));
    var peak = 1.0;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      peak = math.max(peak, scale());
    }
    // Telegram `ScalePulse`: пик ×1,2 (44 pt → ≈ 53 pt) плюс отскок подъёма.
    expect(peak, greaterThan(1.12));
    expect(peak, lessThanOrEqualTo(1.3));
    await tester.pumpAndSettle();
    expect(scale(), closeTo(1, 0.001));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('SelectionCheck: «кивок» 0,9 → 1,1 → 1,0 и покой', (
    tester,
  ) async {
    Widget check(bool s) => _app(
      SelectionCheck(selected: s, fill: Colors.green, border: Colors.grey),
    );
    await tester.pumpWidget(check(false));
    await tester.pumpWidget(check(true));
    final scales = <double>[];
    for (var i = 0; i < 22; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      scales.add(
        tester
            .widget<ScaleTransition>(find.byType(ScaleTransition))
            .scale
            .value,
      );
    }
    expect(scales.reduce(math.min), lessThan(0.95));
    expect(scales.reduce(math.max), greaterThan(1.05));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ScaleTransition>(find.byType(ScaleTransition)).scale.value,
      1,
    );
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  group('GlassTouch — нажатие на стекло (TouchEffect Telegram)', () {
    test('цель: рост на 20 pt по длинной стороне, растяжение за пальцем', () {
      final (sx, sy, dx, dy) = glassTouchTarget(
        size: const Size(44, 44),
        tracking: true,
      );
      expect(sx, closeTo(1 + 20 / 44, 1e-9));
      expect(sy, sx);
      expect(dx, 0);
      expect(dy, 0);
      final (wx, wy, _, _) = glassTouchTarget(
        size: const Size(200, 48),
        tracking: true,
      );
      expect(wx, closeTo(1.1, 1e-9));
      expect(wy, wx);
      // Палец ведут вправо: по X длиннее, по Y уже, сдвиг ≤ 24 pt.
      final (rx, ry, ox, oy) = glassTouchTarget(
        size: const Size(44, 44),
        tracking: true,
        stretch: const Offset(60, 0),
      );
      expect(rx, greaterThan(1 + 20 / 44));
      expect(ry, lessThan(1 + 20 / 44));
      expect(ox, greaterThan(0));
      expect(ox, lessThan(24));
      expect(oy, 0);
      expect(
        glassTouchTarget(size: const Size(44, 44), tracking: false),
        (1.0, 1.0, 0.0, 0.0),
      );
    });

    double scaleOf(WidgetTester t) {
      final tr = t.widget<Transform>(
        find
            .descendant(
              of: find.byType(GlassTouch),
              matching: find.byType(Transform),
            )
            .first,
      );
      // Масштаб по X (getMaxScaleOnAxis видит и ось Z = 1).
      return tr.transform.entry(0, 0);
    }

    testWidgets('кнопка на острове: остров растёт, «желе», покой', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      var taps = 0;
      await tester.pumpWidget(
        _app(
          GlassTouch(
            listen: false,
            child: SizedBox(
              width: 44,
              height: 44,
              child: PressFeedback(
                child: GestureDetector(
                  onTap: () => taps++,
                  child: const ColoredBox(color: Color(0xFF00FF00)),
                ),
              ),
            ),
          ),
        ),
      );
      expect(scaleOf(tester), 1);
      final g = await tester.startGesture(tester.getCenter(find.byType(GlassTouch)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      if (kMotionV2 && kTelegramMotion) {
        expect(scaleOf(tester), closeTo(1 + 20 / 44, 0.02));
        // Сама кнопка не сжалась: прежний PressFeedback не работает.
        final pf = tester.widget<Opacity>(
          find.descendant(
            of: find.byType(PressFeedback),
            matching: find.byType(Opacity),
          ),
        );
        expect(pf.opacity, 1);
      }
      await g.up();
      var low = 9.0;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        low = math.min(low, scaleOf(tester));
      }
      if (kMotionV2 && kTelegramMotion) {
        // «Желе» (ζ ≈ 0,36): проскакивает размер вниз и возвращается.
        expect(low, lessThan(0.97));
      }
      await tester.pumpAndSettle();
      expect(scaleOf(tester), closeTo(1, 0.001));
      expect(taps, 1);
      expect(tester.binding.hasScheduledFrame, isFalse);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('🔴 нажатие не пересоздаёт кнопку (форма дерева та же)', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final key = GlobalKey<_ProbeState>();
      await tester.pumpWidget(
        _app(GlassTouch(child: _Probe(key: key))),
      );
      final before = key.currentState;
      final g = await tester.startGesture(tester.getCenter(find.byType(_Probe)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(key.currentState, same(before));
      await g.up();
      await tester.pumpAndSettle();
      expect(key.currentState, same(before));
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('компьютер — прежний отклик (fallback)', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await tester.pumpWidget(
        _app(
          GlassTouch(
            fallback: (c) => KeyedSubtree(key: const ValueKey('old'), child: c),
            child: const SizedBox(width: 44, height: 44),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('old')), findsOneWidget);
      expect(find.byType(GlassTouchScope), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  testWidgets('GlassMatch: вне v2 — ровно прежняя прозрачность', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(
      _app(
        const GlassMatch(
          progress: 0.4,
          opacity: 0.5,
          child: SizedBox(width: 10, height: 10),
        ),
      ),
    );
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, closeTo(0.2, 1e-9));
    expect(find.byType(ImageFiltered), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  test('пружина как кривая: 0 → 1, перелёт сохраняется', () {
    final c = Springs.glassMorph.curve;
    expect(c.transform(0), 0);
    expect(c.transform(1), 1);
    var peak = 0.0;
    for (var i = 0; i <= 200; i++) {
      peak = math.max(peak, c.transform(i / 200));
    }
    expect(peak, greaterThan(1.01)); // отскок стекла 0,25
    expect(Springs.glassMorph.settle.inMilliseconds, inInclusiveRange(400, 700));
  });

  test('меню сообщения: телефон быстрее, компьютер — прежние 820/300', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(
      reactionMenuOpenDuration().inMilliseconds,
      kMotionV2 && kTelegramMotion ? 492 : 820,
    );
    expect(
      reactionMenuCloseDuration().inMilliseconds,
      kMotionV2 && kTelegramMotion ? 220 : 300,
    );
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(reactionMenuOpenDuration().inMilliseconds, 820);
    expect(reactionMenuCloseDuration().inMilliseconds, 300);
  });

  testWidgets('снимок фона меню: не падает, освобождается', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      _app(
        RepaintBoundary(
          child: Builder(
            builder: (c) {
              ctx = c;
              return const ColoredBox(
                color: Colors.blue,
                child: SizedBox(width: 200, height: 200),
              );
            },
          ),
        ),
      ),
    );
    final snap = ReactionMenuSnapshot.capture(ctx);
    // В тестовой среде снимок может не получиться — тогда null, и меню
    // размывает фон по-старому. Главное — без исключений.
    if (snap != null) {
      expect(snap.rect.width, greaterThan(0));
      expect(snap.screen, tester.view.physicalSize / tester.view.devicePixelRatio);
      snap.dispose();
      snap.dispose(); // повторно — без ошибки
    }
  });

  testWidgets('LiquidPressable на iPhone: отпускание — «желе» за 1,0', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(
      _app(
        LiquidPressable(
          onTap: () {},
          child: const SizedBox(width: 44, height: 44),
        ),
      ),
    );
    double scale() => tester
        .widget<ScaleTransition>(find.byType(ScaleTransition))
        .scale
        .value;
    final g = await tester.startGesture(
      tester.getCenter(find.byType(LiquidPressable)),
    );
    // Нажатие приходит после kPressTimeout (100 мс), затем 90 мс вдавливания.
    await tester.pump(const Duration(milliseconds: 110));
    await tester.pump(const Duration(milliseconds: 120));
    expect(scale(), closeTo(0.86, 0.01));
    await g.up();
    var peak = 0.0;
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      peak = math.max(peak, scale());
    }
    if (kMotionV2 && kTelegramMotion) {
      expect(peak, greaterThan(1.01));
      expect(peak, lessThan(1.06));
    }
    await tester.pumpAndSettle();
    expect(scale(), closeTo(1, 0.001));
    debugDefaultTargetPlatformOverride = null;
  });

  test('🔴 сторож: кривые и пружины мимо словаря движения не растут', () {
    // Числа на 02.12.2026. Новое движение берёт `Springs`/`Motion`; если
    // счётчик вырос — перенесите кривую в lib/ui/motion/motion.dart.
    const maxCubic = 134;
    const maxSpring = 7;
    var cubic = 0;
    var spring = 0;
    final re = RegExp(r'\bCubic\(');
    final sp = RegExp(r'\bSpringDescription\(');
    for (final f in Directory('lib/ui').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.contains('/desktop/') || f.path.contains('/motion/')) {
        continue;
      }
      final text = f.readAsStringSync();
      cubic += re.allMatches(text).length;
      spring += sp.allMatches(text).length;
    }
    expect(cubic, lessThanOrEqualTo(maxCubic), reason: 'Cubic( в lib/ui');
    expect(spring, lessThanOrEqualTo(maxSpring), reason: 'SpringDescription(');
  });
}

class _Probe extends StatefulWidget {
  const _Probe({super.key});
  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) =>
      const SizedBox(width: 44, height: 44, child: ColoredBox(color: Color(0xFF0000FF)));
}
