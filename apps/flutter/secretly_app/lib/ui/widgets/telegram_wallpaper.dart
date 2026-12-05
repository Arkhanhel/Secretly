// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// telegram_wallpaper.dart
// Telegram-style animated chat wallpaper: black background, a thin doodle
// pattern-mask, and a four-point gradient that drifts through the mask.
//
// Two motion regimes:
//  - CONTINUOUS: the 4 colour blobs drift smoothly and constantly along a closed
//    loop (a repeating controller), so it never pulses. Auto-pauses in the
//    background to save battery.
//  - DISCRETE (onEnter / tap / send / style change): a single eased "shimmer"
//    step, then a fully static frame (zero repaints — costs nothing).
//
// Vendored from the supplied `telegram_wallpaper_flutter` package and extended
// with [ChatWallpaperAnimMode] + a continuous smooth-drift mode.

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../motion/decoration_pacer.dart' show DecorationActivity;
import 'wallpaper_blur.dart';

/// How the animated wallpaper behaves in an open chat. One global setting.
enum ChatWallpaperAnimMode {
  /// Drifts smoothly and constantly on its own (auto-pauses in background).
  continuous,

  /// One shimmer when the chat opens, then static.
  onEnter,

  /// Static until you tap an empty area of the chat (driven by the chat).
  tap,

  /// Never animates — a fully static frame.
  off,
}

/// Stable string for persistence.
extension ChatWallpaperAnimModeStorage on ChatWallpaperAnimMode {
  String get storageKey => name;
}

ChatWallpaperAnimMode parseChatWallpaperAnimMode(
  String? raw, {
  ChatWallpaperAnimMode fallback = ChatWallpaperAnimMode.onEnter,
}) {
  switch (raw?.trim()) {
    case 'continuous':
      return ChatWallpaperAnimMode.continuous;
    case 'onEnter':
      return ChatWallpaperAnimMode.onEnter;
    case 'tap':
      return ChatWallpaperAnimMode.tap;
    case 'off':
      return ChatWallpaperAnimMode.off;
    default:
      return fallback;
  }
}

/// Палитра живых обоев: 4 цвета на 4 движущиеся точки градиента — свои для
/// светлой и тёмной темы (29.11.2026, новый набор дизайнера).
class WallpaperStyle {
  const WallpaperStyle(
    this.key,
    this.name,
    this.colors, {
    required this.lightColors,
    this.blobOpacity = 1.0,
  });

  /// Stable id fragment used in the `anim:<key>` wallpaper id.
  final String key;
  final String name;

  /// Тёмная тема: насыщенные цвета — они видны только в линиях на чёрном.
  final List<Color> colors; // exactly 4

  /// Светлая тема: мягкий пастельный градиент на весь фон.
  final List<Color> lightColors; // exactly 4
  final double blobOpacity;

  List<Color> colorsFor(Brightness b) => b == Brightness.dark ? colors : lightColors;
}

/// Пять живых обоев (дизайн 29.11.2026): градиент из 4 точек + бесшовный
/// узор. Ключи стабильны — это часть id `anim:<key>`.
abstract final class WallpaperStyles {
  static const mint = WallpaperStyle('mint', 'Mint', [
    Color(0xFF8FE06A), Color(0xFF1FB383), Color(0xFFE6D43E), Color(0xFF3FD6A6),
  ], lightColors: [
    Color(0xFFC4E3A8), Color(0xFF76B892), Color(0xFFE3DC95), Color(0xFF9FD0B4),
  ]);
  static const ocean = WallpaperStyle('ocean', 'Ocean', [
    Color(0xFF4FB8FF), Color(0xFF6A5CFF), Color(0xFF3FE0C5), Color(0xFF2F7BFF),
  ], lightColors: [
    Color(0xFF9FD8F7), Color(0xFF7F9CF5), Color(0xFFB4ECE4), Color(0xFF5FB3D9),
  ]);
  static const sunset = WallpaperStyle('sunset', 'Sunset', [
    Color(0xFFFF9A5C), Color(0xFFFF4F7A), Color(0xFFFFD34F), Color(0xFFD85CFF),
  ], lightColors: [
    Color(0xFFFFC9A8), Color(0xFFF28C9B), Color(0xFFFFE3A3), Color(0xFFE79AD8),
  ]);
  static const lavender = WallpaperStyle('lavender', 'Lavender', [
    Color(0xFF9B7BFF), Color(0xFFFF6FC8), Color(0xFF5F86FF), Color(0xFFD6A4FF),
  ], lightColors: [
    Color(0xFFCDB9F5), Color(0xFFF1B9DE), Color(0xFFA3B8F7), Color(0xFFE8D6F6),
  ]);
  static const sand = WallpaperStyle('sand', 'Sand', [
    Color(0xFFFFC56B), Color(0xFFE5874A), Color(0xFFF2E28A), Color(0xFFDC7A86),
  ], lightColors: [
    Color(0xFFF2DCB3), Color(0xFFD9B48F), Color(0xFFEEE6C4), Color(0xFFC9A5A0),
  ]);

