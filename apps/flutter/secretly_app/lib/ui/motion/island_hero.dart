// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Верхние острова при переходах — одно целое (04.12.2026, владелец: «как в
/// Telegram: островки при переходах как одно целое, просто трансформируются;
/// пружина — во время перехода, как при выделении чатов»).
///
/// Остров на странице отмечен [IslandSlot] (или [IslandHero]) с местом
/// `top.leading` (слева), `top.center` (середина), `top.trailing` (справа).
/// Когда открывается или закрывается страница (и при свайпе назад), а на
/// главной — когда меняется раздел, острова обеих сторон прячутся, и над
/// уезжающими страницами стоят ОДНИ пластины, которые тянутся от прежнего
/// острова к новому — ровно так, как острова главной при выделении чатов:
///
/// * ход — одна пружина [Springs.island] от 0 к 1 со своим временем, не
///   привязанная к длине перехода страницы, с перелётом (рамка «перелетает» и
///   оседает, как ширина острова при выделении);
/// * в начале — пульс капсулы [CapsulePulse], как при входе в выделение;
/// * содержимое меняется через [GlassMatch] (прежнее уходит в размытие и
///   сжатие, новое проявляется), как «логотип ⇄ ✕ число».
///
/// Острова не ездят вместе со страницей: рамки берутся «в покое», без сдвига
/// перехода. Остров без пары на другой стороне уезжает со своей страницей —
/// кроме полос под шапкой ([IslandSlot.popIn]: папки списка чатов, темы
/// комнаты): на открывающейся странице такая полоса стоит на месте и
/// «булькает» той же пружиной и пульсом, что и острова шапки (06.12.2026,
/// владелец: «с профиля зашёл в список чатов, где есть папки, — островок при
/// переходе на страницу должен так же булькнуть, как главные островки»).
///
/// Только iPhone в движении v2 (на Android профиль собеседника въезжает
/// кругом раскрытия, стекло поверх — пропущенные кадры). Выключатель —
/// [kIslandHero].
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../home/home_islands.dart' show HomeTab;
import '../thermal_guard.dart';
import '../widgets/frosted_header_island.dart';
import '../widgets/island_backdrop.dart' show islandBackdropFilter;
import 'android_jelly.dart';
import 'capsule_pulse.dart';
import 'glass_match.dart';
import 'motion.dart';
import 'spring_value.dart';
import 'transition_transform.dart';

/// Выключатель перетекания островов. `false` — острова каждой страницы
/// въезжают вместе с ней, как до 04.12.2026.
const bool kIslandHero = true;

/// Перетекание действует здесь и сейчас.
bool get islandHeroActive =>
    kIslandHero &&
    motionV2Active &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        (androidJellyActive && kAndroidIslandMorph));

/// Места островов, которые перетекают друг в друга.
const List<String> kIslandSlotIds = ['top.leading', 'top.center', 'top.trailing'];

/// Место полосы под шапкой (папки, темы комнаты). Пары у неё нет — она
/// «булькает» на месте ([IslandSlot.popIn]).
const String kIslandStripSlotId = 'pinned.strip';

/// Выключатель «булька» полос под шапкой при переходе страниц. `false` —
/// полоса въезжает вместе со своей страницей, как до 06.12.2026.
const bool kIslandStripPop = true;

/// Выключатель «булька» среднего острова главной без пары (06.12.2026,
/// владелец: «при возврате на главную — Чаты или Комнаты — вверху не
/// анимируется островок с названием, нужно вместе с другими островками»).
/// У своего профиля среднего острова нет: левый и правый перетекают, а
/// «Чаты»/«Комнаты» появлялись сразу. `false` — как до 06.12.2026.
const bool kIslandCenterPop = true;

/// С какого размера полоса «булькает» в свой (доля; дальше пружина
/// [Springs.island] с перелётом за 1).
const double kIslandPopFrom = 0.88;

Alignment _alignmentOf(String id) => switch (id) {
  'top.leading' => Alignment.centerLeft,
  'top.trailing' => Alignment.centerRight,
  _ => Alignment.center,
};

