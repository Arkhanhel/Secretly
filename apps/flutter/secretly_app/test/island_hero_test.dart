// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Верхние острова при переходах — одно целое, пружина как при выделении
// (04.12.2026).
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/animations/avatar_bridge_route.dart'
    show AvatarBridgeRoute;
import 'package:secretly_app/ui/home/home_islands.dart' show HomeTab;
import 'package:secretly_app/ui/motion/capsule_pulse.dart';
import 'package:secretly_app/ui/motion/island_hero.dart';
import 'package:secretly_app/ui/motion/transition_transform.dart';
import 'package:secretly_app/ui/widgets/frosted_header_island.dart';

Widget _island(String label, double w, {HomeTab? tab, bool enabled = true}) =>
    IslandHero(
      tag: 'top.trailing',
      radius: 22,
      tab: tab,
      enabled: enabled,
      plate: (c) => Container(
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(22),
        ),
        child: c,
      ),
      child: SizedBox(width: w, height: 44, child: Center(child: Text(label))),
    );

Widget _page(Widget island) => Scaffold(
  body: Padding(
    padding: const EdgeInsets.only(top: 50, right: 8),
    child: Align(alignment: Alignment.topRight, child: island),
  ),
);

double _opacity(WidgetTester t, String label) => t
    .widget<Opacity>(
      find
          .ancestor(of: find.text(label), matching: find.byType(Opacity))
          .first,
    )
    .opacity;

Finder get _plates => find.byType(IslandMorphPlate);

Rect _plateRect(WidgetTester t) => t.getRect(
  find.descendant(of: _plates.first, matching: find.byType(CapsulePulse)),
);

