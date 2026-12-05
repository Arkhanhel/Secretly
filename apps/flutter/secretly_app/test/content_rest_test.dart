// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Покой содержимого ленты (03.12.2026, замер нагрева на Xiaomi).
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/motion/decoration_pacer.dart';

void main() {
  tearDown(() => DecorationActivity.resting.value = false);

  testWidgets('RestingContent: в покое тикеры содержимого немеют, касание '
      'возвращает', (tester) async {
    late BuildContext inner;
    await tester.pumpWidget(
      RestingContent(
        child: Builder(
          builder: (c) {
            inner = c;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(TickerMode.valuesOf(inner).enabled, isTrue);

    DecorationActivity.resting.value = true;
    await tester.pump();
    expect(TickerMode.valuesOf(inner).enabled, isFalse);

    DecorationActivity.resting.value = false;
    await tester.pump();
    expect(TickerMode.valuesOf(inner).enabled, isTrue);
  });

  test('лента: стикер, живые эмодзи и кружок подключены к покою', () {
    expect(kContentRest, isTrue);
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(
      chat,
      contains(
        'RestingContent(\n'
        '              child: SecretlyStickerAssetView(sticker: sticker, size: 170),',
      ),
    );
    expect(chat, contains('bool get restsWhenIdle => kContentRest;'));

    final note = File('lib/ui/chat/video_note_bubble.dart').readAsStringSync();
    expect(
      note,
      contains('DecorationActivity.resting.addListener(_onContentRest)'),
    );
    expect(
      note,
      contains('DecorationActivity.resting.removeListener(_onContentRest)'),
    );
    expect(note, contains('unawaited(_contentResting ? c.pause() : c.play());'));
    expect(note, contains('if (!_contentResting) await c.play();'));
  });
}
