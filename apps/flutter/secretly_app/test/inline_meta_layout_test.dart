// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 28.11.2026, владелец: «время справа от смс, как в Telegram; если в одну
// строку — пузырь тоньше; если строк много — справа от последней строки».
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/inline_meta_layout.dart';

const _metaKey = Key('meta');
const _textKey = Key('text');
const _style = TextStyle(fontSize: 16, height: 1.25);

Widget _host(String text, {double maxWidth = 296}) => MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: InlineMetaLayout(
              gap: 10,
              text: Text(text, key: _textKey, style: _style),
              meta: const SizedBox(key: _metaKey, width: 50, height: 14),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('короткий текст: время на той же строке, пузырь в одну строку',
      (tester) async {
    await tester.pumpWidget(_host('Конеш'));
    final text = tester.getRect(find.byKey(_textKey));
    final meta = tester.getRect(find.byKey(_metaKey));
    final box = tester.getRect(find.byType(InlineMetaLayout));
    expect(meta.left, greaterThanOrEqualTo(text.right + 10 - 0.01));
    expect(meta.bottom, closeTo(text.bottom, 0.5), reason: 'по низу строки');
    expect(box.height, closeTo(text.height, 0.5), reason: 'одна строка');
    expect(meta.right, closeTo(box.right, 0.01));
  });

  testWidgets('строка до края: время уходит своей строкой справа',
      (tester) async {
    // Текст почти во всю ширину — места для времени нет.
    await tester.pumpWidget(_host('W' * 18, maxWidth: 296));
    final text = tester.getRect(find.byKey(_textKey));
    final meta = tester.getRect(find.byKey(_metaKey));
    final box = tester.getRect(find.byType(InlineMetaLayout));
    if (text.width + 10 + 50 > 296) {
      expect(meta.top, closeTo(text.bottom + RenderInlineMeta.belowSpacing, 0.5));
      expect(meta.right, closeTo(box.right, 0.01));
    }
  });

  testWidgets('много строк: время справа от короткой последней строки',
      (tester) async {
    await tester.pumpWidget(
      _host(
        'Если ты делал отчеты, документы в налоговую и т д. То у тебя '
        'должны сохранится все эти документы, счет в банке тут не причем.',
      ),
    );
    final text = tester.getRect(find.byKey(_textKey));
    final meta = tester.getRect(find.byKey(_metaKey));
    final box = tester.getRect(find.byType(InlineMetaLayout));
    expect(text.height, greaterThan(40), reason: 'несколько строк');
    // Время внутри последней строки, а не под текстом.
    expect(meta.bottom, closeTo(text.bottom, 0.5));
    expect(box.height, closeTo(text.height, 0.5));
    expect(meta.right, closeTo(box.right, 0.01));
  });

  testWidgets('без абзаца внутри — прежний вид (время под текстом)',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: InlineMetaLayout(
            text: const SizedBox(key: _textKey, width: 100, height: 20),
            meta: const SizedBox(key: _metaKey, width: 50, height: 14),
          ),
        ),
      ),
    );
    final text = tester.getRect(find.byKey(_textKey));
    final meta = tester.getRect(find.byKey(_metaKey));
    expect(meta.top, closeTo(text.bottom + RenderInlineMeta.belowSpacing, 0.01));
  });

  test('чистый текст — да; реакции, перевод, превью, отложенное — нет', () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    final i = src.indexOf('final bool inlineMeta =');
    expect(i, greaterThan(0));
    final rule = src.substring(i, src.indexOf(';', i));
    for (final part in [
      'reactions.isEmpty',
      'linkPreviewFuture == null',
      'translationShown',
      'scheduledAtMs',
      'scheduledHeldUntilMs',
      'selectableText == null',
    ]) {
      expect(rule.contains(part), isTrue, reason: part);
    }
  });

  test('комнаты: у галочек нет «Доставлено: N», есть глаз и число прочитавших',
      () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    final i = src.indexOf('String? _roomReceiptStatusText(');
    final body = src.substring(i, src.indexOf('\n  }\n', i));
    expect(body.contains("ru: 'Доставлено"), isFalse);
    expect(body.contains('chatText('), isFalse);
    expect(body.contains(r"'$_kReadReceiptMarker${counts.readCount}'"), isTrue);
  });
}
