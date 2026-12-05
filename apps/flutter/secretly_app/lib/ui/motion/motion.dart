// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Единый словарь движения приложения (М1, docs/TZ_MOTION_TELEGRAM_PARITY_
/// 2026-11-20.md). Числа взяты из открытого кода Telegram:
///
/// * iPhone — одна фирменная кривая `(0.38, 0.70, 0.125, 1.0)` почти на всё
///   (`CAAnimationUtils.swift`), пружины без отскока (`UIKitUtils.m`).
/// * Android — `EASE_OUT_QUINT (0.23, 1, 0.32, 1)` основная,
///   `DEFAULT (0.25, 0.1, 0.25, 1)` для появлений, `EASE_OUT_BACK` там, где
///   Telegram даёт лёгкий перелёт (`CubicBezierInterpolator.java`).
///
/// Компьютер (macOS/Windows/Linux) получает ПРЕЖНЮЮ кривую места — у него
/// свой дизайн, и эта работа его не касается.
///
/// Всё — `const`: кривые подставляются и в `const`-конструкторы, ничего не
/// выделяется на кадр. Выбор платформы — `defaultTargetPlatform`, его
/// подменяют тесты (`TargetPlatformVariant`).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Выключатель всего «движения как в Telegram». `false` — каждая кривая
/// возвращает прежнюю (ту, что стояла в коде до 20.11.2026), пружины —
/// прежние числа. Откат одной строкой, без правок по местам.
const bool kTelegramMotion = true;

/// Кривая, выбранная по платформе. На iPhone и Android — кривые Telegram,
/// иначе (и при выключенном [kTelegramMotion]) — [other], прежняя кривая.
class MotionCurve extends Curve {
  const MotionCurve({
    required this.ios,
    required this.android,
    required this.other,
  });

  final Curve ios;
  final Curve android;
  final Curve other;

  Curve get _current {
    if (!kTelegramMotion) return other;
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.android:
        return android;
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return other;
    }
  }

  @override
  double transform(double t) => _current.transform(t);

  @override
  String toString() => 'MotionCurve($_current)';
}

/// Кривые Telegram без выбора платформы.
abstract final class TgCurves {
  /// Фирменная кривая iOS: быстрый старт, долгий мягкий докат.
  static const Cubic ios = Cubic(0.38, 0.70, 0.125, 1.0);

  /// `.slide` iOS — для сдвигов панелей.
  static const Cubic iosSlide = Cubic(0.33, 0.52, 0.25, 0.99);

  /// `EASE_OUT_QUINT` — основная кривая Android.
  static const Cubic androidQuint = Cubic(0.23, 1.0, 0.32, 1.0);

  /// `DEFAULT` Android — появления и прозрачность.
  static const Cubic androidDefault = Cubic(0.25, 0.1, 0.25, 1.0);

  /// `EASE_OUT_BACK` Android — лёгкий перелёт (≈ 10 %), не «резинка».
  static const Cubic androidBack = Cubic(0.34, 1.56, 0.64, 1.0);

  /// `EmphasizedDecelerate` — листы и окна на Android.
  static const Cubic emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1.0);

  /// Появление сообщения на Android (`ChatListItemAnimator`).
  static const Cubic androidMessage = Cubic(0.1992, 0.0106, 0.2792, 0.9103);
}

/// Кривые приложения. Имя говорит, ЧТО двигается, а не какая формула.
abstract final class Motion {
  /// Обычное движение: сдвиг, рост, смена размера, прокрутка к месту.
  /// Заменяет `Curves.easeOutCubic` / `Curves.easeOutQuart`.
  static const MotionCurve standard = MotionCurve(
    ios: TgCurves.ios,
    android: TgCurves.androidQuint,
    other: Curves.easeOutCubic,
  );

  /// То же для мест, где прежде стоял `Curves.easeOutQuart`.
  static const MotionCurve standardQuart = MotionCurve(
    ios: TgCurves.ios,
    android: TgCurves.androidQuint,
    other: Curves.easeOutQuart,
  );

  /// Мягкое появление/исчезание (прозрачность, цвет). Заменяет
  /// `Curves.easeOut`.
  static const MotionCurve fade = MotionCurve(
    ios: TgCurves.ios,
    android: TgCurves.androidDefault,
    other: Curves.easeOut,
  );

  /// «Выскакивание» с лёгким перелётом — меню, значки, выбранная плитка.
  /// Заменяет `Curves.easeOutBack`: на iPhone Telegram не перелетает, на
  /// Android — едва заметно.
  static const MotionCurve pop = MotionCurve(
    ios: TgCurves.ios,
    android: TgCurves.androidBack,
    other: Curves.easeOutBack,
  );

