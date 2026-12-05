// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 29.11.2026 (владелец: «фон моргает при входе в чат; у живых обоев сначала
/// градиент»): первый кадр чата — уже с обоями этого чата и готовой картинкой.
void main() {
  final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
  final walls = File('lib/ui/chat_wallpapers.dart').readAsStringSync();
  final tg = File('lib/ui/widgets/telegram_wallpaper.dart').readAsStringSync();
  final list = File('lib/ui/chats_screen.dart').readAsStringSync();

  test('выбор обоев чата читается синхронно до асинхронного', () {
    final sync = chat.indexOf('final cachedPrefs = widget.controller.prefsIfLoaded;');
    final async = chat.indexOf('unawaited(_restoreChatWallpaperSelection());');
    expect(sync, greaterThan(0));
    expect(async, greaterThan(sync));
  });

  test('маска узора держится весь запуск и готовится заранее', () {
    expect(tg.contains('_maskKeepAlive = completer.keepAlive();'), isTrue);
    // Плитка узора одна для телефона и ПК (29.11.2026) — держится всегда.
    expect(tg.contains('_keepMaskDecoded(provider, _stream!);'), isTrue);
    expect(tg.contains('TelegramWallpaperState.warmUpShader();'), isTrue,
        reason: 'шейдер градиента компилируется заранее — первый кадр без заглушки');
    expect(tg.contains('void precacheTelegramWallpaperMask(BuildContext context) {'), isTrue);
    expect(list.contains('precacheChatWallpaper(context, widget.controller.defaultChatWallpaperId);'), isTrue);
    expect(walls.contains('void precacheChatWallpaper(BuildContext context, String wallpaperId) {'), isTrue);
  });

  test('серверные обои: найденный файл сразу в первом кадре', () {
    expect(walls.contains('initialData: _resolvedFiles[_cacheKey],'), isTrue);
  });
}