void main() {
  testWidgets(
    'iPhone: острова — одно целое: пластина тянется пружиной во время '
    'перехода, с пульсом в начале',
    (t) async {
      final nav = GlobalKey<NavigatorState>();
      await t.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          navigatorObservers: [IslandMorph()],
          home: _page(_island('A', 120)),
        ),
      );
      expect(islandHeroActive, isTrue);
      final aRect = t.getRect(
        find.ancestor(of: find.text('A'), matching: find.byType(Container)).first,
      );
      nav.currentState!.push(
        CupertinoPageRoute<void>(builder: (_) => _page(_island('B', 44))),
      );
      await t.pump();
      await t.pump();
      // Пластина стоит на прежнем острове, а не уезжает со страницей.
      expect(_plates, findsOneWidget);
      expect(_plateRect(t).right, closeTo(aRect.right, 1));
      // Острова обеих страниц на время перехода спрятаны.
      expect(_opacity(t, 'A'), 0);

      // Пульс капсулы — в самом начале перехода.
      await t.pump(const Duration(milliseconds: 16));
      await t.pump(const Duration(milliseconds: 60));
      final pulse = t.widget<Transform>(
        find
            .descendant(of: _plates.first, matching: find.byType(Transform))
            .first,
      );
      expect(pulse.transform.getMaxScaleOnAxis(), greaterThan(1.01));

      // Пружина с перелётом: ширина проскакивает 44 и возвращается — пока
      // идёт переход, а не после него.
      var minW = double.infinity;
      for (var i = 0; i < 50 && _plates.evaluate().isNotEmpty; i++) {
        final w = _plateRect(t).width;
        if (w < minW) minW = w;
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(minW, lessThan(44 - 2));

      await t.pumpAndSettle();
      expect(_plates, findsNothing);
      expect(_opacity(t, 'B'), 1);

      // Назад — тот же переход в обратную сторону.
      nav.currentState!.pop();
      await t.pump();
      await t.pump();
      expect(_plates, findsOneWidget);
      await t.pumpAndSettle();
      expect(_plates, findsNothing);
      expect(_opacity(t, 'A'), 1);
      expect(t.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('свайп назад: острова идут за пальцем, отпустил — пружина',
      (t) async {
    final nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        navigatorObservers: [IslandMorph()],
        home: _page(_island('A', 120)),
      ),
    );
    nav.currentState!.push(
      CupertinoPageRoute<void>(builder: (_) => _page(_island('B', 44))),
    );
    await t.pumpAndSettle();
    final g = await t.startGesture(const Offset(5, 300));
    await g.moveBy(const Offset(40, 0));
    await t.pump();
    await g.moveBy(const Offset(160, 0));
    await t.pump();
    expect(_plates, findsOneWidget);
    final mid = _plateRect(t).width;
    // Пол-экрана пальцем — пластина между 44 и 120.
    expect(mid, greaterThan(50));
    expect(mid, lessThan(115));
    await g.moveBy(const Offset(300, 0));
    await g.up();
    await t.pumpAndSettle();
    expect(_plates, findsNothing);
    expect(find.text('B'), findsNothing);
    expect(_opacity(t, 'A'), 1);
    expect(t.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('остров выключенного раздела не взлетает', (t) async {
    final nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        navigatorObservers: [IslandMorph()],
        home: _page(_island('A', 120, enabled: false)),
      ),
    );
    nav.currentState!.push(
      CupertinoPageRoute<void>(builder: (_) => _page(_island('B', 44))),
    );
    await t.pump();
    await t.pump();
    expect(_plates, findsNothing);
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    'свой профиль → Чаты: средний остров без пары «булькает» вместе с соседями',
    (t) async {
      late BuildContext ctx;
      var tab = HomeTab.profile;
      late StateSetter setTab;
      Widget center() => IslandHero(
        tag: 'top.center',
        radius: 22,
        tab: HomeTab.chats,
        plate: (c) => SizedBox(height: 44, child: c),
        child: const SizedBox(
          width: 90,
          height: 44,
          child: Center(child: Text('C')),
        ),
      );
      await t.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              ctx = context;
              setTab = setState;
              return Stack(
                children: [
                  Opacity(
                    opacity: tab == HomeTab.chats ? 1 : 0,
                    child: Stack(
                      children: [
                        _page(_island('A', 120, tab: HomeTab.chats)),
                        Padding(
                          padding: const EdgeInsets.only(top: 50),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: center(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Opacity(
                    opacity: tab == HomeTab.profile ? 1 : 0,
                    child: _page(_island('B', 140, tab: HomeTab.profile)),
                  ),
                ],
              );
            },
          ),
        ),
      );
      // Туда (Чаты → профиль): средний уходит со своим слоем, без «булька».
      setTab(() => tab = HomeTab.chats);
      await t.pump();
      setTab(() => tab = HomeTab.profile);
      IslandMorph.morphTabs(ctx, from: HomeTab.chats, to: HomeTab.profile);
      await t.pump();
      await t.pump();
      expect(_plates, findsOneWidget);
      expect(find.byType(IslandPopPlate), findsNothing);
      await t.pumpAndSettle();
      // Обратно (профиль → Чаты): средний «булькает» на месте.
      setTab(() => tab = HomeTab.chats);
      IslandMorph.morphTabs(ctx, from: HomeTab.profile, to: HomeTab.chats);
      await t.pump();
      await t.pump();
      expect(_plates, findsOneWidget);
      expect(find.byType(IslandPopPlate), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(IslandPopPlate),
          matching: find.text('C'),
        ),
        findsOneWidget,
      );
      // Сам остров спрятан на время «булька».
      expect(
        t
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.text('C').first,
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity,
        0,
      );
      await t.pumpAndSettle();
      expect(find.byType(IslandPopPlate), findsNothing);
      expect(
        t
            .widget<Opacity>(
              find
                  .ancestor(of: find.text('C'), matching: find.byType(Opacity))
                  .first,
            )
            .opacity,
        1,
      );
      expect(t.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('смена раздела главной: острова перетекают на месте', (t) async {
    late BuildContext ctx;
    var tab = HomeTab.chats;
    late StateSetter setTab;
    await t.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            ctx = context;
            setTab = setState;
            return Stack(
              children: [
                Opacity(
                  opacity: tab == HomeTab.chats ? 1 : 0,
                  child: _page(_island('A', 120, tab: HomeTab.chats)),
                ),
                Opacity(
                  opacity: tab == HomeTab.profile ? 1 : 0,
                  child: _page(_island('B', 140, tab: HomeTab.profile)),
                ),
              ],
            );
          },
        ),
      ),
    );
    setTab(() => tab = HomeTab.profile);
    IslandMorph.morphTabs(ctx, from: HomeTab.chats, to: HomeTab.profile);
    await t.pump();
    await t.pump();
    expect(_plates, findsOneWidget);
    // Новая смена посреди перехода — без ошибок.
    setTab(() => tab = HomeTab.chats);
    IslandMorph.morphTabs(ctx, from: HomeTab.profile, to: HomeTab.chats);
    await t.pump();
    await t.pump();
    expect(_plates, findsOneWidget);
    await t.pumpAndSettle();
    expect(_plates, findsNothing);
    expect(_opacity(t, 'A'), 1);
    expect(t.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    'Android («желейный»): острова перетекают, в полёте — тот же матовый '
    'остров (без смены материала в конце)',
    (t) async {
      final nav = GlobalKey<NavigatorState>();
      await t.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          navigatorObservers: [IslandMorph()],
          home: _page(_island('A', 120)),
        ),
      );
      expect(islandHeroActive, isTrue);
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => _page(_island('B', 44))),
      );
      await t.pump();
      await t.pump();
      expect(_plates, findsOneWidget);
      final plate = t.widget<FrostedHeaderIsland>(
        find.descendant(of: _plates, matching: find.byType(FrostedHeaderIsland)),
      );
      expect(plate.forceMatte, isTrue);
      await t.pumpAndSettle();
      expect(_plates, findsNothing);
      expect(_opacity(t, 'B'), 1);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android: профиль (раскрытие кругом) — острова перетекают туда и обратно',
    (t) async {
      final nav = GlobalKey<NavigatorState>();
      await t.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          navigatorObservers: [IslandMorph()],
          home: _page(_island('A', 120)),
        ),
      );
      nav.currentState!.push(
        AvatarBridgeRoute<void>(builder: (_) => _page(_island('B', 44))),
      );
      await t.pump();
      await t.pump();
      expect(_plates, findsOneWidget);
      await t.pumpAndSettle();
      expect(_plates, findsNothing);
      nav.currentState!.pop();
      await t.pump();
      await t.pump();
      expect(_plates, findsOneWidget);
      await t.pumpAndSettle();
      expect(_plates, findsNothing);
      expect(_opacity(t, 'A'), 1);
      expect(t.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('место острова «в покое» не видит масштаба перехода', (t) async {
    final box = GlobalKey();
    final root = GlobalKey();
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          key: root,
          children: [
            TransitionTransform.translate(
              offset: const Offset(10, 0),
              child: TransitionTransform.scale(
                scale: 0.9,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(key: box, width: 100, height: 44),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final rect = islandRestRect(
      box.currentContext!.findRenderObject()! as RenderBox,
      root.currentContext!.findRenderObject()!,
    );
    expect(rect, const Rect.fromLTWH(0, 0, 100, 44));
    // Рисуется при этом сдвинутым и уменьшенным.
    expect(t.getRect(find.byKey(box)).width, closeTo(90, 0.01));
  });

  testWidgets('компьютер: острова — без перехода', (t) async {
    final nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        navigatorObservers: [IslandMorph()],
        home: _page(_island('A', 120)),
      ),
    );
    expect(islandHeroActive, isFalse);
    nav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => _page(_island('B', 44))),
    );
    await t.pump();
    await t.pump();
    expect(_plates, findsNothing);
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  test('🔴 сторож: главная, чат, профили и приложение связаны', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    for (final tag in ['top.leading', 'top.center', 'top.trailing']) {
      expect(chat, contains("heroTag: '$tag',"));
    }
    final chats = File('lib/ui/chats_screen.dart').readAsStringSync();
    expect(chats, contains("tag: 'top.center',"));
    expect(chats, contains('enabled: home.tab == HomeTab.chats,'));
    final peer = File('lib/ui/contact_details_screen.dart').readAsStringSync();
    expect(peer, contains("heroTag: 'top.leading',"));
    expect(peer, contains("heroTag: 'top.trailing',"));
    final profile = File('lib/ui/profile_screen.dart').readAsStringSync();
    expect(profile, contains("id: 'top.leading',"));
    expect(profile, contains("id: 'top.trailing',"));
    expect(profile, contains('canFly: _islandVisible,'));
    final shell = File('lib/ui/app_shell.dart').readAsStringSync();
    expect(
      shell,
      contains('IslandMorph.morphTabs(context, from: fromHome, to: _homeTab);'),
    );
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('IslandMorph.instance'));
  });

  test('🔴 сторож: пластина перетекает в материал острова, куда летит', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    // Шапка чата матовая и при жидком стекле — переход знает об этом.
    expect(chat, contains('matte: true,'));
    final hero = File('lib/ui/motion/island_hero.dart').readAsStringSync();
    expect(hero, contains('pair.fromMatte ? 1.0 : 0.0'));
    expect(hero, contains('forceMatte: true,'));
    // Без Opacity вокруг размытия: вуаль растёт радиусом и заливкой.
    expect(hero, contains('sigmaX: 24 * matte,'));
  });

  testWidgets(
    'возврат из профиля: средний остров без пары разворачивается из '
    'аватара сразу, вместе с остальными островами',
    (t) async {
      final nav = GlobalKey<NavigatorState>();
      Widget center() => IslandHero(
        tag: 'top.center',
        radius: 22,
        unfoldOnReturn: true,
        plate: (c) => Container(color: Colors.white24, child: c),
        child: const SizedBox(
          width: 200,
          height: 44,
          child: Center(child: Text('C')),
        ),
      );
      await t.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          navigatorObservers: [IslandMorph()],
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.only(top: 50, left: 60),
              child: Align(alignment: Alignment.topLeft, child: center()),
            ),
          ),
        ),
      );
      final full = t.getRect(find.byType(IslandSlot));
      nav.currentState!.push(
        CupertinoPageRoute<void>(builder: (_) => _page(_island('B', 44))),
      );
      await t.pumpAndSettle();
      nav.currentState!.pop();
      await t.pump();
      await t.pump();
      // Сразу вместе с остальными: остров спрятан, пластина уже растёт из
      // круга у аватара, а сам аватар в ней не рисуется (его несёт Hero).
      expect(IslandMorph.unfolding, isTrue);
      expect(_opacity(t, 'C'), 0);
      expect(find.byType(IslandUnfoldPlate), findsOneWidget);
      final scope = t.widget<IslandUnfoldScope>(find.byType(IslandUnfoldScope));
      expect(scope.hidesAvatar, isTrue);
      double width() => t
          .getRect(
            find.descendant(
              of: find.byType(IslandUnfoldPlate),
              matching: find.byType(CapsulePulse),
            ),
          )
          .width;
      expect(width(), lessThan(60));
      await t.pump(const Duration(milliseconds: 120));
      final mid = width();
      expect(mid, greaterThan(60));
      expect(mid, lessThan(full.width + 20));
      await t.pumpAndSettle();
      expect(find.byType(IslandUnfoldPlate), findsNothing);
      expect(IslandMorph.unfolding, isFalse);
      expect(_opacity(t, 'C'), 1);
      expect(t.getRect(find.byType(IslandSlot)), full);
      expect(t.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('Чаты ⇄ Комнаты: ряд листается, острова не взлетают', (t) async {
    late BuildContext ctx;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            ctx = context;
            return Stack(
              children: [
                _page(_island('A', 120, tab: HomeTab.chats)),
                _page(_island('R', 140, tab: HomeTab.rooms)),
              ],
            );
          },
        ),
      ),
    );
    IslandMorph.morphTabs(ctx, from: HomeTab.chats, to: HomeTab.rooms);
    await t.pump();
    await t.pump();
    expect(_plates, findsNothing);
    IslandMorph.morphTabs(ctx, from: HomeTab.rooms, to: HomeTab.profile);
    await t.pump();
    await t.pump();
    expect(_plates, findsNothing); // у «Профиля» здесь острова нет
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  test('🔴 сторож: комнаты связаны, средний остров чата разворачивается', () {
    final islands = File(
      'lib/ui/widgets/morphing_selection_islands.dart',
    ).readAsStringSync();
    for (final id in ['top.leading', 'top.center', 'top.trailing']) {
      expect(islands, contains("id: '$id',"));
    }
    expect(islands, contains('if (tab == null) return child;'));
    final rooms = File('lib/ui/groups_screen.dart').readAsStringSync();
    expect(rooms, contains('heroTab: home != null ? HomeTab.rooms : null,'));
    expect(rooms, contains('heroEnabled: home?.tab == HomeTab.rooms,'));
    final details = File('lib/ui/room_details_screen.dart').readAsStringSync();
    expect(details, contains("heroTag: 'top.leading',"));
    expect(details, contains("heroTag: 'top.trailing',"));
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, contains("unfoldOnReturn: heroTag == 'top.center',"));
    // Контакты — без перетекания (heroTab не задан).
    final contacts = File('lib/ui/contacts_screen.dart').readAsStringSync();
    expect(contacts, isNot(contains('heroTab:')));
  });

  // «Три точки» комнаты пропадали при возврате из профиля (04.12.2026):
  // GlobalKey кнопки попадал в копию острова на пластине перехода, и Flutter
  // переносил кнопку из шапки в пластину и обратно.
  testWidgets('копия острова в полёте — без GlobalKey, настоящая — с ним', (
    t,
  ) async {
    final key = GlobalKey();
    Key? real;
    Key? copy;
    await t.pumpWidget(
      Column(
        children: [
          Builder(
            builder: (c) {
              real = IslandFlightCopy.keyFor(c, key);
              return const SizedBox();
            },
          ),
          IslandFlightCopy(
            child: Builder(
              builder: (c) {
                copy = IslandFlightCopy.keyFor(c, key);
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
    expect(real, same(key));
    expect(copy, isNull);
  });

  test('🔴 сторож: пластина несёт копию под IslandFlightCopy', () {
    final hero = File('lib/ui/motion/island_hero.dart').readAsStringSync();
    expect(hero, contains('IslandFlightCopy(\n      child: Padding(padding: widget.padding'));
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, contains('key: IslandFlightCopy.keyFor('));
    expect(chat, isNot(contains('key: _roomMenuButtonKey,')));
  });

  testWidgets(
    'полоса без пары (папки, темы) на открывающейся странице стоит на месте '
    'и «булькает» пружиной с перелётом; при возврате — под уходящей',
    (t) async {
      final nav = GlobalKey<NavigatorState>();
      Widget strip(String label) => IslandSlot(
        id: kIslandStripSlotId,
        radius: 0,
        popIn: true,
        flight: SizedBox(width: 300, height: 34, child: Text(label)),
        child: SizedBox(width: 300, height: 34, child: Text(label)),
      );
      Widget withStrip(String island, String label) => Scaffold(
        body: Padding(
          padding: const EdgeInsets.only(top: 50, right: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [_island(island, 120), strip(label)],
          ),
        ),
      );
      await t.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          navigatorObservers: [IslandMorph()],
          home: withStrip('A', 'S1'),
        ),
      );
      final rest = t.getRect(find.text('S1'));
      nav.currentState!.push(
        CupertinoPageRoute<void>(builder: (_) => _page(_island('B', 44))),
      );
      await t.pumpAndSettle();
      // Полосы на уходящей странице нет «булька»: только на открывающейся.
      expect(find.byType(IslandPopPlate), findsNothing);

      nav.currentState!.pop();
      await t.pump();
      await t.pump();
      final pops = find.byType(IslandPopPlate);
      expect(pops, findsOneWidget);
      // Под уходящей страницей: в слоях навигатора копия полосы идёт
      // раньше (ниже) страницы с «B».
      final order = find
          .byWidgetPredicate(
            (w) => w is IslandPopPlate || (w is Text && w.data == 'B'),
          )
          .evaluate()
          .toList();
      expect(order.first.widget, isA<IslandPopPlate>());
      // Настоящая полоса спрятана, копия — на месте «в покое».
      expect(_opacity(t, 'S1'), 0);
      final plate = find.descendant(
        of: pops,
        matching: find.byType(SizedBox),
      ).first;
      expect(t.getRect(plate).center.dx, closeTo(rest.center.dx, 1));
      // Пружина: из сжатой — с перелётом за 1.
      var minS = double.infinity;
      var maxS = 0.0;
      for (var i = 0; i < 60 && pops.evaluate().isNotEmpty; i++) {
        final w = t.getRect(find.descendant(of: pops, matching: find.text('S1'))).width;
        final sc = w / rest.width;
        if (sc < minS) minS = sc;
        if (sc > maxS) maxS = sc;
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(minS, lessThan(0.95));
      expect(maxS, greaterThan(1.005));
      await t.pumpAndSettle();
      expect(pops, findsNothing);
      expect(_opacity(t, 'S1'), 1);
      expect(t.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  test('🔴 сторож: полосы папок и тем «булькают» при переходе', () {
    final chats = File('lib/ui/chats_screen.dart').readAsStringSync();
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    for (final src in [chats, chat]) {
      expect(src, contains('id: kIslandStripSlotId,'));
      expect(src, contains('popIn: true,'));
    }
    expect(kIslandStripPop, isTrue);
  });
}
