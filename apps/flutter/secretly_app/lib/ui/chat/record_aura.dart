// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Аура записи: две живые «капли» вокруг круга, как у Telegram
/// (`VoiceBlobView`: средняя и большая капля, 8 точек, плавные края,
/// медленное вращение). Движение v2, docs/TZ_MOTION_TELEGRAM_2026-12.md, § 10.
///
/// * Громкость растягивается на полный размах ([recordAuraEnergy]):
///   тишина — капли едва дышат, речь — заметно расходятся волнами.
/// * Нарастание быстрое (60 мс), спад плавный (300 мс) — как у живого
///   голоса, без дрожи.
/// * Чем громче, тем быстрее капли меняют форму и чуть светлее и теплее
///   оттенок ([recordAuraTint]) — сдержанно, без радуги.
/// * «Уменьшить движение»: форма не колышется и не вращается, только
///   спокойно растёт с громкостью.
///
/// Рисует один [CustomPainter] без перестроек виджетов; кадры идут, только
/// пока запись видна.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart';

/// Уровень микрофона 0…1 (dBFS −45…0, речь ≈ 0,45–0,8) → энергия волн 0…1.
double recordAuraEnergy(double level) {
  final v = ((level - 0.24) / 0.56).clamp(0.0, 1.0).toDouble();
  // Мягкое начало: шорох комнаты не раскачивает капли.
  return v * v * (3 - 2 * v);
}

/// Оттенок от громкости: тише — цвет кнопки, громче — на шаг светлее и
/// теплее (сдвиг тона до 14°).
Color recordAuraTint(Color base, double energy) {
  final hsl = HSLColor.fromColor(base);
  final e = energy.clamp(0.0, 1.0);
  return hsl
      .withHue((hsl.hue - 14 * e) % 360)
      .withLightness((hsl.lightness + 0.08 * e).clamp(0.0, 1.0))
      .withSaturation((hsl.saturation + 0.06 * e).clamp(0.0, 1.0))
      .toColor();
}

/// Одна капля: [points] точек на окружности, у каждой радиус колышется
/// суммой двух синусов со своей фазой и частотой; вся капля медленно
/// вращается. Края — кубические кривые по касательным (как у Telegram).
class RecordBlob {
  RecordBlob({required int seed, this.points = 8, this.spin = 1})
    : _phaseA = List<double>.generate(points, (_) => 0),
      _phaseB = List<double>.generate(points, (_) => 0),
      _freqA = List<double>.generate(points, (_) => 0),
      _freqB = List<double>.generate(points, (_) => 0) {
    final r = math.Random(seed);
    for (var i = 0; i < points; i++) {
      _phaseA[i] = r.nextDouble() * math.pi * 2;
      _phaseB[i] = r.nextDouble() * math.pi * 2;
      _freqA[i] = 0.9 + r.nextDouble() * 0.9;
      _freqB[i] = 1.7 + r.nextDouble() * 1.3;
    }
    _rotation = r.nextDouble() * math.pi * 2;
  }

  final int points;

  /// Направление и сила вращения (−1…1).
  final double spin;
  final List<double> _phaseA;
  final List<double> _phaseB;
  final List<double> _freqA;
  final List<double> _freqB;
  double _t = 0;
  double _rotation = 0;

  /// Сдвинуть время капли: [speed] — темп колыхания, [turn] — рад/с.
  void advance(double dt, {required double speed, required double turn}) {
    _t += dt * speed;
    _rotation += dt * turn * spin;
  }

  /// Замкнутый контур капли радиуса [radius] с колыханием [wobble]
  /// (доля радиуса).
  Path path(Offset center, double radius, double wobble) {
    final n = points;
    final xs = List<double>.filled(n, 0);
    final ys = List<double>.filled(n, 0);
    final rs = List<double>.filled(n, 0);
    final angles = List<double>.filled(n, 0);
    for (var i = 0; i < n; i++) {
      final a = _rotation + i * 2 * math.pi / n;
      final w =
          0.62 * math.sin(_phaseA[i] + _freqA[i] * _t) +
          0.38 * math.sin(_phaseB[i] + _freqB[i] * _t);
      final r = radius * (1 + wobble * w);
      angles[i] = a;
      rs[i] = r;
      xs[i] = center.dx + r * math.cos(a);
      ys[i] = center.dy + r * math.sin(a);
    }
    // Длина касательной для гладкой окружности из n кубических дуг.
    final k = 4 / 3 * math.tan(math.pi / (2 * n));
    final p = Path()..moveTo(xs[0], ys[0]);
    for (var i = 0; i < n; i++) {
      final j = (i + 1) % n;
      final l0 = rs[i] * k;
      final l1 = rs[j] * k;
      p.cubicTo(
        xs[i] - math.sin(angles[i]) * l0,
        ys[i] + math.cos(angles[i]) * l0,
        xs[j] + math.sin(angles[j]) * l1,
        ys[j] - math.cos(angles[j]) * l1,
        xs[j],
        ys[j],
      );
    }
    return p..close();
  }
}

