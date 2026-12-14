// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Владелец, 06.12.2026: «настройку яркости динамических обоев во время выбора».

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat_wallpapers.dart';
import 'package:secretly_app/ui/widgets/animated_wallpaper_preview.dart';

void main() {
  test('пределы и вуаль: 1 — без вуали, темнее — чёрная, светлее — белая', () {
    expect(clampChatWallpaperBrightness(0.1), kChatWallpaperBrightnessMin);
    expect(clampChatWallpaperBrightness(9), kChatWallpaperBrightnessMax);
    expect(clampChatWallpaperBrightness(double.nan), 1.0);
    expect(chatWallpaperBrightnessVeil(1.0), isNull);
    Color veil(double b) =>
        ((chatWallpaperBrightnessVeil(b)! as IgnorePointer).child! as ColoredBox)
            .color;
    expect(veil(0.5).r, 0);
    expect(veil(0.5).a, closeTo(0.6, 0.01));
    expect(veil(1.3).r, 1);
    expect(veil(1.3).a, closeTo(0.18, 0.01));
  });

  testWidgets('предпросмотр: ползунок яркости меняет вуаль и возвращается '
      'с выбором', (t) async {
    ({ChatWallpaperAnimMode mode, bool conduct, double brightness})? result;
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                result = await showAnimatedWallpaperPreview(
                  context,
                  style: WallpaperStyles.ocean,
                  initialMode: ChatWallpaperAnimMode.off,
                  initialConduct: false,
                  initialBrightness: 0.8,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('80 %'), findsOneWidget);
    final slider = find.byType(Slider);
    expect(slider, findsOneWidget);
    // В самый правый край — максимум.
    final r = t.getRect(slider);
    await t.tapAt(Offset(r.right - 4, r.center.dy));
    await t.pump();
    expect(find.text('130 %'), findsOneWidget);
    await t.tap(find.text('Set wallpaper'));
    await t.pump(const Duration(milliseconds: 400));
    expect(result?.brightness, closeTo(1.3, 0.02));
  });

  test('🔴 яркость доходит до чата и сохраняется', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, contains('brightness: widget.controller.chatWallpaperBrightness'));
    final ctl = File('lib/app/app_controller.dart').readAsStringSync();
    expect(ctl, contains("'chat_wallpaper_brightness_v1'"));
    final settings = File('lib/ui/settings_screen.dart').readAsStringSync();
    expect('setChatWallpaperBrightness(choice.brightness)'.allMatches(settings).length, 3);
  });
}
