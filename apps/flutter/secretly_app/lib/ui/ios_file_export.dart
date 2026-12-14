// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// А0 (12.12.2026): на iPhone папка приложения больше не видна в «Файлах».
///
/// 🔴 ЗАЧЕМ. `UIFileSharingEnabled` показывал в «Файлах» и в Finder ВСЮ папку
/// `Documents`: зашифрованную базу, папку обманки кода принуждения
/// (`spaces/alt`), портреты собеседников с номерами профилей в именах. Под
/// принуждением это выдавало и обманку, и круг общения. Доступ выключен, а
/// «сохранить файл» и экспорт резервной копии, которые раньше клали файл в
/// `Documents` в расчёте на «Файлы», теперь отдают его системе: человек сам
/// выбирает, куда положить (как в Telegram и Signal).
///
/// КАК. До [kIosExportPickerMaxBytes] — системное окно «Сохранить в Файлы»
/// (`UIDocumentPickerViewController`, плагин `file_picker`): ответ точный —
/// сохранено и куда, или отменено. Плагин держит файл в памяти целиком, поэтому
/// большие файлы (резервная копия с медиа, длинное видео) идут через системное
/// меню «Поделиться», где тоже есть «Сохранить в Файлы».
enum IosFileExportOutcome {
  /// Человек выбрал папку, файл записан ([IosFileExportResult.savedPath]).
  saved,

  /// Файл отдан системному меню, и человек выбрал в нём действие.
  handedToSystem,

  /// Окно закрыто без сохранения.
  cancelled,
}

class IosFileExportResult {
  const IosFileExportResult(this.outcome, {this.savedPath});

  final IosFileExportOutcome outcome;
  final String? savedPath;

  bool get done => outcome != IosFileExportOutcome.cancelled;
}

/// Больше — через меню «Поделиться» (плагин окна сохранения читает файл в
/// память целиком).
const int kIosExportPickerMaxBytes = 64 * 1024 * 1024;

/// Предлагает человеку сохранить [source] под именем [fileName].
Future<IosFileExportResult> exportFileOnIos({
  required File source,
  required String fileName,
  String? mime,
}) async {
  final name = _safeName(fileName, source);
  final size = await source.length();
  if (size <= kIosExportPickerMaxBytes) {
    final saved = await FilePicker.platform.saveFile(
      fileName: name,
      bytes: await source.readAsBytes(),
    );
    if (saved == null || saved.isEmpty) {
      return const IosFileExportResult(IosFileExportOutcome.cancelled);
    }
    return IosFileExportResult(IosFileExportOutcome.saved, savedPath: saved);
  }
  return _shareCopies(<(File, String, String?)>[(source, name, mime)]);
}

/// Несколько файлов сразу — одним системным меню.
Future<IosFileExportResult> exportFilesOnIos(
  List<(File source, String fileName, String? mime)> files,
) async {
  if (files.isEmpty) {
    return const IosFileExportResult(IosFileExportOutcome.cancelled);
  }
  if (files.length == 1) {
    final (source, name, mime) = files.single;
    return exportFileOnIos(source: source, fileName: name, mime: mime);
  }
  return _shareCopies(<(File, String, String?)>[
    for (final (source, name, mime) in files) (source, _safeName(name, source), mime),
  ]);
}

/// Меню получает копии под человеческими именами (у кэша вложений имена
/// служебные) во временной папке; после меню копии удаляются.
Future<IosFileExportResult> _shareCopies(
  List<(File, String, String?)> files,
) async {
  final tmp = await getTemporaryDirectory();
  final dir = Directory(
    p.join(tmp.path, 'export_${DateTime.now().microsecondsSinceEpoch}'),
  );
  await dir.create(recursive: true);
  try {
    final xfiles = <XFile>[];
    final used = <String>{};
    for (final (source, name, mime) in files) {
      var candidate = name;
      var i = 2;
      while (!used.add(candidate.toLowerCase())) {
        final ext = p.extension(name);
        candidate = '${p.basenameWithoutExtension(name)}_$i$ext';
        i++;
      }
      final copy = await source.copy(p.join(dir.path, candidate));
      xfiles.add(XFile(copy.path, mimeType: mime));
    }
    final result = await SharePlus.instance.share(
      ShareParams(files: xfiles, sharePositionOrigin: _sheetOrigin()),
    );
    return IosFileExportResult(
      result.status == ShareResultStatus.dismissed
          ? IosFileExportOutcome.cancelled
          : IosFileExportOutcome.handedToSystem,
    );
  } finally {
    try {
      await dir.delete(recursive: true);
    } catch (_) {}
  }
}

/// На iPad меню обязано к чему-то крепиться — к середине окна.
Rect _sheetOrigin() {
  final views = WidgetsBinding.instance.platformDispatcher.views;
  if (views.isEmpty) return const Rect.fromLTWH(0, 0, 1, 1);
  final view = views.first;
  final size = view.physicalSize / view.devicePixelRatio;
  return Rect.fromCenter(
    center: Offset(size.width / 2, size.height / 2),
    width: 1,
    height: 1,
  );
}

String _safeName(String fileName, File source) {
  final trimmed = p.basename(fileName.trim());
  if (trimmed.isNotEmpty && trimmed != '.' && trimmed != '..') return trimmed;
  return p.basename(source.path);
}

@visibleForTesting
String iosExportSafeNameForTesting(String fileName, File source) =>
    _safeName(fileName, source);
