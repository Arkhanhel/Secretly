// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т1.4 (п. 30): кусок скачивания переживает перезапуск
// (имя по blobId), а два скачивания одного вложения не пишут в один файл.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:secretly_app/app/app_controller.dart';

void main() {
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('part_'));
  tearDown(() async => tmp.delete(recursive: true));

  Future<({File part, File? lock})> slot(String token, {bool stable = true}) =>
      AppController.resolveDownloadPartSlot(
        blobId: 'blob-1',
        tmpDir: tmp,
        legacyToken: token,
        stable: stable,
      );

  test('без доли — прежнее имя контроллера, без замка', () async {
    final s = await slot('aaaa', stable: false);
    expect(p.basename(s.part.path), 'att_part_aaaa_blob-1.bin');
    expect(s.lock, isNull);
  });

  test('с долей — одно имя на blob для любых контроллеров; замок делит', () async {
    final first = await slot('aaaa');
    expect(p.basename(first.part.path), 'att_part_v2_blob-1.bin');
    expect(first.lock!.existsSync(), isTrue);
    // «Новый контроллер после перезапуска», пока прежний ещё жив, — не пишет
    // в тот же файл.
    final second = await slot('bbbb');
    expect(p.basename(second.part.path), 'att_part_bbbb_blob-1.bin');
    expect(second.lock, isNull);
    // Прежний закончил — следующий берёт тот же кусок (докачка).
    await first.lock!.delete();
    final third = await slot('cccc');
    expect(third.part.path, first.part.path);
  });

  test('брошенный замок (старше 10 минут) перехватывается', () async {
    final first = await slot('aaaa');
    await first.lock!.setLastModified(
      DateTime.now().subtract(const Duration(minutes: 11)),
    );
    final again = await slot('dddd');
    expect(again.part.path, first.part.path);
    expect(again.lock, isNotNull);
  });
}