  static const all = <WallpaperStyle>[ocean, mint, sunset, lavender, sand];

  /// Стандарт для всех новых людей — в светлой и тёмной теме.
  static const standard = ocean;

  /// Прежние ключи (до 29.11.2026) → ближайшие новые: выбор людей и
  /// резервные копии не теряются.
  static const Map<String, String> legacyKeys = <String, String>{
    'neon_dusk': 'sunset',
    'cold_steel': 'ocean',
    'tempered_metal': 'sand',
    'aurora': 'mint',
    'midnight': 'lavender',
  };

  static WallpaperStyle? byKey(String key) {
    final k = legacyKeys[key] ?? key;
    for (final s in all) {
      if (s.key == k) return s;
    }
    return null;
  }
}

/// Узор — бесшовная плитка 616 pt (линия 0,7 pt), 1x/2x/3x: белые линии на
/// прозрачном. Повторяется по обеим осям — одинаково на телефоне и ПК.
const String kTelegramWallpaperMaskAsset = 'assets/wallpaper_fx/pattern_tile.png';

/// Логический размер плитки узора (под него нарисован ассет).
const double kWallpaperTileSize = 616;

/// Градиент из 4 точек — фрагментный шейдер, один проход на кадр.
const String kWallpaperGradientShaderAsset = 'assets/shaders/wallpaper_gradient.frag';

/// Сила узора: непрозрачность линий (тёмная) / затемнение (светлая).
const double kWallpaperIntensity = 0.2;

/// Затенение краёв линий в тёмной теме (фон остаётся чёрным).
const double kWallpaperVignetteDark = 0.65;

/// Затенение краёв в светлой теме.
const double kWallpaperVignetteLight = 0.2;

/// Как узор дудлов и поле волны «проводит сообщение» ложатся на область.
///
/// 🔴 ТЕЛЕФОН ЭТОГО НЕ ПЕРЕДАЁТ (30.09.2026, О1). Без раскладки маска и поле
/// рисуются «по покрытию», ровно как было всегда, — ветка телефона не
/// тронута ни на пиксель. Раскладку передаёт ПК: узор там масштабируется по
/// ВЫСОТЕ области и повторяется колонками от центра, чтобы при расширении окна
/// дудлы не росли, а добавлялись (`lib/ui/desktop/chat/desktop_wallpaper_tiling.dart`).
///
/// Одна раскладка отвечает и за маску, и за поле: волна обязана бежать по тем
/// же линиям, что нарисованы, в каждой колонке, а не по соседним.
abstract class WallpaperPatternLayout {
  const WallpaperPatternLayout();

  /// Во что декодировать маску при этих метриках экрана. Маска перечитывается,
  /// только когда ответ изменился (сравнение по `==`), — поэтому ответ,
  /// не зависящий от ширины окна, избавляет от повторного декодирования при
  /// каждом изменении окна.
  ImageProvider maskProvider(ImageProvider mask, MediaQueryData? media);

  /// Рисует маску [mask] на всю [rect] кистью [paint]: режим наложения и
  /// качество фильтра в ней уже заданы, раскладка добавляет только геометрию.
  void paintMask(Canvas canvas, ui.Image mask, Rect rect, Paint paint);

  /// Поле волны для шейдера: картинка, которую он читает, и её прямоугольник
  /// в пикселях этой картинки, ложащийся на всю область [size]. Та же
  /// семантика, что у «покрытия» для телефона, — поэтому шейдер общий.
  (ui.Image, Rect) fieldSource(ui.Image field, Size size);
}

