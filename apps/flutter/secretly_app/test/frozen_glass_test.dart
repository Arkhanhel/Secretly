// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// ТЗ PERF Э2 (04.12.2026): «застывшее стекло» островов шапки чата.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/perf1_flags.dart';
import 'package:secretly_app/entitlements/entitlement_signature.dart';
import 'package:secretly_app/perf/perf_switches.dart';
import 'package:secretly_app/ui/motion/frozen_glass.dart';

final GlobalKey _screen = GlobalKey();

/// Тело: полосатый фон (чтобы размытие было видно), внизу — «стикер»,
/// который перерисовывается каждый кадр, вверху — то, что можно поменять
/// под островом.
class _Harness extends StatefulWidget {
  const _Harness({
    required this.controller,
    this.freezable = true,
    this.ticker,
  });

  final FrozenGlassController controller;
  final bool freezable;
  final ValueNotifier<int>? ticker;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  Color top = const Color(0xFFE53935);

  void setTop(Color c) => setState(() => top = c);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: _screen,
      child: FrozenGlassScope(
        controller: widget.controller,
        child: BackdropGroup(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Stack(
              children: [
                Positioned.fill(
                  child: FrozenGlassBody(
                    controller: widget.controller,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(painter: _Stripes()),
                          ),
                        ),
                        Positioned(
                          left: 40,
                          top: 30,
                          width: 120,
                          height: 30,
                          child: RepaintBoundary(child: ColoredBox(color: top)),
                        ),
                        if (widget.ticker != null)
                          Positioned(
                            left: 20,
                            bottom: 20,
                            width: 40,
                            height: 40,
                            child: RepaintBoundary(
                              child: CustomPaint(
                                painter: _Tick(widget.ticker!),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  top: 20,
                  width: 200,
                  height: 44,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: FrozenGlassBackdrop(
                      filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                      grouped: true,
                      freezable: widget.freezable,
                      child: const ColoredBox(color: Color(0x14FFFFFF)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stripes extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    for (var x = 0.0; x < size.width; x += 16) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, 8, size.height),
        Paint()..color = const Color(0xFF1E88E5),
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 8, 0, 8, size.height),
        Paint()..color = const Color(0xFFFDD835),
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes oldDelegate) => false;
}

class _Tick extends CustomPainter {
  _Tick(this.n) : super(repaint: n);
  final ValueNotifier<int> n;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color(0xFF000000 | (n.value * 997 & 0xFFFFFF)),
    );
  }

  @override
  bool shouldRepaint(_Tick oldDelegate) => true;
}

Future<void> _frames(WidgetTester t, ValueNotifier<int> tick, int n) async {
  for (var i = 0; i < n; i++) {
    tick.value++;
    await t.pump(const Duration(milliseconds: 16));
  }
}

/// Дать снимку и размытию дойти (асинхронный toImage).
Future<void> _settleCapture(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 16));
  }
}

Future<Uint8List> _shot(WidgetTester t) async {
  late Uint8List out;
  await t.runAsync(() async {
    final b = _screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage();
    final bd = await img.toByteData();
    out = bd!.buffer.asUint8List();
    img.dispose();
  });
  return out;
}

void main() {
  testWidgets('стоит под островом — стекло застывает; перемена под ним — '
      'живое в том же кадре; перемена вдали — остаётся готовым', (t) async {
    await t.binding.setSurfaceSize(const Size(400, 400));
    final c = FrozenGlassController(enabled: true);
    final tick = ValueNotifier<int>(0);
    await t.pumpWidget(_Harness(controller: c, ticker: tick));
    await _frames(t, tick, 10);
    await _settleCapture(t);
    await _frames(t, tick, 3);
    expect(c.debugHasBaked, isTrue);
    expect(c.debugFrozen, isTrue, reason: 'тикает только внизу, остров вверху');

    // Перемена прямо под островом: решение — в том же кадре.
    t.state<_HarnessState>(find.byType(_Harness)).setTop(const Color(0xFF43A047));
    await t.pump(const Duration(milliseconds: 16));
    expect(c.debugFrozen, isFalse);
    expect(c.debugHasBaked, isFalse);

    // Снова тихо под островом — снова готовое.
    // Снимки не чаще раза в 0,7 с (настоящее время).
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 750)));
    await _frames(t, tick, 10);
    await _settleCapture(t);
    await _frames(t, tick, 3);
    expect(c.debugFrozen, isTrue);
    c.dispose();
    tick.dispose();
  });

  testWidgets('готовое размытие на вид как живое', (t) async {
    await t.binding.setSurfaceSize(const Size(400, 400));
    final live = FrozenGlassController(enabled: false);
    final tick = ValueNotifier<int>(0);
    await t.pumpWidget(_Harness(controller: live, ticker: tick));
    await _frames(t, tick, 2);
    final a = await _shot(t);

    final frozen = FrozenGlassController(enabled: true);
    await t.pumpWidget(_Harness(controller: frozen, ticker: tick));
    await _frames(t, tick, 10);
    await _settleCapture(t);
    tick.value = 0;
    await t.pump(const Duration(milliseconds: 16));
    // Тот же кадр «стикера», что на живом снимке.
    tick.value = 2;
    await t.pump(const Duration(milliseconds: 16));
    expect(frozen.debugFrozen, isTrue);
    final b = await _shot(t);

    // Сравнить пиксели острова (20..220 × 20..64), отступив от скругления.
    var maxDiff = 0;
    var sum = 0;
    var n = 0;
    for (var y = 26; y < 58; y++) {
      for (var x = 40; x < 200; x++) {
        final i = (y * 400 + x) * 4;
        for (var k = 0; k < 3; k++) {
          final d = (a[i + k] - b[i + k]).abs();
          if (d > maxDiff) maxDiff = d;
          sum += d;
          n++;
        }
      }
    }
    // Проверка, что сравниваем именно размытие: на острове соседние
    // полосы почти одного цвета, вне острова — резко разные.
    int px(Uint8List img, int x, int y) => img[(y * 400 + x) * 4 + 2];
    expect((px(a, 100, 40) - px(a, 108, 40)).abs(), lessThan(12));
    expect((px(a, 100, 200) - px(a, 108, 200)).abs(), greaterThan(100));
    final mean = sum / n;
    // ignore: avoid_print
    print('Э2: разница живое/готовое — средняя $mean, наибольшая $maxDiff');
    expect(mean, lessThan(3.0));
    expect(maxDiff, lessThan(24));
    live.dispose();
    frozen.dispose();
    tick.dispose();
  });

  testWidgets('светлая тема (freezable: false) — всегда живое', (t) async {
    await t.binding.setSurfaceSize(const Size(400, 400));
    final c = FrozenGlassController(enabled: true);
    final tick = ValueNotifier<int>(0);
    await t.pumpWidget(_Harness(controller: c, freezable: false, ticker: tick));
    await _frames(t, tick, 12);
    await _settleCapture(t);
    expect(c.debugFrozen, isFalse);
    expect(c.debugHasBaked, isFalse);
    c.dispose();
    tick.dispose();
  });

  test('доли perf1: без подписи — 0; формат подписи заморожен', () {
    final f = Perf1Flags.fromConfigResponse(<String, dynamic>{
      'perf1': {'frozen_glass_share': 100},
    }, verified: false);
    expect(f.shareOf(Perf1Feature.frozenGlass), 0);
    final ok = Perf1Flags.fromConfigResponse(<String, dynamic>{
      'perf1': {'frozen_glass_share': 100, 'sticker_frame_cache_share': 7},
    }, verified: true);
    expect(ok.enabledFor(Perf1Feature.frozenGlass, 'dev-1'), isTrue);
    expect(ok.enabledFor(Perf1Feature.frozenGlass, ''), isFalse);
    expect(
      perf1SigningMessage(sharesInOrder: [100, 7], issuedAtMs: 5),
      'secretly-perf1-v1|100|7|5',
    );
    expect(Perf1Feature.values.map((f) => f.key).toList(), [
      'frozen_glass_share',
      'sticker_frame_cache_share',
    ]);
  });

  test('🔴 сторож: шапка чата застывает только в тёмной теме', () {
    expect(kPerfFrozenGlass, isTrue);
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, contains('FrozenGlassBackdrop('));
    expect(chat, contains('freezable: isDark,'));
    expect(chat, contains('widget.controller.perfFrozenGlassOn'));
    expect(chat, contains('Theme.of(context).brightness == Brightness.dark'));
  });
}