  /// Заменяет `Curves.elasticOut` («болтанку»): у Telegram её нет нигде.
  static const MotionCurve popElastic = MotionCurve(
    ios: TgCurves.ios,
    android: TgCurves.androidBack,
    other: Curves.elasticOut,
  );

  /// Нижние листы и окна (М6 доведёт до пружины).
  static const MotionCurve sheet = MotionCurve(
    ios: TgCurves.ios,
    android: TgCurves.emphasizedDecelerate,
    other: Curves.easeOutCubic,
  );
}

/// Пружины. У Telegram они НЕ отскакивают: соотношение демпфирования 1,0
/// (критическое) или больше. Значения `damping` посчитаны заранее
/// (`2·√(m·k)·ratio`), чтобы оставаться `const`.
abstract final class MotionSprings {
  /// iOS 26 Telegram: масса 1, жёсткость 555.027, демпфирование 47.118 —
  /// отклик ≈ 0,27 с, без отскока. Для небольших «доводок».
  static const SpringDescription standard = kTelegramMotion
      ? SpringDescription(mass: 1, stiffness: 555.027, damping: 47.118)
      : SpringDescription(mass: 1, stiffness: 350, damping: 25);

  /// Переход экрана по нажатию: отклик 0,3 с, ratio 1,0.
  static const SpringDescription navigation = SpringDescription(
    mass: 1,
    stiffness: 438.6,
    damping: 41.89,
  );

  /// Доводка после свайпа: ratio 0,85 — едва заметный «докат» со скоростью
  /// пальца (как в Telegram после свайпа назад).
  static const SpringDescription afterSwipe = SpringDescription(
    mass: 1,
    stiffness: 438.6,
    damping: 35.6,
  );

  /// Большие перемещения (мини-окно звонка к углу): мягче, но без отскока.
  static const SpringDescription large = kTelegramMotion
      ? SpringDescription(mass: 1, stiffness: 220, damping: 29.67)
      : SpringDescription(mass: 1, stiffness: 220, damping: 22);

  /// Плавающий пузырь звонка к краю экрана.
  static const SpringDescription bubble = kTelegramMotion
      ? SpringDescription(mass: 1, stiffness: 300, damping: 34.64)
      : SpringDescription(mass: 1, stiffness: 300, damping: 24);
}

/// Длительности Telegram. Сами по себе места их не меняют — новые и
/// переделанные анимации берут отсюда.
abstract final class MotionDurations {
  /// Нажатие iOS (сжатие).
  static const Duration press = Duration(milliseconds: 200);

  /// Короткая смена состояния (переключатели, подсветка).
  static const Duration quick = Duration(milliseconds: 200);

  /// Обычное движение элемента.
  static const Duration standard = Duration(milliseconds: 300);

  /// Перестройка списков и вкладок (Telegram iOS — 0,4 с).
  static const Duration list = Duration(milliseconds: 400);
}

// ── Движение v2: стекло пружинит, содержимое — нет (docs/TZ_MOTION_
// TELEGRAM_2026-12.md, раздел 3) ──────────────────────────────────────────

/// Выключатель движения v2 (токены стекла, замена значков, нажатие на
/// стекле, пружинные капсулы). `false` — каждое место ведёт себя как до
/// 02.12.2026. Откат одной строкой.
const bool kMotionV2 = true;

/// Движение v2 действует здесь и сейчас: выключатели включены и это
/// телефон (iPhone, Android). Компьютер — всегда прежнее движение.
bool get motionV2Active {
  if (!kMotionV2 || !kTelegramMotion) return false;
  return defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;
}

/// Пружина на «языке Apple»: отклик [response] (секунды, период колебания
/// без демпфирования) и отскок [bounce] (0 — без отскока, 0,25 — лёгкий,
/// как у стекла iOS 26). Так задаёт пружины SwiftUI и Telegram
/// (`Spring(duration:bounce:)`); пересчёт при массе 1:
/// `k = (2π/d)²`, `c = 4π(1 − b)/d`, `ζ = 1 − b`.
@immutable
class MotionSpring {
  const MotionSpring(this.response, this.bounce)
    : assert(response > 0),
      assert(bounce >= 0 && bounce < 1);

  final double response;
  final double bounce;

  /// Соотношение демпфирования ζ.
  double get dampingRatio => 1 - bounce;

