// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/ios_file_export.dart';
import 'package:secretly_app/ui/widgets/attachment_actions.dart';

// А0 (12.12.2026): папка приложения на iPhone не видна в «Файлах» и Finder —
// там база, папка обманки кода принуждения и портреты собеседников.

void main() {
  test('🔴 Info.plist: UIFileSharingEnabled выключен', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final at = plist.indexOf('<key>UIFileSharingEnabled</key>');
    expect(at, greaterThan(0));
    final value = plist.substring(at).split('\n')[1].trim();
    expect(value, '<false/>');
  });

  test('🔴 на iPhone сохранение файла не кладёт его в Documents', () {
    // Все пути «сохранить файл» и экспорт копии на iOS уходят в системное
    // окно; прямой записи в `Documents/Secretly` и `safe_backups` нет.
    final actions = File(
      'lib/ui/widgets/attachment_actions.dart',
    ).readAsStringSync();
    expect(
      actions,
      contains('if (Platform.isIOS) return _exportOnIos(source, fileName, mime);'),
    );
    final backup = File('lib/ui/safe_backup_file_io.dart').readAsStringSync();
    final exportAt = backup.indexOf('Future<bool> exportSafeBackupFile(');
    final iosAt = backup.indexOf('if (Platform.isIOS)', exportAt);
    final pickerAt = backup.indexOf('FilePicker.platform.saveFile', exportAt);
    expect(iosAt, greaterThan(exportAt));
    expect(iosAt, lessThan(pickerAt));
  });

  test('подпись «сохранено» только когда есть что сказать', () {
    String note(String path) => 'saved:$path';
    expect(savedToNoteOrNull(null, note), isNull, reason: 'отменено');
    expect(savedToNoteOrNull('', note), isNull, reason: 'системное меню');
    expect(savedToNoteOrNull('/x/a.pdf', note), 'saved:/x/a.pdf');
  });

  test('имя файла для системного окна без каталогов', () {
    final src = File('/tmp/cache/blob_123.bin');
    expect(iosExportSafeNameForTesting('report.pdf', src), 'report.pdf');
    expect(iosExportSafeNameForTesting('../../etc/x.pdf', src), 'x.pdf');
    expect(iosExportSafeNameForTesting('  ', src), 'blob_123.bin');
  });
}
