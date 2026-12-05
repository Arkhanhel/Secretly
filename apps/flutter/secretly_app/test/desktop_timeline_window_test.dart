// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// 🔴 ЛЕНТА ПК КАК НА ТЕЛЕФОНЕ (01.12.2026, этап 1 паритета с 1.9.2).
//
//   · переход к сообщению, которого нет среди загруженных, — хозяин
//     загружает окно вокруг него, лента доезжает и подсвечивает;
//   · дальняя строка ленивого списка — лента доезжает, а не молчит;
//   · закреплённые: «Закреплённое N из M», нажатие ведёт и переключает;
//   · поиск по всей истории;
//   · открытие чата на первом непрочитанном.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/ui/desktop/chat/chat_thread_panel.dart';
import 'package:secretly_app/ui/desktop/chat/message_bubble.dart';
import 'package:secretly_app/ui/desktop/design/colors.dart';

MessageData _msg(int i) => MessageData(
  id: 'e$i',
  payloadId: 'p$i',
  authorName: 'Анна',
  authorSeed: 'anna',
  text: 'сообщение $i',
  time: '12:00',
  timestampMs: 1700000000000 + i * 60000,
);

List<MessageData> _range(int from, int to) => [
  for (var i = from; i < to; i++) _msg(i),
];

Future<void> _pump(
  WidgetTester t,
  Widget panel,
) async {
  t.view.physicalSize = const Size(1100, 800);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: DColors(colors: kDColorsDark, child: Scaffold(body: panel)),
    ),
  );
  await t.pump(const Duration(milliseconds: 400));
}

/// Пузырь с этим текстом виден на экране (текст пузыря — не простой
/// `Text`, поэтому ищем по самому пузырю).
Finder _bubble(String text) => find.byWidgetPredicate(
  (w) => w is MessageBubble && w.message.text == text,
);

bool _onScreen(WidgetTester t, String text) {
  for (final e in _bubble(text).evaluate()) {
    final box = e.renderObject;
    if (box is! RenderBox || !box.hasSize) continue;
    final r = box.localToGlobal(Offset.zero) & box.size;
    if (r.top >= 0 && r.bottom <= 800) return true;
  }
  return false;
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 40; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

/// Хозяин, который умеет «загрузить окно»: по запросу подменяет ленту.
class _Host extends StatefulWidget {
  const _Host({required this.initial, required this.window, this.pins});

  final List<MessageData> initial;
  final List<MessageData> window;
  final List<DesktopPin>? pins;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late List<MessageData> rows = widget.initial;
  final revealed = <String>[];

  @override
  Widget build(BuildContext context) => ChatThreadPanel(
    header: const ChatHeader(name: 'Анна'),
    isDirect: true,
    messages: rows,
    pins: widget.pins ?? const <DesktopPin>[],
    onRevealMessage: (id) async {
      revealed.add(id);
      setState(() => rows = widget.window);
      return widget.window.any((m) => m.payloadId == id);
    },
  );
}

void main() {
  testWidgets('🔴 закреплённое не в ленте — окно грузится, лента доезжает', (
    t,
  ) async {
    await _pump(
      t,
      _Host(
        initial: _range(500, 560),
        window: _range(0, 120),
        pins: const [DesktopPin(id: 'p3', preview: 'сообщение 3')],
      ),
    );
    final host = t.state<_HostState>(find.byType(_Host));
    expect(find.text('Закреплённое сообщение'), findsOneWidget);
    await t.tap(find.text('Закреплённое сообщение'));
    await _settle(t);
    expect(host.revealed, ['p3']);
    expect(_onScreen(t, 'сообщение 3'), isTrue);
  });

  testWidgets('🔴 дальняя строка ленивой ленты — доезжает', (t) async {
    await _pump(
      t,
      _Host(
        initial: _range(0, 300),
        window: _range(0, 300),
        pins: const [DesktopPin(id: 'p2')],
      ),
    );
    expect(_onScreen(t, 'сообщение 2'), isFalse);
    await t.tap(find.text('Закреплённое сообщение'));
    await _settle(t);
    expect(_onScreen(t, 'сообщение 2'), isTrue);
    // Переход не понадобился — всё уже в ленте.
    expect(t.state<_HostState>(find.byType(_Host)).revealed, isEmpty);
  });

  testWidgets('закреплённых несколько — «N из M», нажатие переключает', (
    t,
  ) async {
    await _pump(
      t,
      _Host(
        initial: _range(0, 40),
        window: _range(0, 40),
        pins: const [
          DesktopPin(id: 'p30'),
          DesktopPin(id: 'p20'),
          DesktopPin(id: 'p10'),
        ],
      ),
    );
    expect(find.text('Закреплённое 1 из 3'), findsOneWidget);
    await t.tap(find.text('Закреплённое 1 из 3'));
    await _settle(t);
    expect(find.text('Закреплённое 2 из 3'), findsOneWidget);
  });

  testWidgets('нет сообщения нигде — подсказка, а не тишина', (t) async {
    await _pump(
      t,
      _Host(
        initial: _range(0, 20),
        window: _range(0, 20),
        pins: const [DesktopPin(id: 'нет-такого', preview: 'старое')],
      ),
    );
    await t.tap(find.text('Закреплённое сообщение'));
    await _settle(t);
    expect(
      find.textContaining('Сообщение не найдено', findRichText: true),
      findsOneWidget,
    );
    // Подсказка уходит сама.
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('🔴 открытие на первом непрочитанном, а не в самом низу', (
    t,
  ) async {
    await _pump(
      t,
      ChatThreadPanel(
        header: const ChatHeader(name: 'Анна'),
        isDirect: true,
        messages: _range(0, 300),
        unreadCount: 60,
      ),
    );
    await _settle(t);
    // Первое непрочитанное — 240-е: оно на экране, самого нового не видно.
    expect(_onScreen(t, 'сообщение 240'), isTrue);
    expect(_onScreen(t, 'сообщение 299'), isFalse);
  });

  testWidgets('поиск идёт по всей истории, давнее совпадение открывается', (
    t,
  ) async {
    final queries = <String>[];
    final revealed = <String>[];
    var rows = _range(500, 540);
    late StateSetter set;
    await _pump(
      t,
      StatefulBuilder(
        builder: (ctx, setState) {
          set = setState;
          return ChatThreadPanel(
            header: const ChatHeader(name: 'Анна'),
            isDirect: true,
            messages: rows,
            searchOpen: true,
            onSearchHistory: (q, cancelled) async {
              queries.add(q);
              return const ['p7'];
            },
            onRevealMessage: (id) async {
              revealed.add(id);
              set(() => rows = _range(0, 60));
              return true;
            },
          );
        },
      ),
    );
    await t.enterText(find.byType(TextField).first, 'отчёт');
    await t.pump(const Duration(milliseconds: 300));
    await _settle(t);
    expect(queries, ['отчёт']);
    expect(revealed, ['p7']);
    expect(_onScreen(t, 'сообщение 7'), isTrue);
  });
}
