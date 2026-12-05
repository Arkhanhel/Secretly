// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Аудит 27.11.2026, п. 14: отмена отправки видео не останавливала FFmpeg, а
// ожидание конца сессии не имело предела — зависший кодер держал очередь
// чата до перезапуска.
import 'dart:async';

import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/media/video_compressor.dart';

void main() {
  const poll = Duration(milliseconds: 10);

  test('отмена останавливает сессию, не дожидаясь её конца', () async {
    var canceled = false;
    var sessionCancels = 0;
    final never = Completer<ReturnCode?>();
    final f = VideoCompressor.awaitSession(
      done: never.future,
      lastActivity: DateTime.now,
      cancelSession: () async => sessionCancels++,
      isCanceled: () => canceled,
      poll: poll,
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
    canceled = true;
    final r = await f.timeout(const Duration(seconds: 2));
    expect(r.stopped, isTrue);
    expect(r.canceled, isTrue);
    expect(sessionCancels, 1);
  });

  test('без статистики дольше предела — сессия зависла', () async {
    var cancels = 0;
    final stale = DateTime.now().subtract(const Duration(seconds: 5));
    final r = await VideoCompressor.awaitSession(
      done: Completer<ReturnCode?>().future,
      lastActivity: () => stale,
      cancelSession: () async => cancels++,
      stall: const Duration(seconds: 1),
      poll: poll,
    ).timeout(const Duration(seconds: 2));
    expect(r.stalled, isTrue);
    expect(r.stopped, isTrue);
    expect(cancels, 1);
  });

  test('обычный конец — код возврата, сессию не трогаем', () async {
    var cancels = 0;
    final r = await VideoCompressor.awaitSession(
      done: Future.value(ReturnCode(ReturnCode.success)),
      lastActivity: DateTime.now,
      cancelSession: () async => cancels++,
      isCanceled: () => false,
      poll: poll,
    );
    expect(r.stopped, isFalse);
    expect(ReturnCode.isSuccess(r.returnCode), isTrue);
    expect(cancels, 0);
  });
}
