// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// 🔴 ФАЙЛЫ ИЗ ПЕРЕПИСКИ — НАРУЖУ, КАК В TELEGRAM DESKTOP (02.12.2026).
///
/// Снимок копируется в буфер КАРТИНКОЙ (вставляется в Pages, Word, Figma,
/// в другой мессенджер), любой файл — ФАЙЛОМ (вставляется в Finder и
/// Проводник).
///
/// Что именно уходит наружу, решает `exportAttachmentsForHandOff`
/// (`attachment_save.dart`): копия под настоящим именем во временной папке,
/// а не файл из кэша.
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:path/path.dart' as p;

/// Буфер обмена для вложений.
abstract final class DesktopMediaClipboard {
  /// Форматы, которые Windows-половина `pasteboard` читает сама (GDI+).
  /// Прочие (WebP, HEIC, AVIF) перекодируем в PNG.
  static const Set<String> _windowsNative = <String>{
    '.png', '.jpg', '.jpeg', '.jpe', '.jfif', '.gif', '.bmp', '.tif', '.tiff',
  };

  /// Положить снимок в буфер КАРТИНКОЙ. `false` — не вышло.
  ///
  /// На Mac `pasteboard` отдаёт байты в `NSImage` — тот понимает JPEG, PNG,
  /// HEIC и WebP. Раньше снимок клали через `osascript … «class PNGf»`, и
  /// JPEG (а это почти все фотографии) туда не попадал вовсе.
  static Future<bool> copyImage(File file, {String? fileName}) async {
    try {
      var bytes = await file.readAsBytes();
      final ext = p.extension(fileName ?? file.path).toLowerCase();
      if (!kIsWeb && Platform.isWindows && !_windowsNative.contains(ext)) {
        bytes = await _toPng(bytes) ?? bytes;
      }
      await Pasteboard.writeImage(bytes);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Положить файлы в буфер ФАЙЛАМИ: вставка в Finder или Проводник
  /// создаёт настоящие файлы.
  static Future<bool> copyFiles(List<File> files) async {
    if (files.isEmpty) return false;
    try {
      return await Pasteboard.writeFiles([for (final f in files) f.path]);
    } catch (_) {
      return false;
    }
  }

  static Future<Uint8List?> _toPng(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      frame.image.dispose();
      codec.dispose();
      return data?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }
}

/// Подпись сочетания для подсказки: «⌘C» на Mac, «Ctrl+C» на Windows.
String desktopShortcutLabel(String letter, {bool? isMac}) =>
    (isMac ?? (!kIsWeb && Platform.isMacOS)) ? '⌘$letter' : 'Ctrl+$letter';

/// Сочетания просмотра фото и видео.
enum DesktopViewerShortcut { copy, save }

/// ⌘C / ⌘S на Mac, Ctrl+C / Ctrl+S на Windows и Linux.
///
/// Буква узнаётся и по физической клавише: при русской раскладке ⌘С
/// приходит не всегда той же логической клавишей, что ⌘C.
DesktopViewerShortcut? desktopViewerShortcut(
  KeyEvent event, {
  bool? isMac,
  HardwareKeyboard? keyboard,
}) {
  if (event is! KeyDownEvent && event is! KeyRepeatEvent) return null;
  final kb = keyboard ?? HardwareKeyboard.instance;
  final mac = isMac ?? (!kIsWeb && Platform.isMacOS);
  final primary = mac ? kb.isMetaPressed : kb.isControlPressed;
  if (!primary || kb.isAltPressed || kb.isShiftPressed) return null;
  final logical = event.logicalKey;
  final physical = event.physicalKey;
  if (logical == LogicalKeyboardKey.keyC ||
      physical == PhysicalKeyboardKey.keyC) {
    return DesktopViewerShortcut.copy;
  }
  if (logical == LogicalKeyboardKey.keyS ||
      physical == PhysicalKeyboardKey.keyS) {
    return DesktopViewerShortcut.save;
  }
  return null;
}
