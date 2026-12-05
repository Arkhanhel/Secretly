// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Тон шапки чата как у Telegram iOS (04.12.2026): числа из их исходников.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/header_tone.dart';
import 'package:secretly_app/ui/widgets/frosted_header_island.dart';

void main() {
  testWidgets('подзаголовок: regular 12, текст 50 %; состояние — акцент', (
    t,
  ) async {
    late BuildContext ctx;
    await t.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final cs = Theme.of(ctx).colorScheme;
    final plain = chatHeaderSubtitleStyle(ctx)!;
    expect(plain.fontSize, 12);
    expect(plain.fontWeight, FontWeight.w400);
    expect(plain.color, cs.onSurface.withValues(alpha: 0.5));
    final online = chatHeaderSubtitleStyle(ctx, accent: true)!;
    expect(online.color, cs.primary);
    expect(online.fontWeight, FontWeight.w500);
    expect(chatHeaderMarkAlpha, 0.5);
    expect(1.75 * chatHeaderBackStrokeScale, closeTo(2.0, 1e-9));
  });

  test('🔴 сторож: шапка и закреп на тоне Telegram', () {
    expect(kTelegramHeaderTone, isTrue);
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect('chatHeaderSubtitleStyle('.allMatches(chat).length, 4);
    expect(chat, contains('strokeScale:\n'));
    expect(chat, contains('chatHeaderBackStrokeScale'));
    final pin = File('lib/ui/chat/pinned_bar.dart').readAsStringSync();
    // Линия, заголовок и значок — цвета текста; заголовок medium 15.
    expect(pin, contains('? theme.colorScheme.onSurface'));
    expect(pin, contains('fontSize: 15,\n                                fontWeight: FontWeight.w500'));
    expect(pin, contains('alpha: kTelegramHeaderTone ? 0.5 : 0.28'));
  });

  test('🔴 сторож: серый тон островов выключен — матовые как были', () {
    // Владелец 04.12.2026: «верни матовые островки… сплошные — верни как
    // было». Тёмные острова снова полупрозрачные, не почти непрозрачный серый.
    expect(kTelegramIslandTone, isFalse);
    for (final c in [
      MatteIslandLook.fillTop(true),
      MatteIslandLook.fillBottom(true),
      MatteIslandLook.flatFill(true),
    ]) {
      expect(c.a, lessThan(0.8));
    }
    expect(MatteIslandLook.fillTop(false), Colors.white.withValues(alpha: 0.65));
    // Нижняя панель и капли ввода берут цвет целиком, не «белый × альфа».
    final shell = File('lib/ui/app_shell.dart').readAsStringSync();
    expect(shell, isNot(contains('navTopAlpha')));
    final drops = File('lib/ui/chat/composer_drops.dart').readAsStringSync();
    expect(drops, contains('? MatteIslandLook.flatFill(true)'));
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, contains('isDark && kTelegramIslandTone && !transparentFill'));
  });
}