  /// Пружина Flutter (масса 1).
  SpringDescription get description {
    final w = 2 * math.pi / response;
    return SpringDescription(
      mass: 1,
      stiffness: w * w,
      damping: 2 * dampingRatio * w,
    );
  }

  /// Сколько пружина идёт от 0 до 1 до покоя (огибающая < 0,1 %).
  Duration get settle {
    final w = 2 * math.pi / response;
    final z = dampingRatio;
    final seconds = z < 1 ? -math.log(0.001) / (z * w) : 9.2 / w;
    return Duration(microseconds: (seconds * 1e6).round());
  }

  /// Пружина как кривая на отрезке [settle] — для мест, где нужен `Curve`
  /// (`TweenAnimationBuilder`, `AnimatedFoo`). Перелёт сохраняется.
  Curve get curve => _SpringCurve(this);

  @override
  String toString() => 'MotionSpring(${response}s, bounce $bounce)';
}

class _SpringCurve extends Curve {
  _SpringCurve(this.spring)
    : _sim = SpringSimulation(spring.description, 0, 1, 0),
      _seconds = spring.settle.inMicroseconds / 1e6;

  final MotionSpring spring;
  final SpringSimulation _sim;
  final double _seconds;

  @override
  double transformInternal(double t) => _sim.x(t * _seconds);
}

/// Пружины v2. Имя говорит, ЧТО двигается. Числа — из открытого кода
/// Telegram (большая часть снята им с UIKit/SwiftUI iOS 26–27).
///
/// Потолок отскока для положения — [pop] (перелёт ≈ 6,5 %): больше читается
/// как «резинка». [glassPress] — исключение, им двигается только масштаб на
/// 1–4 %.
abstract final class Springs {
  /// Доводка содержимого: iOS 26, критическая (отклик 0,267 с).
  static const MotionSpring content = MotionSpring(0.2667, 0);

  /// Форма стеклянной капсулы, слияние и разделение: 0,416 с, отскок 0,25
  /// (`NavigationBarGlassAnimation.transition`), перелёт ≈ 2,8 %.
  static const MotionSpring glassMorph = MotionSpring(0.416, 0.25);

  /// Нижние острова главной и чата (форма, выделение, уход поля вниз):
  /// отклик стекла 0,416 с, отскок 0,39 — слово владельца 04.12.2026
  /// («чуть больше, чем сейчас»). Перелёт ≈ 9 % — выше общего потолка
  /// 6,5 % сознательно.
  static const MotionSpring island = MotionSpring(0.416, 0.39);

  /// Появление и уход капсулы (`materialize`): без отскока.
  static const MotionSpring glassMaterialize = MotionSpring(0.416, 0);

  /// «Пульс» капсулы при смене режима — вверх.
  static const MotionSpring pulseUp = MotionSpring(0.292, 0.5);

  /// «Пульс» — обратно (высота, через 0,113 с).
  static const MotionSpring pulseDown = MotionSpring(0.416, 0.416);

  /// «Пульс» — обратно по ширине (через 0,142 с).
  static const MotionSpring pulseDownWidth = MotionSpring(0.416, 0.5);

  /// Подъём капли/линзы под пальцем.
  static const MotionSpring lensLift = MotionSpring(0.25, 0);

  /// Опускание линзы.
  static const MotionSpring lensDrop = MotionSpring(0.4, 0);

  /// Отпускание кнопки на стекле — «желе» (нативное стекло iOS, ζ 0,375).
  /// Только для масштаба в пределах нескольких процентов.
  static const MotionSpring glassPress = MotionSpring(0.4, 0.625);

  /// Открытие контекстного меню (Telegram: масса 5, жёсткость 900,
  /// демпфирование 104 → ζ 0,775, отклик 0,468 с).
  static const MotionSpring menu = MotionSpring(0.468, 0.225);

  /// Раскрытие из ячейки (аватар → профиль).
  static const MotionSpring expand = MotionSpring(0.44, 0.28);

  /// Значки, бейджи, реакции: `animateSpring` Telegram (ζ 0,656) —
  /// верхний предел отскока.
  static const MotionSpring pop = MotionSpring(0.468, 0.344);

  /// Приход значка при замене (`GlyphSwap`): быстро, как 0,2 с у Telegram,
  /// с лёгким отскоком ≈ 4,6 %.
  static const MotionSpring glyph = MotionSpring(0.3, 0.3);
}

/// Человек просил меньше движения (системная настройка «Уменьшить
/// движение» / «Удалить анимации»).
bool motionReduced(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;