/// Остров, который перетекает в остров того же места соседней страницы или
/// раздела главной.
///
/// 🔴 В [flight] не должно быть `GlobalKey`, полей ввода и `Hero`: в полёте
/// оно рисуется ещё раз.
class IslandSlot extends StatefulWidget {
  const IslandSlot({
    super.key,
    required this.id,
    required this.radius,
    required this.flight,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.enabled = true,
    this.tab,
    this.canFly,
    this.matte = false,
    this.unfoldOnReturn = false,
    this.popIn = false,
  });

  /// Остров без пары (полоса папок, темы): на открывающейся странице стоит
  /// на месте и «булькает» — растёт пружиной из [kIslandPopFrom] с перелётом
  /// и пульсом, вместе с перетеканием островов шапки. Пластину рисует сам
  /// [flight] (обычно [flight] == [child]).
  final bool popIn;

  /// Возврат на страницу со страницы островов, где пары этому острову нет
  /// (профиль собеседника, сведения о комнате → чат): остров прячется,
  /// а когда аватар долетел — разворачивается из него пружиной
  /// (04.12.2026, владелец: «иконка залетает в островок, но анимации нет»).
  final bool unfoldOnReturn;

  /// Остров в покое матовый даже при включённом жидком стекле (шапка чата).
  /// Пластина перехода перетекает в материал того острова, куда летит, —
  /// без «прозрачно, а потом матово» (04.12.2026, владелец).
  final bool matte;

  /// Место: `top.leading` / `top.center` / `top.trailing`.
  final String id;
  final double radius;

  /// Содержимое острова для полёта (без пластины).
  final Widget flight;

  /// Остров целиком, с пластиной.
  final Widget child;

  /// Поля пластины: в полёте содержимое стоит с теми же полями.
  final EdgeInsetsGeometry padding;

  /// Участвует ли в переходах между страницами. На главной разделы живут
  /// рядом: острова спрятанного раздела не должны взлетать.
  final bool enabled;

  /// Раздел главной, которому принадлежит остров (для смены разделов).
  final HomeTab? tab;

  /// Виден ли остров сейчас. `null` — всегда.
  final ValueGetter<bool>? canFly;

  @override
  State<IslandSlot> createState() => _IslandSlotState();
}

class _IslandSlotState extends State<IslandSlot> {
  ModalRoute<Object?>? _route;
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    IslandMorph._slots.add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    IslandMorph._slots.remove(this);
    super.dispose();
  }

  set hidden(bool value) {
    if (_hidden == value || !mounted) return;
    setState(() => _hidden = value);
  }

  bool get _canFly => widget.canFly?.call() ?? true;

  Widget get _flightContent => InheritedTheme.captureAll(
    context,
    IslandFlightCopy(
      child: Padding(padding: widget.padding, child: widget.flight),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Opacity всегда в дереве: прятать остров на время перехода, не
    // пересоздавая его (состояния кнопок и пружин внутри живут).
    // Э1: в общем слое стекла (SecretlyGlassGroup) стекло рисует сам слой,
    // и Opacity его не прячет — спрятанный остров на время перелёта выходит
    // из группы и рисуется своим слоем под Opacity(0), как без группы.
    final inGroup = SecretlyGlassGroup.of(context);
    return Opacity(
      opacity: _hidden ? 0 : 1,
      child: SecretlyGlassGroup(
        grouped: inGroup && !_hidden,
        child: widget.child,
      ),
    );
  }
}

/// Остров шапки страницы, перетекающий между страницами: [plate] строит
/// остров вокруг содержимого [child]. Тонкая обёртка над [IslandSlot].
class IslandHero extends StatelessWidget {
  const IslandHero({
    super.key,
    required this.tag,
    required this.radius,
    required this.plate,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.flight,
    this.enabled = true,
    this.tab,
    this.matte = false,
    this.unfoldOnReturn = false,
  });

  final String tag;

  /// См. [IslandSlot.unfoldOnReturn].
  final bool unfoldOnReturn;

  /// См. [IslandSlot.matte].
  final bool matte;
  final double radius;
  final Widget Function(Widget content) plate;
  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Что показать в полёте вместо [child] — когда в нём поле ввода или то,
  /// что нельзя рисовать дважды (фокус, контроллеры). `null` — сам [child].
  final Widget? flight;
  final bool enabled;
  final HomeTab? tab;