/// 29.11.2026: заранее декодировать маску узора под этот экран (тот же ключ,
/// что у [TelegramWallpaper] телефона) и держать её — первый вход в чат с
/// живыми обоями тогда не показывает голый градиент. Только телефон.
void precacheTelegramWallpaperMask(BuildContext context) {
  final size = MediaQuery.maybeSizeOf(context);
  final dpr = MediaQuery.maybeDevicePixelRatioOf(context);
  if (size == null || dpr == null) return;
  // Плитка небольшая (616 pt): декод целиком, вариант 1x/2x/3x — по
  // плотности экрана. Тот же ключ, что у виджета, — повторно не декодируется.
  const provider = AssetImage(kTelegramWallpaperMaskAsset);
  TelegramWallpaperState._keepMaskDecoded(
    provider,
    provider.resolve(createLocalImageConfiguration(context)),
  );
  TelegramWallpaperState.warmUpShader();
}

class TelegramWallpaper extends StatefulWidget {
  const TelegramWallpaper({
    super.key,
    this.style = WallpaperStyles.standard,
    this.mask = const AssetImage(kTelegramWallpaperMaskAsset),
    this.mode = ChatWallpaperAnimMode.onEnter,
    this.conduct = false,
    this.shimmerDuration = const Duration(milliseconds: 700),
    this.loopDuration = const Duration(seconds: 37),
    this.blurController,
    this.patternLayout,
    this.brightness,
  });

  final WallpaperStyle style;
  final ImageProvider mask;
  final ChatWallpaperAnimMode mode;

  /// Раскладка узора; `null` — «по покрытию», как всегда на телефоне.
  /// См. [WallpaperPatternLayout].
  final WallpaperPatternLayout? patternLayout;

  /// Тема обоев. `null` — тема экрана (`Theme.of`). ПК передаёт свою
  /// палитру явно: его тема публикуется иначе.
  final Brightness? brightness;

  /// «Обои проводят сообщение»: на отправку и на приход волна света идёт по
  /// сети дудлов — от вас вверх на исходящем, сверху к вам на входящем.
  ///
  /// Независимый переключатель, а НЕ пятый режим [ChatWallpaperAnimMode]: этот
  /// эффект событийный (кадры только пока летит импульс), а режим описывает
  /// фоновое поведение. Их можно и нужно комбинировать.
  ///
  /// Пока выключен, ни поле, ни шейдер даже не загружаются — см.
  /// [TelegramWallpaperState._ensurePulseAssets].
  final bool conduct;

  /// Контроллер «матового стекла» входящих пузырей: на каждый (троттленый)
  /// кадр анимации сюда пушится фаза, чтобы мини-текстура размытых обоев
  /// двигалась синхронно с полноэкранным painter'ом.
  final WallpaperBlurController? blurController;

  /// Duration of one eased discrete shimmer (onEnter / tap / send).
  final Duration shimmerDuration;

  /// Full-loop period for [ChatWallpaperAnimMode.continuous]: the blobs drift
  /// smoothly and constantly through the whole loop over this duration (no
  /// pulsing), then seamlessly repeat.
  final Duration loopDuration;

  @override
  State<TelegramWallpaper> createState() => TelegramWallpaperState();
}

