// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
//
// Э3 «Студии текста» (29.11.2026): показ цитаты `> ` и ссылки с текстом
// `[подпись](https://адрес)` в общем разборе пузыря (телефон и ПК).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/models/e2e_payload_v1.dart';
import 'package:secretly_app/ui/chat_message_mentions.dart';

String _plain(List<InlineSpan> spans) =>
    spans.map((s) => s.toPlainText()).join();

/// Тексты всех нарисованных Text (внутренности вставок — отдельными).
List<String> _texts(WidgetTester t) => t
    .widgetList<Text>(find.byType(Text))
    .map((w) => w.textSpan?.toPlainText() ?? w.data ?? '')
    .toList();

Future<List<InlineSpan>> _pump(
  WidgetTester t,
  String text, {
  List<MsgMentionV1> mentions = const <MsgMentionV1>[],
  ValueChanged<Uri>? onLinkTap,
  ValueChanged<String>? onMention,
  bool selectable = false,
  double maxWidth = 320,
}) async {
  late List<InlineSpan> spans;
  await t.pumpWidget(
    MaterialApp(
      home: Material(
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            // Пузырь сжимается по содержимому, как в ленте.
            child: IntrinsicWidth(
              child: Builder(
                builder: (context) {
                  const style = TextStyle(fontSize: 16, color: Colors.black);
                  spans = buildChatMessageTextSpans(
                    context: context,
                    text: text,
                    mentions: mentions,
                    baseStyle: style,
                    isOutgoing: false,
                    selfProfileId: 'me',
                    currentUserCanReceiveAdminMentions: false,
                    onProfileMentionTap: onMention,
                    onLinkTap: onLinkTap,
                  );
                  final rich = Text.rich(
                    TextSpan(style: style, children: spans),
                    key: const ValueKey('bubble'),
                  );
                  return selectable ? SelectionArea(child: rich) : rich;
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return spans;
}

void main() {
  group('цитата', () {
    testWidgets('одна строка: без «> », черта слева', (t) async {
      final spans = await _pump(t, '> привет');
      expect(_plain(spans), '￼');
      expect(spans.single, isA<WidgetSpan>());
      expect(_texts(t), contains('привет'));
      expect(_texts(t).any((s) => s.contains('> ')), isFalse);
      expect(t.takeException(), isNull);
    });

    testWidgets('несколько строк подряд, пустая «>» внутри, текст вокруг', (
      t,
    ) async {
      final spans = await _pump(t, 'начало\n> раз\n> два\n>\n> три\nконец');
      expect(_plain(spans), 'начало\n￼\nконец');
      expect(_texts(t), contains('раз\nдва\n\nтри'));
      expect(t.takeException(), isNull);
    });

    testWidgets('два блока разделены обычной строкой', (t) async {
      final spans = await _pump(t, '> а\nмежду\n> б');
      expect(_plain(spans), '￼\nмежду\n￼');
    });

    testWidgets('жирный, упоминание и ссылка внутри цитаты работают', (
      t,
    ) async {
      String? tappedProfile;
      Uri? tappedUri;
      const text = 'кто:\n> **важно** @bob https://x.com';
      final at = text.indexOf('@bob');
      await _pump(
        t,
        text,
        mentions: <MsgMentionV1>[
          MsgMentionV1(
            type: MsgMentionV1.profileType,
            start: at,
            end: at + 4,
            profileId: 'p-bob',
          ),
        ],
        onMention: (id) => tappedProfile = id,
        onLinkTap: (u) => tappedUri = u,
      );
      // Внутренний текст цитаты: жирное без звёздочек + две вставки.
      expect(_texts(t), contains('важно ￼ ￼'));
      final inner = t
          .widgetList<Text>(find.byType(Text))
          .firstWhere((w) => w.textSpan?.toPlainText() == 'важно ￼ ￼');
      final bold = (inner.textSpan! as TextSpan).children!.first as TextSpan;
      expect(bold.text, 'важно');
      expect(bold.style?.fontWeight, FontWeight.w700);
      await t.tap(find.text('@bob'));
      expect(tappedProfile, 'p-bob');
      await t.tap(find.text('https://x.com'));
      expect(tappedUri.toString(), 'https://x.com');
    });

    testWidgets('«>» внутри ``` остаётся как есть', (t) async {
      final spans = await _pump(t, '```\n> код\n```');
      expect(_plain(spans), '\n> код\n');
      expect(spans.whereType<WidgetSpan>(), isEmpty);
      // Блок кода начат в строке цитаты и уходит дальше — тоже не цитата.
      final spans2 = await _pump(t, '> ```a\n> b```');
      expect(_plain(spans2), '> a\n> b');
    });

    testWidgets('«> » в середине строки и «>текст» — не цитата', (t) async {
      expect(_plain(await _pump(t, 'a > b')), 'a > b');
      expect(_plain(await _pump(t, '>текст')), '>текст');
      expect(_plain(await _pump(t, '>')), '>');
      expect(_plain(await _pump(t, 'x\n> ')), 'x\n> ');
    });

    testWidgets('короткая цитата не растягивает пузырь; длинная переносится', (
      t,
    ) async {
      await _pump(t, '> да');
      final short = t.getSize(find.byKey(const ValueKey('bubble')));
      expect(short.width, lessThan(120));
      await _pump(t, '> ${'длинная строка цитаты ' * 12}', maxWidth: 240);
      final long = t.getSize(find.byKey(const ValueKey('bubble')));
      expect(long.width, lessThanOrEqualTo(240));
      expect(long.height, greaterThan(60));
      expect(t.takeException(), isNull);
    });

    testWidgets('внутри SelectionArea рисуется без ошибок', (t) async {
      await _pump(t, 'a\n> b **c**\nd', selectable: true);
      expect(t.takeException(), isNull);
      expect(_texts(t), contains('b c'));
    });
  });

  group('ссылка с текстом', () {
    testWidgets('подпись вместо адреса, касание открывает адрес', (t) async {
      Uri? tapped;
      final spans = await _pump(
        t,
        'см. [документы](https://example.com/docs?a=1) тут',
        onLinkTap: (u) => tapped = u,
      );
      expect(_plain(spans), 'см. ￼ тут');
      expect(_texts(t).any((s) => s.contains('https')), isFalse);
      await t.tap(find.text('документы'));
      expect(tapped.toString(), 'https://example.com/docs?a=1');
    });

    testWidgets('без обработчика — просто подпись', (t) async {
      final spans = await _pump(t, '[док](https://example.com) ок');
      expect(_plain(spans), 'док ок');
    });

    testWidgets('не http(s) — как есть', (t) async {
      for (final s in <String>[
        '[a](b)',
        '[a](ftp://x.com)',
        '[a](javascript:alert(1))',
        '[a [b]](https://x.com)',
      ]) {
        final spans = await _pump(t, s, onLinkTap: (_) {});
        expect(_plain(spans).contains('['), isTrue, reason: s);
      }
      // Обычная голая ссылка по-прежнему ссылка.
      final spans = await _pump(t, 'https://x.com', onLinkTap: (_) {});
      expect(_plain(spans), '￼');
    });

    testWidgets('подпись-домен другого сайта показывает настоящий хост', (
      t,
    ) async {
      Future<String> shown(String s) async {
        await _pump(t, s, onLinkTap: (_) {});
        return _texts(t).last;
      }

      expect(await shown('[paypal.com](https://evil.io/login)'),
          'paypal.com (evil.io)');
      expect(await shown('[https://bank.com](https://bank.com.evil.io/x)'),
          'https://bank.com (bank.com.evil.io)');
      expect(await shown('[вход на sber.ru](https://sber.ru.xyz)'),
          'вход на sber.ru (sber.ru.xyz)');
      // Тот же сайт, www и свой поддомен — без приписки.
      expect(await shown('[www.example.com](https://example.com/x)'),
          'www.example.com');
      expect(await shown('[example.com](https://docs.example.com)'),
          'example.com');
      // Обычные слова — без приписки.
      expect(await shown('[Нажми сюда](https://evil.io)'), 'Нажми сюда');
    });

    testWidgets('значки разметки в подписи снимаются', (t) async {
      await _pump(t, '[**жирная** __подпись__](https://x.com)', onLinkTap: (_) {});
      expect(_texts(t), contains('жирная подпись'));
    });

    testWidgets('ссылка внутри жирного кликается; __ в адресе — не курсив', (
      t,
    ) async {
      Uri? tapped;
      final spans = await _pump(
        t,
        '**см. [тут](https://x.com/?__a__=1)** и __курсив__',
        onLinkTap: (u) => tapped = u,
      );
      expect(_plain(spans), 'см. ￼ и курсив');
      await t.tap(find.text('тут'));
      expect(tapped.toString(), 'https://x.com/?__a__=1');
    });

    testWidgets('под спойлером — подпись, адреса нет', (t) async {
      await _pump(t, '||[секрет](https://x.com)||', onLinkTap: (_) {});
      expect(_texts(t), contains('секрет'));
      expect(_texts(t).any((s) => s.contains('https')), isFalse);
    });
  });

  group('помощники', () {
    test('chatTextHasFormatting видит цитату и ссылку с текстом', () {
      expect(chatTextHasFormatting('> цитата'), isTrue);
      expect(chatTextHasFormatting('a\n> цитата'), isTrue);
      expect(chatTextHasFormatting('[a](https://x.com)'), isTrue);
      expect(chatTextHasFormatting('a > b'), isFalse);
      expect(chatTextHasFormatting('[a](b)'), isFalse);
      expect(chatTextHasFormatting('просто текст https://x.com'), isFalse);
    });

    test('stripChatFormattingMarkers: цитата без «> », ссылка — подпись', () {
      expect(stripChatFormattingMarkers('> раз\n> два\nконец'), 'раз\nдва\nконец');
      expect(stripChatFormattingMarkers('до\n>\n> x'), 'до\n\nx');
      expect(
        stripChatFormattingMarkers('[док](https://e.com/a) и **b**'),
        'док и b',
      );
      expect(stripChatFormattingMarkers('> **важно** [тут](https://e.com)'),
          'важно тут');
      expect(stripChatFormattingMarkers('```\n> код\n```'), '\n> код\n');
      expect(stripChatFormattingMarkers('a > b'), 'a > b');
      expect(stripChatFormattingMarkers('[a](b)'), '[a](b)');
    });
  });
}