  @override
  Widget build(BuildContext context) => IslandSlot(
    id: tag,
    radius: radius,
    padding: padding,
    enabled: enabled,
    tab: tab,
    matte: matte,
    unfoldOnReturn: unfoldOnReturn,
    flight: flight ?? child,
    child: plate(child),
  );
}

/// Пометка копии острова в полёте (пластина перехода рисует содержимое
/// острова второй раз). 🔴 Глобальный ключ внутри острова (кнопка меню
/// комнаты) в копии давать НЕЛЬЗЯ: Flutter переносит элемент с ключом из
/// шапки в пластину — кнопка исчезает из шапки и появляется после полёта,
/// острова дёргаются (владелец 04.12.2026: «три точки исчезают, потом
/// появляются»). Внутри копии — [IslandFlightCopy.of] == true.
class IslandFlightCopy extends InheritedWidget {
  const IslandFlightCopy({super.key, required super.child});

  /// Этот виджет — в копии острова, которую несёт пластина перехода.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<IslandFlightCopy>() != null;

  /// Ключ для настоящего острова, `null` — для копии в полёте.
  static Key? keyFor(BuildContext context, GlobalKey key) =>
      of(context) ? null : key;

  @override
  bool updateShouldNotify(IslandFlightCopy oldWidget) => false;
}

/// Рамка [box] относительно [ancestor] «в покое»: без сдвигов перехода
/// страниц (`FractionalTranslation` — въезд и параллакс Cupertino;
/// [TransitionTransform] — раскрытие профиля кругом и нижняя страница).
Rect? islandRestRect(RenderBox box, RenderObject ancestor) {
  final chain = <RenderObject>[];
  RenderObject? node = box;
  while (node != null && node != ancestor) {
    chain.add(node);
    node = node.parent;
  }
  if (node == null) return null;
  chain.add(ancestor);
  final m = Matrix4.identity();
  for (var i = chain.length - 1; i > 0; i--) {
    final parent = chain[i];
    if (parent is RenderFractionalTranslation ||
        parent is RenderTransitionTransform) {
      continue;
    }
    parent.applyPaintTransform(chain[i - 1], m);
  }
  return MatrixUtils.transformRect(m, Offset.zero & box.size);
}

/// Пара островов одного места на двух сторонах перехода.
class IslandMorphPair {
  IslandMorphPair._(this.id, this._from, this._to, this.fromRect, this.toRect)
    : fromContent = _from._flightContent,
      toContent = _to._flightContent,
      fromRadius = _from.widget.radius,
      toRadius = _to.widget.radius,
      fromMatte = _from.widget.matte,
      toMatte = _to.widget.matte,
      unfold = false,
      pop = false,
      plated = false,
      avatarFlight = null,
      rtl = false;

  /// Остров без пары «булькает» на месте ([IslandSlot.popIn]).
  IslandMorphPair._pop(_IslandSlotState slot, Rect rect, {this.plated = false})
    : id = slot.widget.id,
      _from = slot,
      _to = slot,
      fromRect = rect,
      toRect = rect,
      fromContent = slot._flightContent,
      toContent = slot._flightContent,
      fromRadius = slot.widget.radius,
      toRadius = slot.widget.radius,
      fromMatte = slot.widget.matte,
      toMatte = slot.widget.matte,
      unfold = false,
      pop = true,
      avatarFlight = null,
      rtl = false;

  /// Остров без пары разворачивается из круга у аватара ([rect] — в покое).
  IslandMorphPair._unfold(_IslandSlotState slot, Rect rect, this.avatarFlight)
    : id = slot.widget.id,
      _from = slot,
      _to = slot,
      rtl = Directionality.maybeOf(slot.context) == TextDirection.rtl,
      fromRect = Directionality.maybeOf(slot.context) == TextDirection.rtl
          ? Rect.fromLTWH(
              rect.right - rect.height,
              rect.top,
              rect.height,
              rect.height,
            )
          : Rect.fromLTWH(rect.left, rect.top, rect.height, rect.height),
      toRect = rect,
      fromContent = slot._flightContent,
      toContent = slot._flightContent,
      fromRadius = rect.height / 2,
      toRadius = slot.widget.radius,
      fromMatte = slot.widget.matte,
      toMatte = slot.widget.matte,
      unfold = true,
      pop = false,
      plated = false;

