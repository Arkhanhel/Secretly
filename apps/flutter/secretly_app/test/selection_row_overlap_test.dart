// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 03.12.2026 (владелец, чат с собой): кружок выделения не ложится на свой
// пузырь — и у новых сообщений, обёрнутых в появление (свободная ширина).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/models/e2e_payload_v1.dart';
import 'package:secretly_app/ui/chat_screen.dart'
    show attachmentBubbleForTest, selectableRowForTest;

Widget _host(Widget row) => MaterialApp(
  locale: const Locale('ru'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: ListView(
      children: [
        // Как появление новых сообщений: Align с heightFactor отдаёт
        // строке свободную ширину.
        Align(alignment: Alignment.topCenter, heightFactor: 1, child: row),
        row,
      ],
    ),
  ),
);

/// Как текстовый пузырь в ленте: поле строки 12, прижат вправо, до 320.
Widget _longOwnText(Key key) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
  child: Align(
    alignment: Alignment.centerRight,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Container(
        key: key,
        padding: const EdgeInsets.all(10),
        color: Colors.blue,
        child: const Text(
          'Длинная заметка самому себе, которая занимает всю ширину пузыря '
          'и переносится на несколько строк подряд.',
        ),
      ),
    ),
  ),
);

void main() {
  for (final width in [320.0, 360.0, 393.0, 430.0]) {
    testWidgets('узкий экран $width: кружок не на длинном своём пузыре', (
      t,
    ) async {
      t.view.physicalSize = Size(width * 3, 852 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      Widget row(bool selecting) => selectableRowForTest(
        outgoing: true,
        selectionMode: selecting,
        child: _longOwnText(const ValueKey('b')),
      );
      await t.pumpWidget(_host(row(false)));
      await t.pumpAndSettle();
      final bubbles = find.byKey(const ValueKey('b'));
      final before = [for (var i = 0; i < 2; i++) t.getRect(bubbles.at(i))];
      await t.pumpWidget(_host(row(true)));
      await t.pumpAndSettle();
      final checks = find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'SelectionCheck',
      );
      for (var i = 0; i < 2; i++) {
        final b = t.getRect(bubbles.at(i));
        // Выделение не перекладывает пузырь.
        expect(b, before[i]);
        expect(b.left, greaterThanOrEqualTo(t.getRect(checks.at(i)).right + 6));
      }
    });
  }

  testWidgets('свой пузырь: кружок слева на пустом месте, не на пузыре', (
    t,
  ) async {
    t.view.physicalSize = const Size(393 * 3, 852 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final bubble = attachmentBubbleForTest(
      attachment: AttachmentEventV1(
        eventId: 'f1',
        blobId: 'b',
        fileKeyB64: 'AAAA',
        sizeBytes: 2400000,
        mime: 'application/pdf',
        filename: 'Маршрут_до_дачи.pdf',
      ),
      isMe: true,
    );
    await t.pumpWidget(
      _host(selectableRowForTest(outgoing: true, selectionMode: true, child: bubble)),
    );
    await t.pumpAndSettle();
    final names = find.text('Маршрут_до_дачи.pdf');
    expect(names, findsNWidgets(2));
    final checks = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == 'SelectionCheck',
    );
    expect(checks, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      final check = t.getRect(checks.at(i));
      final name = t.getRect(names.at(i));
      // Пузырь прижат вправо, кружок — у левого края экрана.
      expect(check.left, lessThan(20));
      expect(name.left, greaterThan(check.right + 40), reason: 'строка $i');
    }
  });
}
