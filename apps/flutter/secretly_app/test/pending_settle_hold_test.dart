// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// 27.11.2026, «пузырь исчезает и появляется снова». Контроллер убирал
// заготовку, как только сообщение записано, а лента ещё показывала прежний
// снимок базы — без этой строки: на экране не было НИ заготовки, НИ пузыря.
// Теперь ушедшая после записи заготовка держится, пока строка не придёт в
// ленту (не дольше 4 с); отменённые и несостоявшиеся — нет.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _slice(String s, String from, [int len = 4000]) {
  final i = s.indexOf(from);
  expect(i, greaterThanOrEqualTo(0), reason: from);
  return s.substring(i, (i + len).clamp(0, s.length));
}

void main() {
  final chat = File('lib/ui/chat_screen.dart').readAsStringSync();

  test('заготовки на экране — живые плюс ждущие своей строки', () {
    for (final g in [
      'List<PendingPhotoAlbumUpload> get _pendingPhotoAlbums => _withSettling(',
      'List<PendingPhotoUpload> get _pendingPhotos => _withSettling(',
      'List<PendingAudioUpload> get _pendingAudio => _withSettling(',
    ]) {
      expect(chat, contains(g));
    }
  });

  test('держатся только записанные; отменённые и сбойные — нет', () {
    final c = _slice(chat, 'void _captureSettlingPending() {', 2600);
    expect(c, contains('p.cancelToken.isCanceled || p.failed'));
    expect(c, contains('a.allCanceled'));
    expect(c, contains("(p.payloadEventId ?? '').trim().isEmpty"));
    expect(c, contains('_kSettlingPendingMaxMs + 50'));
  });

  test('отпускаются, когда строка в ленте или вышел срок; после кадра', () {
    final r = _slice(chat, 'bool _releaseSettlingPending(List<_TimelineEntry> timeline) {', 1800);
    expect(r, contains('ids.every(inTimeline.contains)'));
    expect(r, contains('inTimeline.contains(p.payloadEventId)'));
    expect(r, contains("expired('p:\${p.id}')"));
    final s = _slice(chat, 'void _scheduleSettlingRelease(', 600);
    expect(s, contains('addPostFrameCallback'));
    // Лента зовёт отпускание с тем снимком, что показывает.
    expect(chat, contains('_lastTimeline = timeline;\n                                  _scheduleSettlingRelease(timeline);'));
    // Подписка ловит уход заготовки до сверки подписи.
    final sub = _slice(chat, '_pendingUploadsSub = widget.controller.pendingUploadsChanged.listen((', 300);
    expect(sub.indexOf('_captureSettlingPending();'), lessThan(sub.indexOf('_pendingUploadsSignature()')));
  });
}
