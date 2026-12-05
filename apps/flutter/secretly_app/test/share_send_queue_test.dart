// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т2.1 (п. 25): «Поделиться» — в ту же фоновую очередь,
// что и скрепка: окно «Отправка…» не ждёт загрузки, чат открывается сразу.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/app/platform_share_target.dart';
import 'package:secretly_app/app/share_send_queue.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('share_q_'));
  tearDown(() => dir.deleteSync(recursive: true));

  PlatformSharedFile file(String name, String mime) {
    final f = File(p.join(dir.path, name))..writeAsBytesSync([1, 2, 3]);
    return PlatformSharedFile(path: f.path, mime: mime, name: name);
  }

  test('два снимка — альбом, документ — отдельно, текст — подписью', () async {
    final c = AppController();
    final n = await enqueueSharedFilesForSend(
      controller: c,
      files: [
        file('a.jpg', 'image/jpeg'),
        file('b.mp4', 'video/mp4'),
        file('report.pdf', 'application/pdf'),
        const PlatformSharedFile(path: '/нет/файла.png', mime: 'image/png'),
      ],
      convoId: 'C',
      targetId: 'PEER',
      isGroup: false,
      caption: 'смотри',
    );
    expect(n, 3);
    final albums = c.pendingPhotoAlbumUploadsFor('C');
    expect(albums, hasLength(1));
    expect(albums.single.items.map((i) => p.basename(i.filePath)), [
      'a.jpg',
      'b.mp4',
    ]);
    expect(albums.single.items.first.caption, 'смотри');
    expect(albums.single.items.first.asFile, isFalse);
    final singles = c.pendingPhotoUploadsFor('C');
    final doc = singles.firstWhere((u) => u.filePath.endsWith('report.pdf'));
    expect(doc.asFile, isTrue);
    expect(doc.filename, 'report.pdf');
    expect(doc.caption, isEmpty);
  });

  test('один ролик — как ролик (не документ), с подписью', () async {
    final c = AppController();
    final n = await enqueueSharedFilesForSend(
      controller: c,
      files: [file('v.mov', 'video/quicktime')],
      convoId: 'G',
      targetId: 'G',
      isGroup: true,
      caption: 'тут',
    );
    expect(n, 1);
    final u = c.pendingPhotoUploadsFor('G').single;
    expect(u.asFile, isFalse);
    expect(u.filename, isNull);
    expect(u.caption, 'тут');
    expect(u.isGroup, isTrue);
  });

  test('ни одного существующего файла — ничего не ставится', () async {
    final c = AppController();
    final n = await enqueueSharedFilesForSend(
      controller: c,
      files: const [PlatformSharedFile(path: '/нет/x.jpg', mime: 'image/jpeg')],
      convoId: 'C',
      targetId: 'PEER',
      isGroup: false,
    );
    expect(n, 0);
    expect(c.pendingPhotoUploadsFor('C'), isEmpty);
  });

  test('main: «Поделиться» больше не ждёт отправку и не закрывает чужой маршрут', () {
    final main = File('lib/main.dart').readAsStringSync();
    final i = main.indexOf('Future<void> _sendIncomingSharePayload(');
    final body = main.substring(i, main.indexOf('void _openRoomInvite('));
    expect(body, contains('enqueueSharedFilesForSend('));
    expect(body, isNot(contains('rootNavigator: true).pop()')));
    expect(body, isNot(contains('await _controller.sendAttachmentFiles(')));
    expect(body, contains('unawaited(_openConvoById(conversation.convoId));'));
  });
}