  final String id;
  final _IslandSlotState _from;
  final _IslandSlotState _to;
  final Rect fromRect;
  final Rect toRect;
  final Widget fromContent;
  final Widget toContent;
  final double fromRadius;
  final double toRadius;
  final bool fromMatte;
  final bool toMatte;

  /// Разворот из аватара ([IslandSlot.unfoldOnReturn]).
  final bool unfold;

  /// «Бульк» на месте ([IslandSlot.popIn]).
  final bool pop;

  /// «Бульк» острова шапки: [toContent] без пластины, её рисует переход
  /// (у полос [IslandSlot.popIn] пластина внутри содержимого).
  final bool plated;

  /// Анимация уходящей страницы: пока она идёт, аватар рисует летящий Hero —
  /// в пластине на его месте пусто.
  final Animation<double>? avatarFlight;
  final bool rtl;
}

class _Vsync implements TickerProvider {
  const _Vsync();
  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}

/// Один переход островов: пластины в слое навигатора поверх страниц.
class _Flight {
  _Flight(
    this.pairs,
    OverlayState overlay, {
    Animation<double>? gesture,
    OverlayEntry? under,
    OverlayEntry? popBelow,
  }) : _gesture = gesture {
    for (final p in pairs) {
      p._from.hidden = true;
      p._to.hidden = true;
    }
    final morph = [for (final p in pairs) if (!p.unfold && !p.pop) p];
    final unfold = [for (final p in pairs) if (p.unfold) p];
    final pops = [for (final p in pairs) if (p.pop) p];
    if (pops.isNotEmpty) {
      final e = OverlayEntry(
        builder: (context) => IgnorePointer(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => Stack(
              children: [
                for (final p in pops)
                  IslandPopPlate(
                    key: ObjectKey(p._to),
                    pair: p,
                    progress: _c.value,
                  ),
              ],
            ),
          ),
        ),
      );
      _entries.add(e);
      // Возврат: полоса — на своей странице, под уходящей (та уезжает над
      // ней), а не поверх всего.
      overlay.insert(
        e,
        below: popBelow != null && popBelow.mounted ? popBelow : null,
      );
    }
    if (morph.isNotEmpty) {
      final e = OverlayEntry(
        builder: (context) => IgnorePointer(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => Stack(
              children: [
                for (final p in morph)
                  IslandMorphPlate(
                    key: ValueKey(p.id),
                    pair: p,
                    progress: _c.value,
                  ),
              ],
            ),
          ),
        ),
      );
      _entries.add(e);
      overlay.insert(e);
    }
    if (unfold.isNotEmpty) {
      final e = OverlayEntry(
        builder: (context) => IgnorePointer(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _c,
              for (final p in unfold)
                if (p.avatarFlight != null) p.avatarFlight!,
            ]),
            builder: (context, _) => Stack(
              children: [
                for (final p in unfold)
                  IslandUnfoldPlate(
                    key: ValueKey(p.id),
                    pair: p,
                    progress: _c.value,
                  ),
              ],
            ),
          ),
        ),
      );
      _entries.add(e);
      // Под летящим аватаром: иначе пластина накрывает его на подлёте.
      overlay.insert(e, above: under != null && under.mounted ? under : null);
    }
    final g = _gesture;
    if (g == null) {
      _run(1);
    } else {
      // Свайп назад: острова идут за пальцем, отпустил — пружина.
      _c.value = 1 - g.value;
      g.addListener(_follow);
    }
  }

  final List<IslandMorphPair> pairs;
  final AnimationController _c = AnimationController.unbounded(
    vsync: const _Vsync(),
  );
  final List<OverlayEntry> _entries = <OverlayEntry>[];
  Animation<double>? _gesture;
  bool _done = false;

  void _follow() {
    final g = _gesture;
    if (g == null) return;
    if (g is AnimationController && g.isAnimating) {
      // Палец отпущен: страница доезжает сама, острова — пружиной туда же.
      released(pop: g.status == AnimationStatus.reverse);
      return;
    }
    _c.value = 1 - g.value;
  }

  void released({required bool pop}) {
    final g = _gesture;
    if (g == null) return;
    g.removeListener(_follow);
    _gesture = null;
    _run(pop ? 1 : 0);
  }

  void _run(double target) {
    _c.springTo(target, Springs.island).whenCompleteOrCancel(() {
      if (!_c.isAnimating) finish();
    });
  }

  void finish() {
    if (_done) return;
    _done = true;
    _gesture?.removeListener(_follow);
    _gesture = null;
    _c.stop();
    for (final p in pairs) {
      p._from.hidden = false;
      p._to.hidden = false;
    }
    for (final e in _entries) {
      e.remove();
      e.dispose();
    }
    _c.dispose();
  }
}