// TickerProviderStateMixin, а НЕ Single: контроллера теперь два — дрейф и
// импульс «проводит сообщение». Они обязаны идти независимо, потому что
// событийная волна должна складываться с любым фоновым режимом, а не подменять
// его. Single бросает исключение при создании второго тикера.
class TelegramWallpaperState extends State<TelegramWallpaper>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  // A closed 8-anchor loop (fractions of width/height); the colour blobs walk it
  // — continuously in continuous mode, or one eased step per discrete shimmer.
  static const _loop = <Offset>[
    Offset(0.82, 0.12), Offset(0.58, 0.18), Offset(0.32, 0.28), Offset(0.22, 0.58),
    Offset(0.24, 0.88), Offset(0.46, 0.82), Offset(0.70, 0.72), Offset(0.78, 0.44),
  ];

  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.shimmerDuration);
  // Ever-increasing step counter (indexed mod _loop.length). During a discrete
  // shimmer the phase eases from _prevStep to _step.
  int _step = 0, _prevStep = 0;
  ui.Image? _maskImage;
  ImageStreamListener? _listener;
  ImageStream? _stream;
  bool _appActive = true;

  // ── Дрейф непрерывного режима ─────────────────────────────────────────────
  // Запись кадров Xiaomi (20.11.2026): фаза дрейфа и так шагает по 33 мс, но
  // контроллер тикал на каждом кадре экрана (60–120 раз в секунду), и каждый
  // такой кадр заново собирал ВЕСЬ экран со всеми размытиями (~5,8 мс GPU) —
  // две трети из них впустую. Теперь дрейф двигает таймер ровно 30 раз в
  // секунду: картинка та же, пустых кадров нет. Пока страницу не видно
  // (TickerMode) или приложение в фоне — таймер стоит.
  static const Duration _driftStep = Duration(milliseconds: 33);
  Timer? _driftTimer;
  ValueListenable<TickerModeData>? _tickerMode;

  bool get _driftShouldRun =>
      _continuous &&
      _appActive &&
      // Экран никто не трогает — дрейф замирает вместе с украшениями.
      !DecorationActivity.resting.value &&
      (_tickerMode?.value.enabled ?? true);

  void _syncDrift() {
    if (mounted && _driftShouldRun) {
      _driftTimer ??= Timer.periodic(_driftStep, (_) {
        if (!mounted) return;
        final loopMs = widget.loopDuration.inMilliseconds;
        if (loopMs <= 0) return;
        final next = _c.value + _driftStep.inMilliseconds / loopMs;
        _c.value = next - next.floorToDouble();
      });
    } else {
      _driftTimer?.cancel();
      _driftTimer = null;
    }
  }

  // ── Градиент — шейдер (29.11.2026) ────────────────────────────────────────
  /// Программа одна на всё приложение; экземпляр шейдера — свой у каждых
  /// обоев. Пока шейдер не готов (первые кадры) — простой градиент на
  /// радиальных заливках, без пустого кадра.
  static Future<ui.FragmentProgram?>? _gradientProgramFuture;
  ui.FragmentShader? _gradientShader;

  static Future<ui.FragmentProgram?> _loadGradientProgram() =>
      _gradientProgramFuture ??= ui.FragmentProgram.fromAsset(kWallpaperGradientShaderAsset)
          .then<ui.FragmentProgram?>((p) => p)
          .catchError((Object e) {
        if (!kReleaseMode) debugPrint('TelegramWallpaper: gradient shader unavailable: $e');
        return null;
      });

  /// Заранее скомпилировать шейдер (из списка чатов) — первый кадр чата
  /// уже рисуется им.
  static void warmUpShader() => unawaited(_loadGradientProgram());

  bool get _continuous => widget.mode == ChatWallpaperAnimMode.continuous;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DecorationActivity.resting.addListener(_syncDrift);
    _applyMode();
    _loadGradientProgram().then((p) {
      if (mounted && p != null) setState(() => _gradientShader = p.fragmentShader());
    });
  }

  /// «Обои проводят сообщение» (новый узор, 29.11.2026): быстрый сдвиг
  /// градиента на следующую фазу — как при отправке. Прежняя волна бежала по
  /// полю, запечённому под старый рисунок, и с новым узором не совпадала.
  void conductMessage({required bool incoming}) {
    if (!mounted || !widget.conduct || !_appActive) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    if (_continuous) return;
    shimmer();
  }

  /// Фаза дрейфа (0…1) и идёт ли она тикером экрана. Сторож: непрерывный
  /// режим обязан двигаться таймером, без тикера.
  @visibleForTesting
  double get driftValue => _c.value;
  @visibleForTesting
  bool get driftOnScreenTicker => _c.isAnimating;

  // 🔴 The mask is resolved HERE, not in initState: sizing it to the screen
  // needs MediaQuery, and reading an inherited widget from initState is not
  // allowed (it registers no dependency and asserts in debug). This is also
  // the callback that fires if the device metrics change, so a rotation or a
  // window resize re-resolves at the new width instead of keeping a stale one.
  bool _maskResolvedForSize = false;
  double? _lastMaskDpr;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerMode = TickerMode.getValuesNotifier(context);
    if (!identical(tickerMode, _tickerMode)) {
      _tickerMode?.removeListener(_syncDrift);
      _tickerMode = tickerMode..addListener(_syncDrift);
      _syncDrift();
    }
    // Вариант плитки (1x/2x/3x) зависит от плотности экрана — перечитываем
    // только при её смене (не на каждый поворот или растягивание окна).
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context);
    if (_maskResolvedForSize && dpr == _lastMaskDpr) return;
    _maskResolvedForSize = true;
    _lastMaskDpr = dpr;
    _resolveMask();
  }

  void _applyMode() {
    if (_continuous) {
      _c.duration = widget.loopDuration;
      _c.stop(); // дрейф ведёт таймер, а не тикер экрана — см. _syncDrift
      _syncDrift();
    } else {
      _syncDrift();
      _c.stop();
      _c.duration = widget.shimmerDuration;
      _c.value = 0; // settled static frame
      if (widget.mode != ChatWallpaperAnimMode.off) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_continuous) _shimmerWhenRouteSettled();
        });
      }
    }
  }

  /// 29.11.2026 (владелец: «у живых обоев сначала мелькает градиент»): маска
  /// узора декодировалась заново при каждом открытии чата, а до неё painter
  /// рисует пятна без маски — яркий градиент. Декодированная маска (≈5–12 МБ
  /// под ширину экрана) теперь держится весь запуск; одна на размер.
  static ImageStreamCompleterHandle? _maskKeepAlive;
  static ImageStreamCompleter? _maskKeepAliveCompleter;

  static void _keepMaskDecoded(ImageProvider provider, ImageStream stream) {
    final completer = stream.completer;
    if (completer == null || identical(completer, _maskKeepAliveCompleter)) {
      return;
    }
    final previous = _maskKeepAlive;
    _maskKeepAlive = completer.keepAlive();
    _maskKeepAliveCompleter = completer;
    previous?.dispose();
  }

  void _resolveMask() {
    // Плитка узора (29.11.2026) одна для телефона и ПК: бесшовная, 616 pt,
    // повторяется по обеим осям — растягивание окна ничего не декодирует.
    final ImageProvider provider = widget.mask;
    // Re-resolving (rotation) must not leave the old stream listening, or the
    // widget accumulates a listener per orientation change for its lifetime.
    if (_stream != null && _listener != null) {
      _stream!.removeListener(_listener!);
    }
    _stream = provider.resolve(createLocalImageConfiguration(context));
    _keepMaskDecoded(provider, _stream!);
    _listener = ImageStreamListener(
      (info, _) {
        if (mounted) setState(() => _maskImage = info.image);
      },
      onError: (exception, stackTrace) {
        // Missing/undecodable mask asset: keep _maskImage null so the painter
        // falls back to the soft gradient instead of a flat black rectangle.
        if (!kReleaseMode) {
          debugPrint('TelegramWallpaper: mask failed to load: $exception');
        }
      },
    );
    _stream!.addListener(_listener!);
  }

  /// One eased discrete shimmer step. Called on appear, tap and by the chat on
  /// send / style change. No-op in continuous mode (which drifts on its own).
  /// Перелив «при входе» — после того как экран чата въехал: во время
  /// перехода полноэкранная перерисовка обоев добавляла рывков (Android).
  void _shimmerWhenRouteSettled() {
    final anim = ModalRoute.of(context)?.animation;
    if (anim == null || anim.isCompleted) {
      shimmer();
      return;
    }
    void listener(AnimationStatus status) {
      if (status.isCompleted) {
        anim.removeStatusListener(listener);
        if (mounted && !_continuous) shimmer();
      } else if (status.isDismissed) {
        anim.removeStatusListener(listener);
      }
    }

    anim.addStatusListener(listener);
  }

  void shimmer() {
    if (!mounted || _continuous) return;
    setState(() {
      _prevStep = _step;
      _step += 1;
    });
    _c.forward(from: 0);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (active == _appActive) return;
    _appActive = active;
    if (_continuous) {
      // Pause the constant drift in the background, resume in foreground.
      _syncDrift();
    }
  }

  @override
  void didUpdateWidget(covariant TelegramWallpaper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mask != widget.mask ||
        oldWidget.patternLayout != widget.patternLayout) {
      if (_listener != null) _stream?.removeListener(_listener!);
      _resolveMask();
    }
    if (oldWidget.mode != widget.mode) {
      _applyMode();
    } else if (oldWidget.style != widget.style && !_continuous) {
      shimmer(); // style change — shimmer (discrete modes only)
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_listener != null) _stream?.removeListener(_listener!);
    _driftTimer?.cancel();
    _tickerMode?.removeListener(_syncDrift);
    DecorationActivity.resting.removeListener(_syncDrift);
    _c.dispose();
    // Шейдер держит GPU-ресурс: экземпляр наш, программа общая.
    _gradientShader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Тема — светлая или тёмная — у каждых обоев своя палитра и свой рисунок.
    final dark = (widget.brightness ?? Theme.of(context).brightness) == Brightness.dark;
    final colors = widget.style.colorsFor(dark ? Brightness.dark : Brightness.light);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        // Continuous: phase runs 0→loop.length and wraps seamlessly. Discrete:
        // phase eases from _prevStep to _step over the shimmer (сдвиг 0,7 с).
        //
        // В непрерывном режиме фаза квантуется до ~30 к/с: painter
        // перерисовывается только при смене фазы.
        final double phase;
        if (_continuous) {
          final int steps =
              (widget.loopDuration.inMilliseconds ~/ 33).clamp(1, 100000);
          final double quantized = (_c.value * steps).floorToDouble() / steps;
          phase = quantized * _loop.length;
        } else {
          phase = _prevStep + Curves.easeOutCubic.transform(_c.value);
        }
        // Кадр для стекла пузырей (контроллер сам троттлит до ~30 к/с и
        // отсекает повторы фазы; нотификация уходит микротаском после build).
        widget.blurController?.pushAnimatedFrame(
          colors: colors,
          blobOpacity: widget.style.blobOpacity,
          loop: _loop,
          phase: phase,
          light: !dark,
        );
        return CustomPaint(
          size: Size.infinite,
          isComplex: true,
          painter: _WallpaperPainter(
            mask: _maskImage,
            colors: colors,
            dark: dark,
            loop: _loop,
            phase: phase,
            shader: _gradientShader,
            anchorTopLeft: widget.patternLayout != null,
          ),
        );
      },
    );
  }
}

