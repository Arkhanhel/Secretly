// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 03.12.2026 (владелец): нижние капли чата «булькают» на нажатие; телефон
// открывает чат внизу (или с непрочитанного), без возврата к месту.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/motion/glass_touch.dart';

Matrix4 _m(WidgetTester t) => t
    .widget<Transform>(
      find.descendant(
        of: find.byType(GlassTouch),
        matching: find.byType(Transform),
      ).first,
    )
    .transform;

void main() {
  testWidgets('поле: вздувается и пружинит, за пальцем не тянется', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await t.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(),
        child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: GlassTouch(
            follow: false,
            sizeIncrease: 10,
            child: SizedBox(width: 300, height: 44, child: ColoredBox(color: Color(0xFF000000))),
          ),
        ),
      ),
      ),
    );
    final g = await t.startGesture(t.getCenter(find.byType(GlassTouch)));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(_m(t).getMaxScaleOnAxis(), greaterThan(1.01));
    // Палец повёл (выделение текста) — стекло опускается, а не тянется.
    await g.moveBy(const Offset(60, 0));
    await t.pumpAndSettle();
    final m = _m(t);
    expect(m.getMaxScaleOnAxis(), closeTo(1, 0.005));
    expect(m.getTranslation().x.abs(), lessThan(0.5));
    await g.up();
    await t.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  });

  test('🔴 сторож: капли поля ввода, открытие чата внизу', () {
    final drops = File('lib/ui/chat/composer_drops.dart').readAsStringSync();
    expect(drops, contains('bool get composerGlassPress => GlassTouch.active;'));
    // Поле, «+», «вниз» и капля действия — через стеклянное нажатие.
    expect('_glassPress('.allMatchesIn(drops), greaterThanOrEqualTo(6));
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    final open = chat.substring(
      chat.indexOf('Future<void> _resolveOpenPosition()'),
      chat.indexOf('Future<({String rowId, double dy})?> _readScrollAnchor()') > 0
          ? chat.length
          : chat.length,
    );
    final guard = open.indexOf('if (kOpenAtBottomOnPhones) return;');
    final read = open.indexOf('await _readScrollAnchor()');
    expect(guard, greaterThan(0));
    expect(read, greaterThan(guard));
    // Пока идёт запись, капля действия не вздувается за пальцем.
    expect(chat, contains('phase != VoicePhase.arming && phase != VoicePhase.holding'));
  });
}

extension on String {
  int allMatchesIn(String s) => RegExp(RegExp.escape(this)).allMatches(s).length;
}
