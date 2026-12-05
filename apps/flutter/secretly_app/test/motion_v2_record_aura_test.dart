// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Движение v2 (03.12.2026): аура записи — капли-волны от громкости;
// острова под шапкой появляются плавно и при закреплённом сообщении.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:secretly_app/ui/chat/record_aura.dart';
import 'package:secretly_app/ui/widgets/frosted_header_island.dart';

void main() {
  test('энергия: тишина — ноль, речь — размах, громко — потолок', () {
    expect(recordAuraEnergy(0), 0);
    expect(recordAuraEnergy(0.2), 0);
    final speech = recordAuraEnergy(0.6);
    expect(speech, greaterThan(0.4));
    expect(speech, lessThan(0.9));
    expect(recordAuraEnergy(0.85), 1);
    // Монотонно растёт.
    var prev = -1.0;
    for (var l = 0.0; l <= 1.0; l += 0.05) {
      final e = recordAuraEnergy(l);
      expect(e, greaterThanOrEqualTo(prev));
      prev = e;
    }
  });

  test('цвет: громче — светлее и с лёгким сдвигом тона, без скачка', () {
    const base = Color(0xFF3A8DFF);
    expect(recordAuraTint(base, 0), HSLColor.fromColor(base).toColor());
    final loud = HSLColor.fromColor(recordAuraTint(base, 1));
    final calm = HSLColor.fromColor(base);
    expect(loud.lightness, greaterThan(calm.lightness));
    final dh = (loud.hue - calm.hue).abs();
    expect(dh, greaterThan(5));
    expect(dh, lessThan(20));
  });

  test('нарастание быстрое, спад плавный', () {
    final a = RecordAura();
    for (var i = 0; i < 6; i++) {
      a.tick(1 / 60, 1, still: false);
    }
    // За 0,1 с громкости — больше 3/4 пути.
    expect(a.energy, greaterThan(0.75));
    for (var i = 0; i < 60; i++) {
      a.tick(1 / 60, 1, still: false);
    }
    for (var i = 0; i < 6; i++) {
      a.tick(1 / 60, 0, still: false);
    }
    // Через 0,1 с тишины — ещё больше половины: волна стихает, не обрывается.
    expect(a.energy, greaterThan(0.6));
  });

  test('капля — замкнутый плавный контур рядом с радиусом', () {
    final blob = RecordBlob(seed: 3);
    for (var i = 0; i < 30; i++) {
      blob.advance(1 / 60, speed: 2, turn: 1);
    }
    final b = blob.path(const Offset(100, 100), 40, 0.1).getBounds();
    expect(b.width, inInclusiveRange(40 * 2 * 0.85, 40 * 2 * 1.15));
    expect(b.center.dx, closeTo(100, 8));
    // Без колыхания — окружность: каждая точка контура на радиусе.
    final metric = blob.path(Offset.zero, 40, 0).computeMetrics().single;
    expect(metric.isClosed, isTrue);
    for (var d = 0.0; d < metric.length; d += metric.length / 64) {
      final p = metric.getTangentForOffset(d)!.position;
      expect(p.distance, closeTo(40, 0.1));
    }
  });

  testWidgets('острова: группа, возникшая посреди экрана, вытекает из шва', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: LiquidIslandRows(
            animateFirst: true,
            seamColor: Colors.white24,
            rows: const [
              LiquidIslandRow(id: 'pinned', height: 38, child: Text('p')),
            ],
          ),
        ),
      ),
    );
    final h = find.byType(LiquidIslandRows);
    expect(t.getSize(h).height, lessThan(38));
    await t.pump(const Duration(milliseconds: 80));
    expect(t.getSize(h).height, greaterThan(0));
    await t.pumpAndSettle();
    expect(t.getSize(h).height, 38);
  });

  test('🔴 сторож: аура записи и шапка с закреплённым (v2)', () {
    final ui = File('lib/ui/chat/voice_recorder_ui.dart').readAsStringSync();
    // Круг с аурой — под v2; прежний круг остаётся вне v2.
    expect(ui, contains('if (v2)\n              Positioned.fill(\n'
        '                child: IgnorePointer(\n'
        '                  child: VoiceRecordOrb('));
    expect(ui, contains('if (holding && !v2)'));
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    // Слой записи снимается после ухода круга, а не обрывом.
    expect(chat, contains('_voiceOverlayLinger = Timer('));
    // Низ шапки под v2 всегда на месте: панель инструментов не
    // пересоздаётся, когда появляется или уходит закреплённое.
    expect(chat, contains('bottom: motionV2Active && !isRequest\n'
        '              ? PreferredSize('));
    expect(chat, contains('animateFirst: motionV2Active && _islandGroupWasEmpty'));
  });
}
