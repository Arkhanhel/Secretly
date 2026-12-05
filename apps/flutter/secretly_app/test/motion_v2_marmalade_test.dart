// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Движение v2, «Мармелад» (03.12.2026): живые значки нижней панели, шапка
// ряда Чаты | Комнаты стоит при листании, квадратные кнопки скрепки.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:secretly_app/ui/chat/attach_chip_strip.dart';
import 'package:secretly_app/ui/home/home_islands.dart';
import 'package:secretly_app/ui/home/home_shell_scope.dart';
import 'package:secretly_app/ui/home/home_top_islands.dart';
import 'package:secretly_app/ui/motion/marmalade_icons.dart';
import 'package:secretly_app/ui/motion/press_feedback.dart';
import 'package:secretly_app/ui/widgets/frosted_header_island.dart';
import 'package:secretly_app/ui/shared_audio_controls.dart' show sharedTopIslandsHeight;

Widget _app(Widget child, {bool reduce = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduce),
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  test('контур SVG: дуги, кривые, относительные команды', () {
    // Окружность двумя дугами — как circ() макета.
    final c = marmaladePath('M10 14a4 4 0 1 0 8 0a4 4 0 1 0 -8 0Z');
    final b = c.getBounds();
    expect(b.left, closeTo(10, 0.01));
    expect(b.right, closeTo(18, 0.01));
    expect(b.top, closeTo(10, 0.05));
    expect(b.bottom, closeTo(18, 0.05));
    // Слитные числа «1.2.4» и «-.3», S после C.
    final p = marmaladePath('M1 1h2.4.6v-.5s1 1 2 2z');
    // h2.4 → 3,4; повтор .6 → 4; s… 2 2 → 6.
    expect(p.getBounds().right, closeTo(6, 0.01));
    expect(p.getBounds().bottom, closeTo(2.5, 0.01));
    // Кривые сердца из макета разбираются в замкнутый контур.
    final heart = marmaladePath(
      'M14 22.6s-8.4-5-8.4-11.1c0-2.7 2-4.9 4.6-4.9 1.6 0 3 .8 3.8 2.1.8-1.3 '
      '2.2-2.1 3.8-2.1 2.6 0 4.6 2.2 4.6 4.9 0 6.1-8.4 11.1-8.4 11.1z',
    );
    final hb = heart.getBounds();
    expect(hb.width, closeTo(16.8, 0.5));
    expect(heart.computeMetrics().single.isClosed, isTrue);
  });

  test('пружина: перелёт и покой у цели', () {
    final s = MarmaladeSpring(0, 0.4)..to(1);
    var peak = 0.0;
    for (var i = 0; i < 240 * 2; i++) {
      s.step(1 / 240);
      if (s.x > peak) peak = s.x;
    }
    expect(peak, greaterThan(1.02)); // отскок «Мармелада» заметен
    expect(peak, lessThan(1.4));
    expect(s.rest, isTrue);
    expect(s.x, closeTo(1, 1e-3));
  });

  testWidgets('раздел наливается и встаёт; кадры не идут в покое', (t) async {
    Widget at(bool on) => _app(
      MarmaladeIcon(
        MarmaladeKind.chats,
        size: 21,
        color: Colors.white,
        filled: on,
      ),
    );
    await t.pumpWidget(at(false));
    final st = t.state<MarmaladeIconState>(find.byType(MarmaladeIcon));
    expect(st.springs['fill']!.x, 0);
    expect(st.ticking, isFalse);
    await t.pumpWidget(at(true));
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 120));
    expect(st.ticking, isTrue);
    final mid = st.springs['fill']!.x;
    expect(mid, greaterThan(0.05));
    expect(mid, lessThan(1.2));
    // Подскок при наливе.
    expect(st.springs['pop']!.rest, isFalse);
    await t.pumpAndSettle();
    expect(st.springs['fill']!.x, closeTo(1, 1e-3));
    expect(st.ticking, isFalse);
  });

  testWidgets('Комнаты в поиске тают в крестик и обратно', (t) async {
    Widget at(bool x) => _app(
      MarmaladeIcon(
        MarmaladeKind.rooms,
        size: 21,
        color: Colors.white,
        cancel: x,
      ),
    );
    await t.pumpWidget(at(false));
    final st = t.state<MarmaladeIconState>(find.byType(MarmaladeIcon));
    await t.pumpWidget(at(true));
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 150));
    // Посреди превращения рисуется (со слиянием) без ошибок.
    expect(st.springs['x']!.x, inExclusiveRange(0.05, 1.3));
    expect(t.takeException(), isNull);
    await t.pumpAndSettle();
    expect(st.springs['x']!.x, closeTo(1, 1e-3));
  });

  testWidgets('«Уменьшить движение»: сразу конечное состояние', (t) async {
    Widget at(bool on) => _app(
      MarmaladeIcon(
        MarmaladeKind.plus,
        size: 26,
        color: Colors.white,
        open: on,
      ),
      reduce: true,
    );
    await t.pumpWidget(at(false));
    final st = t.state<MarmaladeIconState>(find.byType(MarmaladeIcon));
    await t.pumpWidget(at(true));
    expect(st.springs['a1']!.x, 1);
    expect(st.springs['a2']!.x, 1);
    expect(st.ticking, isFalse);
  });

  testWidgets('касание кнопки — «желе» и движение значка', (t) async {
    var taps = 0;
    await t.pumpWidget(
      _app(
        GestureDetector(
          onTap: () => taps++,
          child: MarmaladeTapArea(
            child: Container(
              width: 80,
              height: 80,
              color: Colors.black,
              alignment: Alignment.center,
              child: const MarmaladeIcon(
                MarmaladeKind.music,
                size: 24,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
    final st = t.state<MarmaladeIconState>(find.byType(MarmaladeIcon));
    // Касание у края кнопки, мимо самого значка, — значок всё равно живёт.
    await t.tapAt(t.getTopLeft(find.byType(Container)) + const Offset(6, 6));
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 60));
    expect(taps, 1);
    expect(st.springs['j']!.x, lessThan(0.99));
    expect(st.springs['h']!.x, isNot(0));
    // Вторая нота отстаёт: толчок через 80 мс.
    expect(st.springs['b']!.x, 0);
    await t.pump(const Duration(milliseconds: 60));
    expect(st.springs['b']!.x, isNot(0));
    await t.pumpAndSettle();
    expect(st.springs['j']!.x, closeTo(1, 1e-3));
    // Протяжка пальца — не касание.
    await t.dragFrom(t.getCenter(find.byType(Container)), const Offset(40, 0));
    await t.pump(const Duration(milliseconds: 16));
    expect(st.springs['j']!.rest, isTrue);
  });

  testWidgets('шапка ряда стоит при листании, видна одна', (t) async {
    final islands = HomeIslandsController();
    addTearDown(islands.dispose);
    final page = PageController();
    addTearDown(page.dispose);
    PreferredSizeWidget bar(String s) => AppBar(title: Text(s));
    await t.pumpWidget(
      MaterialApp(
        home: HomeShellScope(
          tab: HomeTab.chats,
          select: (_) {},
          islands: islands,
          rowTitles: const ['Чаты', 'Комнаты'],
          child: PageView(
            controller: page,
            children: [
              Scaffold(appBar: HomeRowHeader(page: 0, child: bar('A'))),
              Scaffold(appBar: HomeRowHeader(page: 1, child: bar('B'))),
            ],
          ),
        ),
      ),
    );
    double opacityOf(String s) => t
        .widget<Opacity>(
          find
              .ancestor(
                of: find.text(s, skipOffstage: false),
                matching: find.byType(Opacity, skipOffstage: false),
              )
              .first,
        )
        .opacity;
    expect(opacityOf('A'), 1);
    final ax = t.getTopLeft(find.byType(AppBar).first).dx;
    // Палец посреди свайпа.
    page.jumpTo(page.position.viewportDimension * 0.4);
    await t.pump();
    expect(opacityOf('A'), 0);
    expect(opacityOf('B'), 1);
    final bBar = find.ancestor(of: find.text('B'), matching: find.byType(AppBar));
    expect(t.getTopLeft(bBar).dx, closeTo(ax, 0.01));
    // 🔴 Последние доли пикселя у Чатов: страница Комнат ещё в ряду, но
    // видна строго одна шапка — двойное стекло «моргало».
    page.jumpTo(kHomeRowHandoffPx * 0.6);
    await t.pump();
    // (страница Комнат может уже выпасть из ряда — тогда видна шапка Чатов)
    expect(opacityOf('A'), 1);
    if (find.text('B', skipOffstage: false).evaluate().isNotEmpty) {
      expect(opacityOf('B'), 0);
    }
    page.jumpTo(kHomeRowHandoffPx * 1.6);
    await t.pump();
    expect(opacityOf('A') + opacityOf('B'), 1);
    expect(opacityOf('B'), 1);
    // На Комнатах в покое — шапка на своём месте.
    page.jumpTo(page.position.viewportDimension);
    await t.pump();
    expect(t.getTopLeft(bBar).dx, closeTo(0, 0.01));
  });

  testWidgets('название ряда: одна ширина, слово катится за пальцем', (
    t,
  ) async {
    final page = PageController();
    addTearDown(page.dispose);
    const style = TextStyle(fontSize: 16);
    Widget title() => const Align(
      alignment: Alignment.topCenter,
      child: HomeRowTitle(
        titles: ['Чаты', 'Комнаты'],
        style: style,
        scaler: TextScaler.noScaling,
      ),
    );
    await t.pumpWidget(
      MaterialApp(
        home: PageView(controller: page, children: [title(), title()]),
      ),
    );
    final w0 = t.getSize(find.byType(HomeRowTitle).first).width;
    final wLong = t.getSize(find.text('Комнаты').first).width;
    expect(w0, closeTo(wLong, 0.01));
    Opacity op(String s) => t.widget<Opacity>(
      find.ancestor(of: find.text(s).first, matching: find.byType(Opacity)).first,
    );
    expect(op('Чаты').opacity, 1);
    expect(op('Комнаты').opacity, 0);
    page.jumpTo(page.position.viewportDimension * 0.9);
    await t.pump();
    expect(op('Чаты').opacity, 0);
    expect(op('Комнаты').opacity, greaterThan(0.9));
  });

  testWidgets('скрепка: квадратные кнопки, капля перетекает', (t) async {
    Widget at(int sel, int n, double width) => _app(
      SizedBox(
        width: width,
        child: AttachChipStrip(
          selected: sel,
          actionTop: Colors.blue,
          actionBottom: Colors.cyan,
          items: [
            for (var i = 0; i < n; i++)
              AttachChipItem(
                kind: MarmaladeKind.values[5 + i],
                label: 'L$i',
                tab: i < 3,
                onTap: () {},
              ),
          ],
        ),
      ),
    );
    // Комната: 6 кнопок на 393-pt экране (ряд 369) — все квадратные, влезают.
    await t.pumpWidget(at(0, 6, 369));
    final r0 = t.getRect(find.byType(PressFeedback).first);
    expect(r0.width, closeTo(r0.height, 0.01));
    expect(r0.width, closeTo(attachChipSide(361, 6), 0.01));
    expect(r0.width, greaterThanOrEqualTo(52));
    // Личный чат: 3 кнопки по 58, по центру.
    await t.pumpWidget(at(0, 3, 369));
    final tiles = find.byType(PressFeedback);
    expect(t.getSize(tiles.first), const Size(58, 58));
    final left = t.getRect(tiles.first).left;
    final right = t.getRect(tiles.last).right;
    final box = t.getRect(find.byType(AttachChipStrip));
    expect(left - box.left, closeTo(box.right - right, 0.5));
    // 🔴 Без матовой подложки у кнопок: в ряду только капля выбора.
    final fills = find.descendant(
      of: find.byType(AttachChipStrip),
      matching: find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).color != null,
      ),
    );
    expect(fills, findsNothing);
    // 🔴 Свободное место — остров по кнопкам: 3 × 58 + 2 × 4 + 2 × 4.
    await t.pumpWidget(_app(Center(
      child: AttachChipStrip(
        selected: 0,
        actionTop: Colors.blue,
        actionBottom: Colors.cyan,
        items: [
          for (var i = 0; i < 3; i++)
            AttachChipItem(
              kind: MarmaladeKind.values[5 + i],
              label: 'L$i',
              tab: true,
              onTap: () {},
            ),
        ],
      ),
    )));
    expect(t.getSize(find.byType(AttachChipStrip)), const Size(190, 66));
    // Выбор «Файл»: капля идёт и встаёт под второй кнопкой.
    await t.pumpWidget(at(1, 3, 369));
    await t.pumpAndSettle();
    final pill = find.descendant(
      of: find.byType(AttachChipStrip),
      matching: find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).gradient != null,
      ),
    );
    expect(
      t.getCenter(pill).dx,
      closeTo(t.getCenter(tiles.at(1)).dx, 0.5),
    );
  });

  test('размеры островов как у Telegram: 44 сверху, 54/58 снизу', () {
    expect(kTopIslandHeight, 44);
    expect(kTopIslandRadius, 22);
    // Центр островка шапки на прежнем месте: 4 + 2 + 22 = 28.
    expect(4 + kTopIslandInset + kTopIslandHeight / 2, 28);
    final g = HomeIslandsGeometry.forWidth(393);
    expect(g.size, closeTo(54, 1e-9));
    expect(g.tabsHeight, closeTo(58, 1e-9));
    expect(g.knobHeight, closeTo(48, 1e-9));
    // Зазор между островами — от размера, сжимается вместе с ними.
    expect(g.gap, closeTo(54 * 10 / 58, 1e-9));
    // Широкий Android не раздувает острова.
    expect(HomeIslandsGeometry.forWidth(411).size, 56);
    expect(HomeIslandsGeometry.forWidth(320).size, closeTo(46, 1e-9));
  });

  test('🔴 сторож: острова под шапкой не съезжают (зазор 4 pt)', () {
    for (final f in ['lib/ui/chats_screen.dart', 'lib/ui/groups_screen.dart']) {
      final src = File(f).readAsStringSync();
      expect(src, contains('media.padding.top + kToolbarHeight - kTopIslandInset'));
      expect(src, contains('EdgeInsets.fromLTRB(8, 4 + kTopIslandInset, 8, 0)'));
    }
  });

  test('🔴 сторож: все верхние острова и «назад» — из kTopIsland*', () {
    // Чат, профили, Premium, настройки Android: ни одного острова шапки
    // с зашитыми 48/24 — иначе один экран выпадет из системы 44.
    final files = {
      'lib/ui/chat_screen.dart': [
        'static double get _kHeaderIslandHeight => kTopIslandHeight;',
        'final chatToolbarHeight = motionV2Active ? kToolbarHeight : 64.0;',
        'leadingWidth: isRequest ? null : 12 + _kHeaderIslandHeight,',
        'offset: Offset(0, -kTopIslandInset),',
        '? _headerBottomHeight() - kTopIslandInset',
      ],
      'lib/ui/contact_details_screen.dart': [
        'leadingWidth: 16 + kTopIslandHeight,',
        '(kToolbarHeight - kTopIslandHeight) / 2',
      ],
      'lib/ui/room_details_screen.dart': [
        'leadingWidth: 16 + kTopIslandHeight,',
        '(kToolbarHeight - kTopIslandHeight) / 2',
      ],
      'lib/ui/premium/premium_hub_screen.dart': [
        'top: pad.top + 4 + kTopIslandInset,',
      ],
      'lib/ui/settings_screen.dart': [
        'padding: EdgeInsets.fromLTRB(8, 4 + kTopIslandInset, 8, 0),',
      ],
    };
    final stale = RegExp(r'radius: 24,\s*\n\s*height: 48,');
    for (final e in files.entries) {
      final src = File(e.key).readAsStringSync();
      for (final needle in e.value) {
        expect(src, contains(needle), reason: '${e.key}: $needle');
      }
      expect(stale.hasMatch(src), isFalse, reason: e.key);
    }
    // Центр острова в полосе 56 — там же, где у главной: 4 + inset + h/2.
    expect((kToolbarHeight - kTopIslandHeight) / 2, 4 + kTopIslandInset);
  });

  test('🔴 сторож: «Мармелад» подключён под v2, прежнее — вне v2', () {
    final isl = File('lib/ui/home/home_islands.dart').readAsStringSync();
    expect(isl, contains('glyph: v2 ? MarmaladeKind.chats : null'));
    expect(isl, contains('glyph: v2 ? MarmaladeKind.rooms : null'));
    expect(isl, contains('final shapeCurve = v2 ? Springs.island.curve'));
    final top = File('lib/ui/home/home_top_islands.dart').readAsStringSync();
    expect(top, contains('MarmaladeKind.plus'));
    expect(top, contains('MarmaladeKind.contacts'));
    expect(top, contains('MarmaladeKind.chevron'));
    final chats = File('lib/ui/chats_screen.dart').readAsStringSync();
    expect(chats, contains('appBar: HomeRowHeader(page: 0, child: buildAppBar())'));
    final rooms = File('lib/ui/groups_screen.dart').readAsStringSync();
    expect(rooms, contains('appBar: HomeRowHeader(page: 1, child: buildAppBar())'));
    final sheet =
        File('lib/ui/chat_attachment_picker_sheet.dart').readAsStringSync();
    expect(sheet, contains('child: motionV2Active\n'
        '                ? _buildChipStripV2(actionTop, actionBottom)'));
    // Фото до низа (без серой полосы), остров категорий — по кнопкам.
    expect(sheet, contains('bottom: !motionV2Active,'));
    final audio = File('lib/ui/shared_audio_controls.dart').readAsStringSync();
    expect(audio, contains('double get sharedTopIslandsTopGap => motionV2Active ? 0 : 8;'));
    expect(chats, contains('motionV2Active ? 40 + 4 : 40 + 2 + 6;'));
    expect(chats, contains('? const EdgeInsets.symmetric(horizontal: 10)'));
  });
  test('🔴 сторож 03.12: зазор папки↔плеер, капсула закреплённых, блики ввода', () {
    final audio = File('lib/ui/shared_audio_controls.dart').readAsStringSync();
    // Под островом папок — тот же видимый зазор, что шапка↔папки.
    expect(audio, contains('double get sharedTopIslandsUnderFoldersGap => motionV2Active ? 4 : 0;'));
    expect(audio, contains('sharedTopIslandsTopGap + extraTopGap,'));
    expect(audio, contains('var h = sharedTopIslandsTopGap + extraTopGap + 6.0'));
    final chats = File('lib/ui/chats_screen.dart').readAsStringSync();
    expect(
      'extraTopGap: controller.customChatFolders.isNotEmpty'.allMatches(chats).length,
      2,
      reason: 'острова и резерв под ними должны сдвигаться одинаково',
    );
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, contains('double get _chatIslandRadius => motionV2Active ? 22 : _kChatIslandRadius;'));
    expect(chat, contains('final radius = motionV2Active\n        ? _kChatPinnedIslandHeight / 2'));
    final drops = File('lib/ui/chat/composer_drops.dart').readAsStringSync();
    expect(drops, contains('foregroundPainter: GlassHighlightBorderPainter('));
    expect(drops, contains('if (s.dark) return glass;'));
  });

  test('зазор под папками считается в высоте островов', () {
    expect(sharedTopIslandsHeight(const ['a'], extraTopGap: 4) -
        sharedTopIslandsHeight(const ['a']), 4);
  });

  test('🔴 сторож 04.12: кнопка «К последним» — в своей группе размытия', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, contains('child: BackdropGroup(child: ComposerJumpDrop('),
        reason: 'в общей группе шапки её появление гасило размытие островов');
  });

  testWidgets('«назад» перетекает в «×» и обратно, потом кадры стоят', (t) async {
    Widget at(bool open) => _app(
      MarmaladeIcon(MarmaladeKind.back, size: 28, color: Colors.white, open: open),
    );
    await t.pumpWidget(at(false));
    final st = t.state<MarmaladeIconState>(find.byType(MarmaladeIcon));
    expect(st.ticking, isFalse);
    await t.pumpWidget(at(true));
    await t.pump(const Duration(milliseconds: 16));
    expect(st.ticking, isTrue);
    for (var i = 0; i < 150; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(st.springs['a1']!.x, closeTo(1, 1e-3));
    expect(st.springs['a2']!.x, closeTo(1, 1e-3));
    expect(st.ticking, isFalse);
  });

  testWidgets('крестик выделения рождается из «+» (animateIn)', (t) async {
    await t.pumpWidget(_app(const MarmaladeIcon(
      MarmaladeKind.plus,
      size: 26,
      color: Colors.white,
      open: true,
      animateIn: true,
    )));
    final st = t.state<MarmaladeIconState>(find.byType(MarmaladeIcon));
    expect(st.springs['a1']!.x, 0, reason: 'начинает с «+»');
    await t.pump(const Duration(milliseconds: 16));
    expect(st.ticking, isTrue);
    for (var i = 0; i < 150; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(st.springs['a1']!.x, closeTo(1, 1e-3));
    expect(st.ticking, isFalse);
  });

  testWidgets('animateIn при «меньше движения» — сразу на месте', (t) async {
    await t.pumpWidget(_app(
      const MarmaladeIcon(
        MarmaladeKind.back,
        size: 26,
        color: Colors.white,
        open: true,
        animateIn: true,
      ),
      reduce: true,
    ));
    await t.pump();
    final st = t.state<MarmaladeIconState>(find.byType(MarmaladeIcon));
    expect(st.springs['a1']!.x, 1);
    expect(st.ticking, isFalse);
  });

  test('🔴 сторож 04.12: папки и темы — стекло под пальцем, «Новая папка»', () {
    final strip = File('lib/ui/glass/glass_category_strip.dart').readAsStringSync();
    expect(strip, contains('final fallback = GlassTouch('));
    expect(strip, contains('? Springs.island.description'));
    expect(strip, contains('HapticFeedback.mediumImpact();'));
    final chats = File('lib/ui/chats_screen.dart').readAsStringSync();
    expect(chats, contains("Navigator.of(popupContext).pop('new')"));
    expect(chats, contains('onFolderLongPress(null);'));
    expect(chats, contains(': _moveSelectionToFolder,'));
  });
}
