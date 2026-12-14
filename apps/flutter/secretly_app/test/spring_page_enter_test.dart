// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
//
// Смена папки / темы: новая страница въезжает со стороны вкладки, прежняя
// (снимок) уезжает в другую сторону, обе на пружине с перелётом; в покое —
// без сдвига и без снимка. Блик Apple и
// «Серебристый» фон — на месте.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/app_backdrop.dart';
import 'package:secretly_app/ui/motion/spring_page_enter.dart';
import 'package:secretly_app/ui/widgets/frosted_header_island.dart';

Widget _app(int index) => MaterialApp(
  home: SpringPageEnter(
    index: index,
    child: const SizedBox(key: ValueKey('page'), width: 100, height: 100),
  ),
);

double _dx(WidgetTester t) =>
    t.getTopLeft(find.byKey(const ValueKey('page'))).dx;

void main() {
  testWidgets('въезд справа при росте номера, перелёт, покой на месте', (
    t,
  ) async {
    await t.pumpWidget(_app(0));
    final rest = _dx(t);
    await t.pumpWidget(_app(1));
    await t.pump(const Duration(milliseconds: 16));
    expect(_dx(t), greaterThan(rest + 50), reason: 'въезжает справа');
    var minDx = double.infinity;
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 16));
      if (_dx(t) < minDx) minDx = _dx(t);
    }
    expect(minDx, lessThan(rest - 5), reason: 'пружина перелетает — «бульк»');
    await t.pumpAndSettle();
    expect(_dx(t), rest);
    expect(find.byType(RawImage), findsNothing, reason: 'в покое снимка нет');
  });

  testWidgets('въезд слева при уменьшении номера', (t) async {
    await t.pumpWidget(_app(2));
    final rest = _dx(t);
    await t.pumpWidget(_app(1));
    await t.pump(const Duration(milliseconds: 16));
    expect(_dx(t), lessThan(rest - 50));
    await t.pumpAndSettle();
    expect(_dx(t), rest);
  });

  testWidgets('прежняя страница уезжает в другую сторону и отдаётся', (
    t,
  ) async {
    await t.pumpWidget(_app(0));
    await t.pumpWidget(_app(1));
    await t.pump(const Duration(milliseconds: 50));
    final img = find.byType(RawImage);
    if (img.evaluate().isNotEmpty) {
      // Снимок есть (в тестах toImageSync может не сработать) — он левее
      // экрана: уезжает влево, пока новая въезжает справа.
      expect(t.getTopLeft(img).dx, lessThan(0));
    }
    await t.pumpAndSettle();
    expect(find.byType(RawImage), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('прокрутка живой страницы переживает переход', (t) async {
    final sc = ScrollController();
    addTearDown(sc.dispose);
    Widget app(int i) => MaterialApp(
      home: SpringPageEnter(
        index: i,
        child: ListView.builder(
          controller: sc,
          itemCount: 100,
          itemBuilder: (_, n) => SizedBox(height: 50, child: Text('r$n')),
        ),
      ),
    );
    await t.pumpWidget(app(0));
    sc.jumpTo(300);
    await t.pump();
    await t.pumpWidget(app(1));
    await t.pump(const Duration(milliseconds: 30));
    expect(sc.positions.length, 1, reason: 'одна живая копия списка');
    await t.pumpAndSettle();
    expect(sc.offset, 300, reason: 'список не пересоздан');
  });

  test('«Серебристый» — допустимый фон, ровный, без пятен', () {
    expect(isValidAppBackdropId(kAppBackdropSilver), isTrue);
    final p = resolveAppBackdrop(kAppBackdropSilver)!;
    expect(isSilverBackdrop(p), isTrue);
    expect(p.blobs, isEmpty);
    expect(p.base(true), const Color(0xFF000000));
  });

  testWidgets('блик Apple рисуется в обеих темах', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: b),
          home: Center(
            child: SizedBox(
              width: 120,
              height: 44,
              child: Builder(builder: (c) => appleIslandSheen(c, 22)),
            ),
          ),
        ),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is AppleIslandSheenPainter,
        ),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    }
  });
}