/// Рисует обои (дизайн 29.11.2026).
///
/// * Тёмная тема — чистый чёрный фон; градиент виден только в линиях узора
///   (слой с прозрачностью 0,55 + 0,45·[kWallpaperIntensity], маска `dstIn`),
///   затем затенение краёв [kWallpaperVignetteDark].
/// * Светлая тема — полный градиент; линии затемняют его мягким светом
///   (`softLight`, сила 0,85·[kWallpaperIntensity]), лёгкое затенение краёв.
/// * Узор — плитка [kWallpaperTileSize] с повтором по обеим осям: телефон —
///   от центра экрана, ПК — от левого верхнего угла (растягивание окна только
///   открывает больше узора, ничего не сдвигая).
class _WallpaperPainter extends CustomPainter {
  _WallpaperPainter({
    required this.mask,
    required this.colors,
    required this.dark,
    required this.loop,
    required this.phase,
    required this.shader,
    required this.anchorTopLeft,
  });

  final ui.Image? mask;
  final List<Color> colors;
  final bool dark;
  final List<Offset> loop;
  final double phase;
  final ui.FragmentShader? shader;
  final bool anchorTopLeft;

  static final Paint _black = Paint()..color = const Color(0xFF000000);

  // Положение точки [blob] на петле при текущей фазе — та же математика, что
  // у кадра стекла пузырей (они идут в ногу).
  Offset _anchor(int blob, Size size) =>
      wallpaperLoopAnchor(loop: loop, phase: phase, blob: blob, size: size);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final pts = <Offset>[for (var i = 0; i < 4; i++) _anchor(i, size)];
    final img = mask;
    if (dark) {
      canvas.drawRect(rect, _black);
      if (img == null) return; // без узора — чистый чёрный (как в покое)
      canvas.saveLayer(
        rect,
        Paint()..color = Color.fromRGBO(0, 0, 0, 0.55 + 0.45 * kWallpaperIntensity),
      );
      _gradient(canvas, rect, pts, saturation: 1.15, brightness: 1);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = _patternShader(img, size)
          ..blendMode = BlendMode.dstIn,
      );
      canvas.restore();
      _vignette(canvas, rect, kWallpaperVignetteDark);
      return;
    }
    _gradient(canvas, rect, pts, saturation: 1, brightness: 1);
    if (img != null) {
      canvas.saveLayer(
        rect,
        Paint()
          ..blendMode = BlendMode.softLight
          ..color = Color.fromRGBO(0, 0, 0, kWallpaperIntensity * 0.85),
      );
      canvas.drawRect(
        rect,
        Paint()
          ..shader = _patternShader(img, size)
          ..colorFilter = const ColorFilter.mode(Color(0xFF000000), BlendMode.srcIn),
      );
      canvas.restore();
    }
    _vignette(canvas, rect, kWallpaperVignetteLight);
  }

  /// Затенение краёв: эллипс (72 % × 66 % при 50 %/46 %) + полосы сверху и снизу.
  void _vignette(Canvas canvas, Rect rect, double strength) {
    if (strength <= 0) return;
    final cx = rect.width / 2, cy = rect.height * 0.46;
    final rx = rect.width * 0.72, ry = rect.height * 0.66;
    final sx = rx / ry;
    final m = Float64List(16)
      ..[0] = sx
      ..[5] = 1
      ..[10] = 1
      ..[12] = cx - cx * sx
      ..[15] = 1;
    Color k(double a) => Color.fromRGBO(0, 0, 0, a * strength);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(cx, cy),
          ry,
          [k(0), k(0.08), k(0.42), k(0.8), k(1)],
          const [0, 0.3, 0.58, 0.82, 1],
          TileMode.clamp,
          m,
        ),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          [k(0.6), k(0), k(0), k(0.7)],
          const [0, 0.2, 0.76, 1],
        ),
    );
  }

  ui.ImageShader _patternShader(ui.Image img, Size size) {
    final scale = kWallpaperTileSize / img.width;
    final tx = anchorTopLeft ? 0.0 : (size.width - kWallpaperTileSize) / 2;
    final ty = anchorTopLeft ? 0.0 : (size.height - kWallpaperTileSize) / 2;
    final m = Float64List(16)
      ..[0] = scale
      ..[5] = scale
      ..[10] = 1
      ..[12] = tx
      ..[13] = ty
      ..[15] = 1;
    return ui.ImageShader(
      img,
      TileMode.repeated,
      TileMode.repeated,
      m,
      filterQuality: FilterQuality.medium,
    );
  }

  void _gradient(
    Canvas canvas,
    Rect rect,
    List<Offset> pts, {
    required double saturation,
    required double brightness,
  }) {
    final sh = shader;
    if (sh == null) {
      _fallbackGradient(canvas, rect, pts, saturation, brightness);
      return;
    }
    var i = 0;
    sh
      ..setFloat(i++, rect.width)
      ..setFloat(i++, rect.height);
    for (final p in pts) {
      // Шейдер ждёт доли от размера.
      sh
        ..setFloat(i++, rect.width == 0 ? 0 : p.dx / rect.width)
        ..setFloat(i++, rect.height == 0 ? 0 : p.dy / rect.height);
    }
    for (final c in colors) {
      sh
        ..setFloat(i++, c.r)
        ..setFloat(i++, c.g)
        ..setFloat(i++, c.b);
    }
    sh
      ..setFloat(i++, saturation)
      ..setFloat(i++, brightness);
    canvas.drawRect(rect, Paint()..shader = sh);
  }

  /// Пока шейдер компилируется (или его нет) — упрощённый градиент на
  /// радиальных заливках: цвет на месте, пустого кадра нет.
  void _fallbackGradient(
    Canvas canvas,
    Rect rect,
    List<Offset> pts,
    double saturation,
    double brightness,
  ) {
    Color adj(Color c) {
      final l = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
      double f(double v) => ((l + (v - l) * saturation) * brightness).clamp(0.0, 1.0);
      return Color.from(alpha: 1, red: f(c.r), green: f(c.g), blue: f(c.b));
    }

    final a = colors.map(adj).toList(growable: false);
    canvas.drawRect(
      rect,
      Paint()..color = Color.lerp(Color.lerp(a[0], a[1], 0.5), Color.lerp(a[2], a[3], 0.5), 0.5)!,
    );
    final r = rect.longestSide * 0.75;
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        rect,
        Paint()..shader = ui.Gradient.radial(pts[i], r, [a[i], a[i].withValues(alpha: 0)]),
      );
    }
  }

  @override
  bool shouldRepaint(_WallpaperPainter old) =>
      old.phase != phase ||
      old.mask != mask ||
      old.dark != dark ||
      !identical(old.colors, colors) ||
      old.shader != shader ||
      old.anchorTopLeft != anchorTopLeft;
}