/// Следит за страницами навигатора и ведёт переходы островов. Ставится в
/// `navigatorObservers` приложения ([instance]).
class IslandMorph extends NavigatorObserver {
  IslandMorph();

  /// Наблюдатель навигатора приложения.
  static final IslandMorph instance = IslandMorph();

  static final Set<_IslandSlotState> _slots = <_IslandSlotState>{};
  static _Flight? _current;

  /// Идёт ли сейчас перетекание (для проверок).
  @visibleForTesting
  static bool get flying => _current != null && !_current!._done;

  /// Ждёт ли остров разворота из аватара (для проверок).
  @visibleForTesting
  static bool get unfolding =>
      flying && _current!.pairs.any((p) => p.unfold);

  static _IslandSlotState? _find(bool Function(_IslandSlotState s) test) {
    _IslandSlotState? found;
    for (final s in _slots) {
      if (s.mounted && test(s)) found = s;
    }
    return found;
  }

  static void _start(
    OverlayState? overlay,
    bool Function(_IslandSlotState s) isFrom,
    bool Function(_IslandSlotState s) isTo, {
    Animation<double>? gesture,
    Animation<double>? pop,
    Route<dynamic>? popRoute,
  }) {
    _current?.finish();
    _current = null;
    if (overlay == null || !overlay.mounted) return;
    final host = overlay.context.findRenderObject();
    if (host is! RenderBox || !host.hasSize) return;
    final pairs = <IslandMorphPair>[];
    for (final id in kIslandSlotIds) {
      final a = _find((s) => s.widget.id == id && isFrom(s));
      final b = _find((s) => s.widget.id == id && isTo(s));
      if (a == null || b == null || !a._canFly || !b._canFly) continue;
      final ba = a.context.findRenderObject();
      final bb = b.context.findRenderObject();
      if (ba is! RenderBox || bb is! RenderBox) continue;
      if (!ba.attached || !bb.attached || !ba.hasSize || !bb.hasSize) {
        continue;
      }
      if (ba.size.isEmpty || bb.size.isEmpty) continue;
      final ra = islandRestRect(ba, host);
      final rb = islandRestRect(bb, host);
      if (ra == null || rb == null) continue;
      pairs.add(IslandMorphPair._(id, a, b, ra, rb));
    }
    // Возврат со страницы островов: средний остров без пары разворачивается
    // из аватара вместе с остальными, пока аватар летит в него.
    OverlayEntry? under;
    if (pop != null &&
        !pop.isDismissed &&
        !pairs.any((p) => p.id == 'top.center') &&
        _find(isFrom) != null) {
      final c = _find(
        (s) => s.widget.id == 'top.center' && s.widget.unfoldOnReturn && isTo(s),
      );
      final box = c?.context.findRenderObject();
      if (c != null &&
          c._canFly &&
          box is RenderBox &&
          box.attached &&
          box.hasSize &&
          !box.size.isEmpty) {
        final rect = islandRestRect(box, host);
        if (rect != null) {
          pairs.add(IslandMorphPair._unfold(c, rect, pop));
          // Пластина — под летящим аватаром (Hero), над уходящей страницей.
          final entries = popRoute is OverlayRoute
              ? popRoute.overlayEntries
              : const <OverlayEntry>[];
          if (entries.isNotEmpty && entries.last.mounted) under = entries.last;
        }
      }
    }
    // Полосы без пары на открывающейся странице «булькают» на месте.
    OverlayEntry? popBelow;
    if (kIslandStripPop && _find(isFrom) != null) {
      for (final s in _slots.toList()) {
        if (!s.mounted || !s.widget.popIn || !isTo(s) || !s._canFly) continue;
        if (pairs.any((p) => p._to == s)) continue;
        final box = s.context.findRenderObject();
        if (box is! RenderBox ||
            !box.attached ||
            !box.hasSize ||
            box.size.isEmpty) {
          continue;
        }
        final rect = islandRestRect(box, host);
        if (rect == null) continue;
        pairs.add(IslandMorphPair._pop(s, rect));
      }
      final entries = popRoute is OverlayRoute
          ? popRoute.overlayEntries
          : const <OverlayEntry>[];
      if (entries.isNotEmpty && entries.first.mounted) {
        popBelow = entries.first;
      }
    }
    // Средний остров главной без пары (свой профиль → Чаты/Комнаты):
    // «булькает» на месте вместе с перетекающими соседями.
    if (kIslandCenterPop && pairs.isNotEmpty) {
      for (final s in _slots.toList()) {
        if (!s.mounted ||
            s.widget.popIn ||
            s.widget.id != 'top.center' ||
            s.widget.tab == null ||
            !isTo(s) ||
            !s._canFly) {
          continue;
        }
        if (pairs.any((p) => p._to == s || p._from == s)) continue;
        final box = s.context.findRenderObject();
        if (box is! RenderBox ||
            !box.attached ||
            !box.hasSize ||
            box.size.isEmpty) {
          continue;
        }
        final rect = islandRestRect(box, host);
        if (rect == null) continue;
        pairs.add(IslandMorphPair._pop(s, rect, plated: true));
      }
    }
    if (pairs.isEmpty) return;
    _current = _Flight(
      pairs,
      overlay,
      gesture: gesture,
      under: under,
      popBelow: popBelow,
    );
  }

