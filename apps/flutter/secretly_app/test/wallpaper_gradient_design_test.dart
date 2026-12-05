// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/entitlements/cosmetic_catalog.dart';
import 'package:secretly_app/ui/chat_wallpapers.dart';
import 'package:secretly_app/ui/widgets/telegram_wallpaper.dart';

/// Живые обои нового дизайна (29.11.2026): градиент из 4 точек шейдером +
/// бесшовная плитка узора; свои палитры для светлой и тёмной темы; «Океан» —
/// стандарт у всех.
void main() {
  group('палитры', () {
    test('пять палитр, у каждой 4 цвета для тёмной и 4 для светлой', () {
      expect(WallpaperStyles.all.map((s) => s.key).toSet(),
          <String>{'ocean', 'mint', 'sunset', 'lavender', 'sand'});
      for (final s in WallpaperStyles.all) {
        expect(s.colors, hasLength(4), reason: s.key);
        expect(s.lightColors, hasLength(4), reason: s.key);
        expect(s.colorsFor(Brightness.dark), same(s.colors));
        expect(s.colorsFor(Brightness.light), same(s.lightColors));
      }
    });

    test('светлая палитра светлее тёмной (пастель против насыщенного)', () {
      double lum(List<Color> cs) =>
          cs.map((c) => c.computeLuminance()).reduce((a, b) => a + b) / cs.length;
      for (final s in WallpaperStyles.all) {
        expect(lum(s.lightColors), greaterThan(lum(s.colors) - 0.05), reason: s.key);
      }
    });

    test('прежние ключи ведут к ближайшим новым (выбор людей не теряется)', () {
      expect(WallpaperStyles.byKey('cold_steel'), same(WallpaperStyles.ocean));
      expect(WallpaperStyles.byKey('neon_dusk'), same(WallpaperStyles.sunset));
      expect(WallpaperStyles.byKey('midnight'), same(WallpaperStyles.lavender));
      expect(normalizeChatWallpaperId('anim:aurora'), 'anim:mint');
      expect(normalizeChatWallpaperId('anim:tempered_metal'), 'anim:sand');
      expect(normalizeChatWallpaperId('anim:ocean'), 'anim:ocean');
      expect(isValidChatWallpaperId('anim:cold_steel'), isTrue);
    });
  });

  test('стандарт — «Океан» в обеих темах, бесплатно; остальные живые — Premium', () {
    expect(themeStandardChatWallpaperId(darkMode: true), 'anim:ocean');
    expect(themeStandardChatWallpaperId(darkMode: false), 'anim:ocean');
    expect(WallpaperStyles.standard, same(WallpaperStyles.ocean));
    expect(isCosmeticFree(CosmeticKind.wallpaper, 'anim:ocean'), isTrue);
    for (final k in ['mint', 'sunset', 'lavender', 'sand']) {
      expect(isCosmeticFree(CosmeticKind.wallpaper, 'anim:$k'), isFalse, reason: k);
    }
  });

  test('ассеты: шейдер в pubspec, плитка 616 pt в 1x/2x/3x', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('- assets/shaders/wallpaper_gradient.frag'), isTrue);
    expect(File('assets/shaders/wallpaper_gradient.frag').existsSync(), isTrue);
    for (final p in [
      'assets/wallpaper_fx/pattern_tile.png',
      'assets/wallpaper_fx/2.0x/pattern_tile.png',
      'assets/wallpaper_fx/3.0x/pattern_tile.png',
    ]) {
      expect(File(p).existsSync(), isTrue, reason: p);
    }
    // Старая маска «по покрытию» и поле волны больше не в пакете.
    expect(File('assets/wallpaper_fx/pattern_mask.png').existsSync(), isFalse);
    expect(File('assets/wallpaper_fx/pattern_field.png').existsSync(), isFalse);
    expect(kWallpaperTileSize, 616);
  });

  test('рисунок: тёмная — чёрный + цвет в линиях; светлая — градиент + soft-light', () {
    final src = File('lib/ui/widgets/telegram_wallpaper.dart').readAsStringSync();
    expect(src.contains('BlendMode.dstIn'), isTrue);
    expect(src.contains('BlendMode.softLight'), isTrue);
    expect(src.contains('TileMode.repeated'), isTrue);
    // Покой украшений по-прежнему останавливает дрейф.
    expect(src.contains('!DecorationActivity.resting.value'), isTrue);
    // ПК — узор от левого верхнего угла (растягивание окна ничего не сдвигает).
    expect(src.contains('anchorTopLeft: widget.patternLayout != null'), isTrue);
  });

  for (final b in Brightness.values) {
    testWidgets('обои рисуются в ${b.name} теме, отправка сдвигает градиент', (tester) async {
      final key = GlobalKey<TelegramWallpaperState>();
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: b),
        home: TelegramWallpaper(key: key, conduct: true),
      ));
      await tester.pump();
      expect(find.byType(TelegramWallpaper), findsOneWidget);
      key.currentState!.conductMessage(incoming: false);
      key.currentState!.shimmer();
      await tester.pump(const Duration(milliseconds: 800));
      expect(tester.takeException(), isNull);
    });
  }
}
