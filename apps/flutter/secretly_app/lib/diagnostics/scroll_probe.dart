// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Замер плавности ленты (03.12.2026, владелец: «на айфоне чат листается
/// заметно хуже, чем в Telegram или на Android»).
///
/// Только сборка с `--dart-define=SECRETLY_SCROLL_PROBE=true` (вместе с
/// `SECRETLY_FRAME_STATS=true` — пишет в тот же `Documents/frame_stats.log`).
/// В обычных сборках кода нет: константа времени сборки.
///
/// 1. Первый открытый чат после запуска через 5 с сам листается настоящими
///    касаниями (события пальца через [GestureBinding]) — медленное
///    протягивание, броски средний/сильный/назад, два круга. Те же жесты на
///    iPhone и Android — сравнимо.
/// 2. Потом — только запись: человек листает сам, сводка раз в 5 с.
///
/// По каждому участку: кадры и пропуски кадров, сборка/растр, задержка кадра
/// до экрана (начало кадра → конец растра) и её скачки, неровность хода
/// ленты (скорость между соседними кадрами скачет при ровных 60 к/с — это и
/// есть «мелкое подтормаживание» без пропусков).
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FramePhase, FrameTiming, PlatformDispatcher;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../ui/motion/frame_stats.dart';

const bool kScrollProbe = bool.fromEnvironment('SECRETLY_SCROLL_PROBE');

class _Sample {
  _Sample(
    this.frameTimeUs,
    this.pixels,
    this.dragging,
    this.scrolling,
    this.minExtent,
    this.maxExtent,
  );
  final int frameTimeUs;
  final double pixels;
  final bool dragging;

  /// Лента «в жесте»: палец или бросок (`isScrollingNotifier`). Сдвиг без
  /// жеста — это поправка раскладки: строка выше/ниже поменяла высоту.
  final bool scrolling;
  final double minExtent;
  final double maxExtent;
}

abstract final class ScrollProbe {
  static ScrollController? _controller;
  static bool _callbacksInstalled = false;
  static bool _autoDone = false;
  static String _phase = 'manual';
  static DateTime _phaseStart = DateTime.now();
  static final List<_Sample> _samples = <_Sample>[];
  static final List<FrameTiming> _timings = <FrameTiming>[];
  static double? _lastPixels;
  static bool _pointerDown = false;
  static Timer? _manualTimer;

