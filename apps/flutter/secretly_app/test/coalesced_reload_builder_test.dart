// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т3.2 (п. 22): экраны контактов, запросов и журнала
// звонков перечитывали базу на КАЖДОЕ событие контроллера и на каждую
// перестройку родителя.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/widgets/coalesced_reload_builder.dart';

void main() {
  testWidgets('первое событие — сразу, пачка — одним хвостом, перестройка — нет',
      (t) async {
    final changes = StreamController<void>.broadcast();
    addTearDown(changes.close);
    var loads = 0;
    var parentBuilds = 0;
    late StateSetter rebuildParent;
    await t.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            rebuildParent = setState;
            parentBuilds++;
            return CoalescedReloadBuilder<int>(
              changes: changes.stream,
              load: () async => ++loads,
              builder: (context, snap) => Text('v${snap.data ?? 0}'),
            );
          },
        ),
      ),
    );
    await t.pump();
    expect(loads, 1);
    expect(find.text('v1'), findsOneWidget);

    // Перестройка родителя (клавиатура, набор) — без перечитывания.
    rebuildParent(() {});
    await t.pump();
    expect(parentBuilds, 2);
    expect(loads, 1);

    // Пачка событий («печатает», «в сети», квитанции).
    for (var i = 0; i < 20; i++) {
      changes.add(null);
    }
    await t.pump();
    expect(loads, 2, reason: 'первое — сразу');
    await t.pump(const Duration(milliseconds: 300));
    await t.pump();
    expect(loads, 3, reason: 'остальные — одним хвостом');
    expect(find.text('v3'), findsOneWidget);
  });

  test('экраны контактов, запросов и журнала — через слитое перечитывание', () {
    final contacts = File('lib/ui/contacts_screen.dart').readAsStringSync();
    expect(
      'CoalescedReloadBuilder<'.allMatches(contacts).length,
      3,
      reason: 'контакты, запросы, поиск',
    );
    expect(contacts, isNot(contains('future: controller.lastMessagePreview(')));
    final calls = File('lib/ui/call_history_screen.dart').readAsStringSync();
    expect(calls, contains('CoalescedReloadBuilder<List<CallJournalEntry>>'));
  });
}