  static bool _onRoute(_IslandSlotState s, Route<dynamic> route) =>
      s._route == route && s.widget.enabled;

  // Профиль Android раскрывается кругом из аватара — своё движение, острова
  // в нём не перетекают.
  static bool _isPage(Route<dynamic>? r) => r is PageRoute && r.opaque;

  void _routes(
    Route<dynamic> from,
    Route<dynamic> to, {
    Animation<double>? pop,
    Route<dynamic>? popRoute,
  }) {
    // После кадра: новая страница уже разложена.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _start(
        navigator?.overlay,
        (s) => _onRoute(s, from),
        (s) => _onRoute(s, to),
        pop: pop,
        popRoute: popRoute,
      );
    });
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (!islandHeroActive || !_isPage(route) || !_isPage(previousRoute)) {
      return;
    }
    _routes(previousRoute!, route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (!islandHeroActive || !_isPage(route) || !_isPage(previousRoute)) {
      return;
    }
    // Свайп назад ведёт свой переход ([didStartUserGesture]).
    if (navigator?.userGestureInProgress ?? false) return;
    if (_current?._gesture != null) return;
    _routes(
      route,
      previousRoute!,
      pop: (route as PageRoute).animation,
      popRoute: route,
    );
  }

  @override
  void didStartUserGesture(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    if (!islandHeroActive || !_isPage(route) || !_isPage(previousRoute)) {
      return;
    }
    final animation = (route as PageRoute).animation;
    if (animation == null) return;
    _start(
      navigator?.overlay,
      (s) => _onRoute(s, route),
      (s) => _onRoute(s, previousRoute!),
      gesture: animation,
      pop: animation,
      popRoute: route,
    );
  }

  @override
  void didStopUserGesture() {
    final f = _current;
    final g = f?._gesture;
    if (f == null || g == null) return;
    f.released(pop: g.value < 0.5);
  }

  /// Раздел главной сменился ([from] → [to]): острова прежнего раздела
  /// перетекают в острова нового (свой профиль — слой, не страница).
  static void morphTabs(
    BuildContext context, {
    required HomeTab from,
    required HomeTab to,
  }) {
    if (!islandHeroActive || from == to) return;
    // Чаты ⇄ Комнаты — ряд пролистывается, шапки едут вместе со страницами
    // и название раздела катится само (HomeSectionIsland.rowTitles).
    const row = {HomeTab.chats, HomeTab.rooms};
    if (row.contains(from) && row.contains(to)) return;
    final route = ModalRoute.of(context);
    final overlay = Navigator.maybeOf(context)?.overlay;
    if (route == null) return;
    // После кадра: слой нового раздела уже разложен.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _start(
        overlay,
        (s) => s._route == route && s.widget.tab == from,
        (s) => s._route == route && s.widget.tab == to,
      );
    });
  }
}

