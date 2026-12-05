// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Движение v2, выделение в чате (02.12.2026): капсула шапки перетекает по
// ширине, кнопка в ряду появляется плавно, счётчик «Выбрано N» катится.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:secretly_app/ui/motion/cross_width.dart';
import 'package:secretly_app/ui/motion/lens_press.dart';
import 'package:secretly_app/ui/motion/rolling_text.dart';

Widget _wrap(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(child: child),
);

void main() {
  testWidgets('CrossWidth: ширина — lerp двух рядов, ряды прижаты вправо', (
    tester,
  ) async {
    Widget at(double t) => _wrap(
      CrossWidth(
        t: t,
        from: const SizedBox(width: 40, height: 20),
        to: const SizedBox(width: 120, height: 30),
      ),
    );
    await tester.pumpWidget(at(0));
    expect(tester.getSize(find.byType(CrossWidth)), const Size(40, 30));
    await tester.pumpWidget(at(0.5));
    expect(tester.getSize(find.byType(CrossWidth)).width, 80);
    await tester.pumpWidget(at(1));
    expect(tester.getSize(find.byType(CrossWidth)).width, 120);
    // Пружина выходит за край — ширина следует, но не уходит в минус.
    await tester.pumpWidget(at(-1));
    expect(tester.getSize(find.byType(CrossWidth)).width, 0);
    // Правые края рядов совпадают с правым краем капсулы.
    await tester.pumpWidget(at(0.5));
    final box = tester.getRect(find.byType(CrossWidth));
    for (final w in [40.0, 120.0]) {
      final r = tester.getRect(
        find.byWidgetPredicate((x) => x is SizedBox && x.width == w),
      );
      expect(r.right, box.right);
    }
  });

  testWidgets('GlassPresence: место кнопки растёт плавно, а не скачком', (
    tester,
  ) async {
    Widget at(bool v) => _wrap(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 48, height: 48),
          GlassPresence(
            visible: v,
            child: const SizedBox(width: 48, height: 48),
          ),
        ],
      ),
    );
    final row = find.byType(Row);
    await tester.pumpWidget(at(false));
    expect(tester.getSize(row).width, 48);
    await tester.pumpWidget(at(true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final mid = tester.getSize(row).width;
    expect(mid, greaterThan(48));
    expect(mid, lessThan(96));
    await tester.pumpAndSettle();
    expect(tester.getSize(row).width, 96);
    await tester.pumpWidget(at(false));
    await tester.pumpAndSettle();
    expect(tester.getSize(row).width, 48);
  });

  testWidgets('RollingText: слова стоят, катится только число', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const RollingText('Выбрано 9')));
    expect(find.text('Выбрано '), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    await tester.pumpWidget(_wrap(const RollingText('Выбрано 10')));
    await tester.pump(const Duration(milliseconds: 50));
    // На переходе видны оба числа: старое уезжает, новое приезжает.
    expect(find.text('9'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('Выбрано '), findsOneWidget);
    // Число выросло — новое приходит снизу (сдвиг вниз в начале).
    final y10 = tester.getRect(find.text('10')).top;
    final yHead = tester.getRect(find.text('Выбрано ')).top;
    expect(y10, greaterThan(yHead));
    await tester.pumpAndSettle();
    expect(find.text('9'), findsNothing);
    expect(tester.getRect(find.text('10')).top, yHead);
  });

  testWidgets('LensPress: палец вниз — капля вспухает, вверх — опускается', (
    tester,
  ) async {
    double last = -1;
    await tester.pumpWidget(
      _wrap(
        LensPress(
          child: const SizedBox(width: 100, height: 40),
          builder: (context, press, child) {
            last = press;
            return child;
          },
        ),
      ),
    );
    expect(last, 0);
    final g = await tester.startGesture(const Offset(400, 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(last, greaterThan(0.9));
    await g.up();
    await tester.pumpAndSettle();
    expect(last, closeTo(0, 0.01));
  });

  test('🔴 сторож: выделение в чате не двигает ленту (v2)', () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    // Отступ под полем ввода в выделении не падает до 20 на телефоне.
    expect(src, contains('_selectionMode && !motionV2Active\n                ? 20.0'));
    // Поле ввода в выделении и поиске уезжает, а не исчезает.
    expect(src, contains('final away = _selectionMode || _chatSearchOpen;'));
    // Пузырь при выделении только сдвигается при отрисовке, без перекладки.
    final i = src.indexOf('Widget _v2SelectionBody(');
    expect(i, greaterThan(0));
    final body = src.substring(i, i + 2200);
    expect(body, contains('Transform.translate('));
    // Строка во всю ширину: кружок не ложится на свой пузырь (03.12.2026).
    expect(body, contains('child: SizedBox(width: double.infinity, child: child)'));
    expect(body, isNot(contains('AnimatedContainer(')));
    // Ряды правого острова строятся вне покадрового builder.
    expect(src, contains('final actionsRowA = '));
    expect(src, contains('final identityLayer = '));
  });
}
