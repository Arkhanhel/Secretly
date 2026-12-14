// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// «Вздутые» кнопки под фото профиля (04.12.2026).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/widgets/puffy_island.dart';

/// Настоящие границы контура (getBounds учитывает опорные точки кривых).
Rect _bounds(Path path) {
  var r = Rect.zero;
  var first = true;
  for (final m in path.computeMetrics()) {
    for (var d = 0.0; d <= m.length; d += 0.25) {
      final p = m.getTangentForOffset(d)!.position;
      final pr = Rect.fromPoints(p, p);
      r = first ? pr : r.expandToInclude(pr);
      first = false;
    }
  }
  return r;
}

void main() {
  test('квадрат: вздут со всех сторон, середины краёв на границе', () {
    const rect = Rect.fromLTWH(0, 0, 72, 72);
    final path = puffyIslandPath(rect, sides: true);
    final b = _bounds(path);
    expect(b.top, closeTo(0, 0.01));
    expect(b.bottom, closeTo(72, 0.01));
    expect(b.left, closeTo(0, 0.01));
    expect(b.right, closeTo(72, 0.01));
    // Середины всех четырёх краёв — у самой границы.
    for (final o in const [
      Offset(36, 0.3),
      Offset(36, 71.7),
      Offset(0.3, 36),
      Offset(71.7, 36),
    ]) {
      expect(path.contains(o), isTrue, reason: '$o');
    }
    // У «плеч» края опущены на вздутие — и сверху, и сбоку.
    const s = kPuffyBulge + kPuffyRadius;
    expect(path.contains(const Offset(s, kPuffyBulge - 0.5)), isFalse);
    expect(path.contains(const Offset(s, kPuffyBulge + 0.5)), isTrue);
    expect(path.contains(const Offset(kPuffyBulge - 0.5, s)), isFalse);
    expect(path.contains(const Offset(kPuffyBulge + 0.5, s)), isTrue);
    expect(path.contains(const Offset(1, 1)), isFalse);
  });

  test('«подушка» по умолчанию — бока прямые, вздуты верх и низ', () {
    const rect = Rect.fromLTWH(0, 0, 100, 55);
    final path = puffyIslandPath(rect);
    final b = _bounds(path);
    expect(b.left, closeTo(0, 0.01));
    expect(b.top, closeTo(0, 0.01));
    expect(path.contains(const Offset(0.3, 27.5)), isTrue);
    expect(path.contains(const Offset(50, 0.3)), isTrue);
  });

  test('малый остров — без самопересечений и вывернутых углов', () {
    final path = puffyIslandPath(const Rect.fromLTWH(0, 0, 30, 20));
    final b = _bounds(path);
    expect(b.height, closeTo(20, 0.01));
    expect(path.contains(const Offset(15, 10)), isTrue);
  });

  testWidgets('остров рисуется в светлой и тёмной теме без ошибок', (t) async {
    for (final brightness in Brightness.values) {
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 100,
                child: ProfileActionIsland(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: profileActionShape,
                      onTap: () {},
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: kProfileActionVPad,
                        ),
                        child: Center(child: Text('Чат')),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Чат'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
  });

  test('🔴 сторож: кнопки трёх профилей на «вздутом» острове, ниже на 4 pt', () {
    expect(kPuffyActionIslands, isTrue);
    expect(kProfileActionVPad, 7);
    // Углы круглее (04.12.2026): 22 у широких, 20 и вздутие 2 у квадратов.
    expect(kPuffyRadius, kPuffySquareActions ? 20 : 22);
    expect(kPuffyBulge, kPuffySquareActions ? 2 : 3);
    // Квадраты владельцу не понравились (04.12.2026) — снова широкие,
    // вздутые сверху и снизу; шапка оставляет под ряд прежние 66.
    expect(kPuffySquareActions, isFalse);
    expect(kProfileActionRowReserve, 66);
    for (final f in [
      'lib/ui/profile_screen.dart',
      'lib/ui/contact_details_screen.dart',
      'lib/ui/room_details_screen.dart',
    ]) {
      final src = File(f).readAsStringSync();
      expect(src, isNot(contains('collapsedButtonsTop + 66')), reason: f);
      expect(src, contains('collapsedButtonsTop + kProfileActionRowReserve'), reason: f);
      expect(src, contains('mainAxisAlignment: MainAxisAlignment.center,'), reason: f);
    }
    for (final f in [
      'lib/ui/profile_screen.dart',
      'lib/ui/contact_details_screen.dart',
      'lib/ui/room_details_screen.dart',
    ]) {
      final s = File(f).readAsStringSync();
      expect(s, contains('PressFeedback(child: ProfileActionIsland('), reason: f);
      expect(s, contains('customBorder: profileActionShape'), reason: f);
      expect(s, contains('vertical: kProfileActionVPad'), reason: f);
    }
    // Уже и плотнее (04.12.2026): своя — не шире 100 с зазором 8, у
    // собеседника и комнаты — поле 20.
    expect(kOwnProfileActionWidth, 100);
    expect(kOwnProfileActionGap, 8);
    expect(kPeerProfileActionInset, 20);
    // iPhone с жидким стеклом — прежний ровный остров, «подушка» только в мате.
    final puffy = File('lib/ui/widgets/puffy_island.dart').readAsStringSync();
    expect(puffy, contains('if (!puffyProfileActionsActive) {'));
    expect(puffy, contains('kPuffyActionIslands &&\n    !liquidGlassIslandsEnabled &&'));
    // Android (06.12.2026, владелец): кнопки как на iPhone — ровный остров.
    expect(puffy, contains('const bool kPuffyOnAndroid = false;'));
    final own = File('lib/ui/profile_screen.dart').readAsStringSync();
    expect('_ownActionSlot('.allMatches(own).length, 4); // 3 места + объявление
    for (final f in [
      'lib/ui/contact_details_screen.dart',
      'lib/ui/room_details_screen.dart',
    ]) {
      expect(
        File(f).readAsStringSync(),
        contains('left: kPeerProfileActionInset'),
        reason: f,
      );
    }
  });
}