  static void attach(ScrollController controller) {
    if (!kScrollProbe) return;
    _controller = controller;
    if (!_callbacksInstalled) {
      _callbacksInstalled = true;
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
      SchedulerBinding.instance.addPersistentFrameCallback(_onFrame);
      GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    }
    _manualTimer?.cancel();
    _manualTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_phase == 'manual') _flush(minMoving: 20);
    });
    if (!_autoDone) {
      _autoDone = true;
      unawaited(_runSequence(controller));
    }
  }

  static void detach(ScrollController controller) {
    if (!kScrollProbe || _controller != controller) return;
    _flush(minMoving: 20);
    _controller = null;
    _manualTimer?.cancel();
    _manualTimer = null;
  }

  static void _onPointer(PointerEvent e) {
    if (e is PointerDownEvent) _pointerDown = true;
    if (e is PointerUpEvent || e is PointerCancelEvent) _pointerDown = false;
  }

  static void _onFrame(Duration _) {
    final c = _controller;
    if (c == null || !c.hasClients || c.positions.length != 1) return;
    final pos = c.position;
    final px = pos.pixels;
    final ts = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    _Sample sample() => _Sample(
      ts.inMicroseconds,
      px,
      _pointerDown,
      pos.isScrollingNotifier.value,
      pos.hasContentDimensions ? pos.minScrollExtent : 0,
      pos.hasContentDimensions ? pos.maxScrollExtent : 0,
    );
    if (_lastPixels != null && (px - _lastPixels!).abs() > 0.01) {
      _samples.add(sample());
    } else if (_samples.isNotEmpty &&
        _samples.last.frameTimeUs != ts.inMicroseconds) {
      // Стоим — отметка, чтобы не считать паузу одним огромным шагом.
      _samples.add(sample());
    } else if (_samples.isEmpty) {
      _samples.add(sample());
    }
    _lastPixels = px;
  }

  static void _onTimings(List<FrameTiming> t) {
    if (_controller == null) return;
    _timings.addAll(t);
  }

  static void _setPhase(String phase) {
    _flush(minMoving: 0);
    _phase = phase;
    _phaseStart = DateTime.now();
  }

  /// Частота экрана по медиане промежутков между кадрами (60/120 и т. п.).
  static double _refreshHz(List<FrameTiming> frames) {
    final gaps = <int>[];
    for (var i = 1; i < frames.length; i++) {
      final g =
          frames[i].timestampInMicroseconds(FramePhase.vsyncStart) -
          frames[i - 1].timestampInMicroseconds(FramePhase.vsyncStart);
      if (g > 0 && g < 40000) gaps.add(g);
    }
    if (gaps.length < 10) return 60;
    gaps.sort();
    final hz = 1e6 / gaps[gaps.length ~/ 2];
    return const [60.0, 90.0, 120.0].reduce(
      (a, b) => (a - hz).abs() <= (b - hz).abs() ? a : b,
    );
  }

  static String _ms(num us) => (us / 1000).toStringAsFixed(1);

  static int _pct(List<int> xs, double p) =>
      xs.isEmpty ? 0 : xs[((xs.length - 1) * p).round()];

  /// Сводка участка: одна строка `MARK probe …` в журнал кадров.
  static void _flush({required int minMoving}) {
    final samples = List<_Sample>.of(_samples);
    final timings = List<FrameTiming>.of(_timings);
    _samples.clear();
    _timings.clear();
    var moving = 0;
    for (var i = 1; i < samples.length; i++) {
      if ((samples[i].pixels - samples[i - 1].pixels).abs() > 0.01) moving++;
    }
    if (moving < math.max(minMoving, 1)) return;
    if (timings.isEmpty) {
      FrameStats.mark('probe phase=$_phase moving=$moving (без замеров кадров)');
      return;
    }

    final hz = _refreshHz(timings);
    final budgetUs = 1e6 / hz;

    // Пропуски: промежутки между началами соседних кадров (внутри движения;
    // паузы дольше 200 мс — покой, не считаем).
    var missed = 0;
    for (var i = 1; i < timings.length; i++) {
      final gap =
          timings[i].timestampInMicroseconds(FramePhase.vsyncStart) -
          timings[i - 1].timestampInMicroseconds(FramePhase.vsyncStart);
      if (gap <= 0 || gap > 200000) continue;
      missed += math.max(0, (gap / budgetUs).round() - 1);
    }

    final build = timings.map((f) => f.buildDuration.inMicroseconds).toList()
      ..sort();
    final raster = timings.map((f) => f.rasterDuration.inMicroseconds).toList()
      ..sort();
    // Тяжёлые кадры поштучно: сборка/растр в мс, не больше 10.
    final heavy = <String>[];
    for (final f in timings) {
      final b = f.buildDuration.inMicroseconds;
      final r = f.rasterDuration.inMicroseconds;
      if ((b > budgetUs || r > budgetUs) && heavy.length < 10) {
        heavy.add('${_ms(b)}/${_ms(r)}');
      }
    }

    // Сдвиги без жеста (поправки раскладки) и смены высоты содержимого.
    var idleMoves = 0;
    var idlePx = 0.0;
    var extentChanges = 0;
    for (var i = 1; i < samples.length; i++) {
      final a = samples[i - 1];
      final b = samples[i];
      final dp = (b.pixels - a.pixels).abs();
      if (b.minExtent != a.minExtent || b.maxExtent != a.maxExtent) {
        extentChanges++;
      }
      if (dp > 0.5 && !b.scrolling && !b.dragging) {
        idleMoves++;
        idlePx += dp;
      }
    }

    // Неровность хода: скорость ленты (px/мс) в соседних кадрах. Шаг считается
    // рывком, если отличается от среднего соседей больше чем на 25 % и
    // больше чем на 1 px за кадр.
    var irregular = 0;
    var judged = 0;
    var irregularDrag = 0;
    var judgedDrag = 0;
    final unevenDetail = <String>[];
    final v = <double>[];
    final d = <double>[];
    final dragFlags = <bool>[];
    final extentFlags = <bool>[];
    for (var i = 1; i < samples.length; i++) {
      final dt = (samples[i].frameTimeUs - samples[i - 1].frameTimeUs) / 1000;
      final dp = samples[i].pixels - samples[i - 1].pixels;
      if (dt <= 0 || dt > 100) {
        v.add(double.nan);
      } else {
        v.add(dp / dt);
      }
      d.add(dp);
      dragFlags.add(samples[i].dragging);
      extentFlags.add(
        samples[i].minExtent != samples[i - 1].minExtent ||
            samples[i].maxExtent != samples[i - 1].maxExtent,
      );
    }
    for (var i = 1; i + 1 < v.length; i++) {
      if (v[i].isNaN || v[i - 1].isNaN || v[i + 1].isNaN) continue;
      if (d[i].abs() < 1) continue;
      final mid = (v[i - 1] + v[i + 1]) / 2;
      final err = (v[i] - mid).abs();
      final bad = err > 0.25 * v[i].abs() && err * budgetUs / 1000 > 1;
      if (bad && unevenDetail.length < 12) {
        // шаг px / ожидаемый px; «e» — в этом кадре менялась высота ленты.
        final dt = budgetUs / 1000;
        unevenDetail.add(
          '${dragFlags[i] ? 'd' : 'f'}${d[i].toStringAsFixed(1)}/'
          '${(mid * dt).toStringAsFixed(1)}${extentFlags[i] ? 'e' : ''}',
        );
      }
      if (dragFlags[i]) {
        judgedDrag++;
        if (bad) irregularDrag++;
      } else {
        judged++;
        if (bad) irregular++;
      }
    }

    final secs = DateTime.now().difference(_phaseStart).inMilliseconds / 1000;
    FrameStats.mark(
      'probe phase=$_phase t=${secs.toStringAsFixed(1)}s hz=${hz.round()} '
      'frames=${timings.length} missed=$missed moving=$moving | '
      'build p50=${_ms(_pct(build, .5))} p90=${_ms(_pct(build, .9))} '
      'p99=${_ms(_pct(build, .99))} max=${_ms(build.last)} '
      'over=${build.where((x) => x > budgetUs).length} | '
      'raster p50=${_ms(_pct(raster, .5))} p90=${_ms(_pct(raster, .9))} '
      'p99=${_ms(_pct(raster, .99))} max=${_ms(raster.last)} '
      'over=${raster.where((x) => x > budgetUs).length} | '
      'heavy=[${heavy.join(' ')}] | '
      'idle_moves=$idleMoves idle_px=${idlePx.toStringAsFixed(0)} '
      'extent_changes=$extentChanges | '
      'uneven fling=$irregular/$judged drag=$irregularDrag/$judgedDrag '
      '[${unevenDetail.join(' ')}]',
    );
  }

  // ---------------------------------------------------------------- жесты

  static int _pointerId = 9000;

  static Future<void> _gesture({
    required double x,
    required double fromY,
    required double toY,
    required Duration duration,
    Duration holdAtEnd = Duration.zero,
  }) async {
    final view = PlatformDispatcher.instance.implicitView;
    if (view == null) return;
    final id = ++_pointerId;
    final sw = Stopwatch()..start();
    Duration ts() => Duration(microseconds: sw.elapsedMicroseconds);
    var pos = Offset(x, fromY);
    final binding = GestureBinding.instance;
    binding.handlePointerEvent(
      PointerDownEvent(
        timeStamp: ts(),
        pointer: id,
        position: pos,
        kind: PointerDeviceKind.touch,
        viewId: view.viewId,
      ),
    );
    const step = Duration(milliseconds: 8);
    final steps = math.max(1, duration.inMicroseconds ~/ step.inMicroseconds);
    for (var i = 1; i <= steps; i++) {
      await Future<void>.delayed(step);
      // Плавный разгон и ровный ход, как у пальца.
      final t = i / steps;
      final eased = t < 0.2 ? (t / 0.2) * (t / 0.2) * 0.1 : 0.1 + (t - 0.2) / 0.8 * 0.9;
      final next = Offset(x, fromY + (toY - fromY) * eased);
      binding.handlePointerEvent(
        PointerMoveEvent(
          timeStamp: ts(),
          pointer: id,
          position: next,
          delta: next - pos,
          kind: PointerDeviceKind.touch,
          viewId: view.viewId,
        ),
      );
      pos = next;
    }
    if (holdAtEnd > Duration.zero) {
      // Палец остановился — бросок не нужен.
      final holdSteps = holdAtEnd.inMicroseconds ~/ step.inMicroseconds;
      for (var i = 0; i < holdSteps; i++) {
        await Future<void>.delayed(step);
        binding.handlePointerEvent(
          PointerMoveEvent(
            timeStamp: ts(),
            pointer: id,
            position: pos,
            kind: PointerDeviceKind.touch,
            viewId: view.viewId,
          ),
        );
      }
    }
    binding.handlePointerEvent(
      PointerUpEvent(
        timeStamp: ts(),
        pointer: id,
        position: pos,
        kind: PointerDeviceKind.touch,
        viewId: view.viewId,
      ),
    );
  }

  static Future<void> _runSequence(ScrollController c) async {
    await Future<void>.delayed(const Duration(seconds: 5));
    final view = PlatformDispatcher.instance.implicitView;
    if (view == null || _controller != c) return;
    final size = view.physicalSize / view.devicePixelRatio;
    final x = size.width / 2;
    final top = size.height * 0.28;
    final bottom = size.height * 0.70;
    Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

    FrameStats.mark('probe start w=${size.width.round()} h=${size.height.round()}');
    for (var round = 1; round <= 2; round++) {
      if (_controller != c) return;
      _setPhase('r$round.rest');
      await wait(2000);
      // Палец вниз по экрану — в перевёрнутой ленте это к давним сообщениям.
      _setPhase('r$round.drag_slow');
      await _gesture(
        x: x,
        fromY: top,
        toY: bottom,
        duration: const Duration(milliseconds: 900),
        holdAtEnd: const Duration(milliseconds: 150),
      );
      await wait(800);
      _setPhase('r$round.fling_med');
      await _gesture(
        x: x,
        fromY: top,
        toY: top + (bottom - top) * 0.6,
        duration: const Duration(milliseconds: 140),
      );
      await wait(3000);
      _setPhase('r$round.fling_fast');
      await _gesture(
        x: x,
        fromY: top,
        toY: bottom,
        duration: const Duration(milliseconds: 110),
      );
      await wait(4000);
      _setPhase('r$round.fling_back');
      await _gesture(
        x: x,
        fromY: bottom,
        toY: top,
        duration: const Duration(milliseconds: 120),
      );
      await wait(4000);
    }
    _setPhase('manual');
    FrameStats.mark('probe auto done');
  }
}