/// Состояние ауры на кадр: энергия с быстрым нарастанием и плавным спадом,
/// цвет, две капли. Двигается методом [tick].
class RecordAura {
  RecordAura({int seed = 7})
    : medium = RecordBlob(seed: seed, spin: 1),
      big = RecordBlob(seed: seed * 31 + 3, spin: -0.7);

  final RecordBlob medium;
  final RecordBlob big;

  /// Сглаженная энергия 0…1.
  double energy = 0;

  /// Медленная огибающая: капли «помнят» громкую фразу ещё мгновение.
  double swell = 0;

  /// Время с начала, для дыхания в тишине.
  double time = 0;

  void tick(double dt, double target, {required bool still}) {
    dt = dt.clamp(0.0, 0.05);
    time += dt;
    final up = target > energy;
    energy += (target - energy) * (1 - math.exp(-dt / (up ? 0.06 : 0.30)));
    swell += (energy - swell) * (1 - math.exp(-dt / 0.45));
    if (still) return;
    final speed = 0.55 + 2.6 * energy;
    medium.advance(dt, speed: speed, turn: 0.22 + 0.9 * energy);
    big.advance(dt, speed: speed * 0.8, turn: 0.16 + 0.7 * energy);
  }

  /// Нарисовать обе капли вокруг [center]; [radius] — радиус круга,
  /// [presence] 0…1 — появление и уход, [still] — без колыхания.
  void paint(
    Canvas canvas,
    Offset center,
    double radius,
    Color color, {
    double presence = 1,
    bool still = false,
  }) {
    if (presence <= 0) return;
    final e = energy;
    final breath = still ? 0.0 : 0.012 * math.sin(time * 2.1);
    final s = 0.55 + 0.45 * presence;
    final bigR = radius * (1.16 + 0.62 * e + 0.06 * swell + breath) * s;
    final midR = radius * (1.07 + 0.30 * e + breath * 0.6) * s;
    final bigWobble = still ? 0.0 : 0.05 + 0.10 * e;
    final midWobble = still ? 0.0 : 0.035 + 0.07 * e;
    final paint = Paint()..isAntiAlias = true;
    paint.color = color.withValues(
      alpha: (0.13 + 0.07 * e) * presence.clamp(0.0, 1.0),
    );
    canvas.drawPath(big.path(center, bigR, bigWobble), paint);
    paint.color = color.withValues(
      alpha: (0.24 + 0.08 * e) * presence.clamp(0.0, 1.0),
    );
    canvas.drawPath(medium.path(center, midR, midWobble), paint);
  }
}

/// Аура вокруг кнопки записи (квадратики): ставится в Stack по центру
/// [center], сама тикает, пока стоит на экране. С [level] — слушает
/// микрофон; без него — спокойно дышит (у камеры уровня звука нет).
class RecordAuraView extends StatefulWidget {
  const RecordAuraView({
    super.key,
    required this.center,
    required this.radius,
    required this.color,
    this.level,
    this.presence = 1,
  });

  final Offset center;
  final double radius;
  final Color color;
  final ValueListenable<double>? level;
  final double presence;

  @override
  State<RecordAuraView> createState() => _RecordAuraViewState();
}

class _RecordAuraViewState extends State<RecordAuraView>
    with SingleTickerProviderStateMixin {
  final RecordAura _aura = RecordAura(seed: 11);
  final _AuraFrame _frame = _AuraFrame();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Color? _color;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final level = widget.level;
    final target = level != null
        ? recordAuraEnergy(level.value)
        : 0.16 + 0.12 * (0.5 + 0.5 * math.sin(_aura.time * 1.7));
    _aura.tick(dt, target, still: _still);
    final c = _color;
    _color = c == null
        ? widget.color
        : Color.lerp(c, widget.color, 1 - math.exp(-dt.clamp(0.0, 0.05) / 0.09));
    _frame.ping();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RecordAuraPainter(this),
  );
}

class _AuraFrame extends ChangeNotifier {
  void ping() => notifyListeners();
}

class _RecordAuraPainter extends CustomPainter {
  _RecordAuraPainter(this.s) : super(repaint: s._frame);
  final _RecordAuraViewState s;

  @override
  void paint(Canvas canvas, Size size) {
    final w = s.widget;
    s._aura.paint(
      canvas,
      w.center,
      w.radius,
      recordAuraTint(s._color ?? w.color, s._aura.energy),
      presence: w.presence,
      still: s._still,
    );
  }

  @override
  bool shouldRepaint(_RecordAuraPainter old) => true;
}
