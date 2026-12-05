// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
//
// Мини-галерея (kPerfLazyGallery): те же места плиток, что у прежнего
// GridView(shrinkWrap), но строятся только плитки рядом с экраном.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/widgets/lazy_inline_grid.dart';

const _pad = EdgeInsets.fromLTRB(12, 10, 12, 12);

Widget _page({required bool lazy, required int count, TextDirection dir = TextDirection.ltr}) {
  Widget cell(BuildContext _, int i) =>
      SizedBox.expand(key: ValueKey('c$i'), child: const ColoredBox(color: Color(0xFF336699)));
  final grid = lazy
      ? LazyInlineGrid(padding: _pad, itemCount: count, itemBuilder: cell)
      : GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: _pad,
          itemCount: count,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemBuilder: cell,
        );
  return MaterialApp(
    home: Directionality(
      textDirection: dir,
      child: Scaffold(
        body: ListView(
          children: [
            const SizedBox(height: 200, key: ValueKey('head')),
            grid,
            const SizedBox(height: 40, key: ValueKey('tail')),
          ],
        ),
      ),
    ),
  );
}

void main() {
  for (final dir in TextDirection.values) {
    testWidgets('места плиток и высота как у GridView ($dir)', (t) async {
      await t.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(_page(lazy: false, count: 10, dir: dir));
      final want = {
        for (var i = 0; i < 10; i++) i: t.getRect(find.byKey(ValueKey('c$i'))),
      };
      final tailWant = t.getRect(find.byKey(const ValueKey('tail')));
      await t.pumpWidget(_page(lazy: true, count: 10, dir: dir));
      await t.pump();
      for (var i = 0; i < 10; i++) {
        final got = t.getRect(find.byKey(ValueKey('c$i')));
        expect((got.left - want[i]!.left).abs(), lessThan(0.01), reason: 'x $i');
        expect((got.top - want[i]!.top).abs(), lessThan(0.01), reason: 'y $i');
        expect((got.width - want[i]!.width).abs(), lessThan(0.01));
      }
      expect(t.getRect(find.byKey(const ValueKey('tail'))).top,
          closeTo(tailWant.top, 0.01));
    });
  }

  testWidgets('🔴 120 плиток: строятся только у экрана, догружаются при листании',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(_page(lazy: true, count: 120));
    await t.pump();
    final built = find.byType(SizedBox).evaluate().where((e) {
      final k = e.widget.key;
      return k is ValueKey<String> && k.value.startsWith('c');
    }).length;
    expect(built, lessThan(60), reason: 'строит все 120 — не лениво');
    expect(find.byKey(const ValueKey('c0')), findsOneWidget);
    expect(find.byKey(const ValueKey('c119')), findsNothing);
    // Долистали до конца — последние плитки есть.
    await t.drag(find.byType(ListView), const Offset(0, -6000));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('c119')), findsOneWidget);
    expect(find.byKey(const ValueKey('c0')), findsNothing);
  });
}