/// «Бульк» острова без пары ([IslandSlot.popIn]): копия острова со своей
/// пластиной стоит на месте «в покое» и растёт из [kIslandPopFrom] пружиной
/// перехода с перелётом за 1, в начале — пульс капсулы, как у островов шапки.
@visibleForTesting
class IslandPopPlate extends StatefulWidget {
  const IslandPopPlate({super.key, required this.pair, required this.progress});

  final IslandMorphPair pair;

  /// Ход пружины: 0 — сжата, 1 — в покое; бывает чуть за краями.
  final double progress;

  @override
  State<IslandPopPlate> createState() => _IslandPopPlateState();
}

class _IslandPopPlateState extends State<IslandPopPlate> {
  int _pulse = 0;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _pulse++);
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.pair.toRect;
    final scale = math.max(
      0.05,
      lerpDouble(kIslandPopFrom, 1, widget.progress)!,
    );
    return Positioned.fromRect(
      rect: r,
      child: CapsulePulse(
        trigger: _pulse,
        child: Transform.scale(
          scale: scale,
          child: SizedBox.fromSize(
            size: r.size,
            child: widget.pair.plated
                ? _islandPlate(
                    context,
                    radius: widget.pair.toRadius.clamp(0.0, r.height / 2),
                    height: r.height,
                    matte: widget.pair.toMatte ? 1.0 : 0.0,
                    child: widget.pair.toContent,
                  )
                : widget.pair.toContent,
          ),
        ),
      ),
    );
  }
}

/// Одна пластина перехода: рамка, скругление, пульс и смена содержимого —
/// как у островов главной при выделении.
@visibleForTesting
class IslandMorphPlate extends StatefulWidget {
  const IslandMorphPlate({
    super.key,
    required this.pair,
    required this.progress,
  });

  final IslandMorphPair pair;

  /// Ход пружины: 0 — прежний остров, 1 — новый; бывает чуть за краями.
  final double progress;

  @override
  State<IslandMorphPlate> createState() => _IslandMorphPlateState();
}

class _IslandMorphPlateState extends State<IslandMorphPlate> {
  int _pulse = 0;

  @override
  void initState() {
    super.initState();
    // Пульс капсулы в самом начале перехода (как при входе в выделение):
    // смена «повода» на следующем кадре запускает его.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _pulse++);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pair = widget.pair;
    final p = widget.progress;
    final a = pair.fromRect;
    final b = pair.toRect;
    // Рамка идёт за пружиной без обрезки: перелетает и оседает.
    final left = lerpDouble(a.left, b.left, p)!;
    final top = lerpDouble(a.top, b.top, p)!;
    final w = math.max(1.0, lerpDouble(a.width, b.width, p)!);
    final h = math.max(1.0, lerpDouble(a.height, b.height, p)!);
    final r = lerpDouble(pair.fromRadius, pair.toRadius, p.clamp(0.0, 1.0))!
        .clamp(0.0, h / 2)
        .toDouble();
    final align = _alignmentOf(pair.id);
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: CapsulePulse(
        trigger: _pulse,
        child: _islandPlate(
          context,
          radius: r,
          height: h,
          // Доля «матового»: от материала острова, откуда летит, к тому,
          // куда летит.
          matte: lerpDouble(
            pair.fromMatte ? 1.0 : 0.0,
            pair.toMatte ? 1.0 : 0.0,
            p.clamp(0.0, 1.0),
          )!,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _layer(pair.fromContent, a.size, 1 - p, align),
              _layer(pair.toContent, b.size, p, align),
            ],
          ),
        ),
      ),
    );
  }

  /// Содержимое в своём размере, уменьшенное, если пластина уже его (без
  /// обрезки), с той же сменой, что «логотип ⇄ ✕ число» при выделении.
  Widget _layer(Widget content, Size size, double progress, Alignment align) {
    if (progress <= 0.001) return const SizedBox.shrink();
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: align,
      child: SizedBox.fromSize(
        size: size,
        child: GlassMatch(progress: progress, alignment: align, child: content),
      ),
    );
  }
}

