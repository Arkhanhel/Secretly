// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/build_variant.dart';

/// 29.11.2026, правки владельца: медиа открываются без задержки двойного
/// касания; голосовые — полоски уже и серые у собеседника; бегунок не
/// отскакивает назад при старте.
void main() {
  final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
  final ctl = File('lib/app/app_controller.dart').readAsStringSync();

  test('у фото и видео нет двойного касания (оно держало касание 300 мс)', () {
    for (final child in ['child: _ImageGroupBubble(', 'child: _ImageAttachmentBubble(']) {
      final i = chat.indexOf(child);
      expect(i, greaterThan(0));
      final before = chat.substring(i - 400, i);
      expect(before.contains('onDoubleTapAction: null,'), isTrue, reason: child);
    }
  });

  test('полоски голосового: уже, у собеседника — цветом текста пузыря', () {
    final i = chat.indexOf('SeekableAudioWaveform(');
    final body = chat.substring(i, i + 1400);
    expect(body.contains('barWidth: 2,'), isTrue);
    expect(body.contains('barSpacing: 1.5,'), isTrue);
    expect(body.contains(': fg.withValues(alpha: 0.88),'), isTrue);
    expect(body.contains(': fg.withValues(alpha: 0.30),'), isTrue);
    expect(body.contains('0x8C7FD0FF'), isFalse, reason: 'голубой убран');
  });

  test('своя отправка из глубины ленты — прокрутка к низу', () {
    final helper = chat.indexOf('void _scrollToLatestAfterOwnSend()');
    expect(helper, greaterThan(0));
    final body = chat.substring(helper, helper + 300);
    expect(body.contains('_distanceFromLatest <= 1'), isTrue,
        reason: 'у самого низа ничего не делает');
    // Текст, стикер, GIF, голосовое, видеокружок.
    expect('_scrollToLatestAfterOwnSend();'.allMatches(chat).length, 5);
    final send = chat.indexOf('Future<void> _sendInner(');
    final sendHead = chat.substring(send, send + 700);
    expect(sendHead.contains('_scrollToLatestAfterOwnSend();'), isTrue);
  });

  test('расшифровка голосовых вернулась, диктовка — нет, модель не качается молча', () {
    expect(kVoiceTranscriptionAvailable, isTrue);
    expect(kVoiceDictationAvailable, isFalse);
    expect(chat.contains('if (!kVoiceDictationAvailable) return null;'), isTrue);
    expect(chat.contains('Platform.isAndroid && kVoiceDictationAvailable'), isTrue);
    final toggle =
        File('lib/ui/voice/voice_transcription_toggle.dart').readAsStringSync();
    expect(toggle.contains('AdaptiveIcons.voice_transcribe'), isTrue);
    expect(toggle.contains('width: 40'), isTrue, reason: 'зона как у перевода');
    // Премиум как раньше: без подписки — замочек и страница покупки.
    expect(toggle.contains('showPaywall(context, PaywallTrigger.general)'), isTrue);
  });

  test('бегунок: шаг назад без перемотки в первые 1,5 с не показывается', () {
    final i = ctl.indexOf('_sharedAudioPositionSub = _sharedAudioPlayer.positionStream.listen((');
    final body = ctl.substring(i, i + 1400);
    expect(body.contains('nowMs - _sharedAudioPlayStartedAtMs < 1500'), isTrue);
    expect(body.contains('nowMs - _sharedAudioSeekAtMs > 1000'), isTrue);
    expect('_sharedAudioPlayer.seek('.allMatches(ctl).length, 1,
        reason: 'все перемотки — через _sharedAudioSeek');
    expect('_sharedAudioPlayer.play()'.allMatches(ctl).length, 1,
        reason: 'все запуски — через _sharedAudioPlay');
  });
}