/// Пластина в материале между жидким стеклом и матовым. Без [Opacity]:
/// размытие под прозрачным слоем теряет фон — вуаль набирает силу самим
/// радиусом размытия и плотностью заливки.
Widget _islandPlate(
  BuildContext context, {
  required double radius,
  required double height,
  required double matte,
  required Widget child,
}) {
  // Android (стекла нет) — тот же матовый остров, что на страницах: без
  // смены материала в конце полёта.
  // Стекло выключено или остыло (жара) — обе стороны и так матовые.
  if (!liquidGlassIslandsEnabled ||
      !ThermalGuard.effectsAllowed.value ||
      matte >= 0.999) {
    return FrostedHeaderIsland(
      radius: radius,
      height: height,
      forceMatte: true,
      child: child,
    );
  }
  if (matte <= 0.001) {
    return FrostedHeaderIsland(radius: radius, height: height, child: child);
  }
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final br = BorderRadius.circular(radius);
  Color scaled(Color c) => c.withValues(alpha: c.a * matte);
  return SizedBox(
    height: height,
    child: Stack(
      fit: StackFit.expand,
      children: [
        LiquidGlassIslandSurface(
          radius: radius,
          height: height,
          child: const SizedBox.shrink(),
        ),
        ClipRRect(
          borderRadius: br,
          child: BackdropFilter(
            filter: islandBackdropFilter(
              sigmaX: 24 * matte,
              sigmaY: 24 * matte,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: br,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    scaled(MatteIslandLook.fillTop(isDark)),
                    scaled(MatteIslandLook.fillBottom(isDark)),
                  ],
                ),
              ),
            ),
          ),
        ),
        CustomPaint(
          foregroundPainter: GlassHighlightBorderPainter(
            radius: radius,
            strokeWidth: 1.3,
            color: scaled(MatteIslandLook.highlight(isDark)),
          ),
          child: IconTheme.merge(
            data: IconThemeData(
              color: isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
            ),
            child: child,
          ),
        ),
      ],
    ),
  );
}

/// Пластина разворота: круг вокруг аватара растёт пружиной до острова вместе
/// с остальными островами перехода; за краем — содержимое в полном размере
/// (имя открывается, а не сжимается).
@visibleForTesting
class IslandUnfoldPlate extends StatefulWidget {
  const IslandUnfoldPlate({
    super.key,
    required this.pair,
    required this.progress,
  });

  final IslandMorphPair pair;

  /// Ход пружины: 0 — круг у аватара, 1 — остров; бывает чуть за краями.
  final double progress;

  @override
  State<IslandUnfoldPlate> createState() => _IslandUnfoldPlateState();
}

class _IslandUnfoldPlateState extends State<IslandUnfoldPlate> {
  int _pulse = 0;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _pulse++);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pair = widget.pair;
    final b = pair.toRect;
    final p = widget.progress;
    final h = b.height;
    final w = math.max(h, lerpDouble(h, b.width, p)!);
    final r = lerpDouble(pair.fromRadius, pair.toRadius, p.clamp(0.0, 1.0))!
        .clamp(0.0, h / 2)
        .toDouble();
    final align = pair.rtl ? Alignment.centerRight : Alignment.centerLeft;
    final f = pair.avatarFlight;
    final flying = f != null && !f.isDismissed && !f.isCompleted;
    return Positioned(
      left: pair.rtl ? b.right - w : b.left,
      top: b.top,
      width: w,
      height: h,
      child: CapsulePulse(
        trigger: _pulse,
        child: _islandPlate(
          context,
          radius: r,
          height: h,
          matte: pair.toMatte ? 1.0 : 0.0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(r),
            child: OverflowBox(
              alignment: align,
              minWidth: b.width,
              maxWidth: b.width,
              minHeight: h,
              maxHeight: h,
              child: IslandUnfoldScope(
                hidesAvatar: flying,
                child: pair.toContent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Внутри пластины разворота: пока аватар летит (Hero уходящей страницы),
/// аватар острова не рисуется — иначе он двоится с летящим.
class IslandUnfoldScope extends InheritedWidget {
  const IslandUnfoldScope({
    super.key,
    required this.hidesAvatar,
    required super.child,
  });

  final bool hidesAvatar;

  static bool hidesAvatarOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IslandUnfoldScope>()
          ?.hidesAvatar ??
      false;

  @override
  bool updateShouldNotify(IslandUnfoldScope old) =>
      old.hidesAvatar != hidesAvatar;
}
