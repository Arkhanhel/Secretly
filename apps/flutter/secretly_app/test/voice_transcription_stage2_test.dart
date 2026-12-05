// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/voice/voice_transcript_polish.dart';
import 'package:secretly_app/ui/voice/voice_transcription.dart';
import 'package:secretly_app/ui/voice/voice_transcription_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Расшифровка голосовых, этап 2 (29.11.2026).
void main() {
  group('мат', () {
    test('закрывается звёздочками, первая буква остаётся', () {
      expect(maskProfanity('ну блять, опять'), 'ну б****, опять');
      expect(maskProfanity('Нахуй это'), 'Н**** это');
      expect(maskProfanity('what the fuck'), 'what the f***');
      expect(maskProfanity('заебись!'), 'з******!');
    });

    test('обычные слова не трогаются', () {
      for (final w in [
        'мандарин', 'учеба', 'команда', 'потребуется', 'сукно', 'бляха',
        'hello', 'dictionary', 'ребёнок', 'скребу', 'оскорблять', 'shiitake',
      ]) {
        expect(maskProfanity(w), w, reason: w);
      }
    });
  });

  group('настройки и пробные', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      VoiceTranscriptionPrefs.instance.debugReset();
    });

    test('по умолчанию: язык авто, без мата-фильтра, авто выключено, точно', () async {
      final p = VoiceTranscriptionPrefs.instance;
      await p.load();
      expect(p.language, 'auto');
      expect(p.hideProfanity, isFalse);
      expect(p.auto, VoiceAutoTranscribe.off);
      expect(p.accurate, isTrue);
    });

    test('пробные: две в неделю, с понедельника заново', () async {
      final p = VoiceTranscriptionPrefs.instance;
      await p.load();
      final wed = DateTime(2026, 12, 2); // среда
      expect(p.freeLeft(wed), kVoiceTxFreePerWeek);
      expect(await p.takeFree(wed), isTrue);
      expect(await p.takeFree(wed), isTrue);
      expect(await p.takeFree(wed), isFalse);
      expect(p.freeLeft(DateTime(2026, 12, 6)), 0, reason: 'воскресенье той же недели');
      expect(p.freeLeft(DateTime(2026, 12, 7)), kVoiceTxFreePerWeek, reason: 'понедельник');
    });

    test('модель, уронившая приложение, больше не грузится', () async {
      final p = VoiceTranscriptionPrefs.instance;
      await p.load();
      await p.markWhisperLoading('small-q5_1');
      // Вылет: отметка осталась, приложение перезапущено.
      p.debugReset();
      await p.load();
      expect(p.whisperBroken('small-q5_1'), isTrue);
      expect(p.whisperBroken('base'), isFalse);
      // Удачная работа отметку снимает.
      await p.markWhisperLoading('base');
      await p.markWhisperLoaded();
      p.debugReset();
      await p.load();
      expect(p.whisperBroken('base'), isFalse);
    });

    test('выбор сохраняется', () async {
      final p = VoiceTranscriptionPrefs.instance;
      await p.load();
      await p.setLanguage('UK');
      await p.setAuto(VoiceAutoTranscribe.wifi);
      await p.setHideProfanity(true);
      await p.setAccurate(false);
      p.debugReset();
      await p.load();
      expect(p.language, 'uk');
      expect(p.auto, VoiceAutoTranscribe.wifi);
      expect(p.hideProfanity, isTrue);
      expect(p.accurate, isFalse);
    });
  });

  test('модели: прибитые размеры и суммы, точная — small', () {
    expect(WhisperModelSpec.small.name, 'small-q5_1');
    expect(WhisperModelSpec.small.sizeBytes, 190085487);
    expect(WhisperModelSpec.small.sha256Hex, hasLength(64));
    expect(WhisperModelSpec.base.sizeBytes, 147951465);
  });

  group('проводка', () {
    final svc = File('lib/ui/voice/voice_transcription.dart').readAsStringSync();
    final toggle =
        File('lib/ui/voice/voice_transcription_toggle.dart').readAsStringSync();
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    final ctl = File('lib/app/app_controller.dart').readAsStringSync();
    final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();

    test('iPhone: сначала Apple, звук только на телефоне', () {
      expect(svc.contains("MethodChannel('secretly/speech_transcribe')"), isTrue);
      // 01.12.2026: тот же путь Apple и на Mac (ПК).
      expect(svc.contains('if (Platform.isIOS || Platform.isMacOS) {'), isTrue);
      expect(swift.contains('request.requiresOnDeviceRecognition = true'), isTrue);
      expect(swift.contains('"secretly/speech_transcribe"'), isTrue);
      for (final l in ['en', 'ru', 'uk', 'de', 'es', 'fr', 'pt', 'pt-BR']) {
        final strings =
            File('ios/Runner/$l.lproj/InfoPlist.strings').readAsStringSync();
        expect(strings.contains('NSSpeechRecognitionUsageDescription'), isTrue,
            reason: l);
      }
    });

    test('Whisper без видеоускорения; Apple: диктовка для русского; отклик с главного', () {
      expect(svc.contains('WhisperConfig(useGpu: false, useFlashAttention: false)'), isTrue);
      expect(svc.contains('prefs.whisperBroken(_spec.name)'), isTrue);
      expect(swift.contains('DictationTranscriber('), isTrue);
      expect(swift.contains('DispatchQueue.main.async { result(value) }'), isTrue);
    });

    test('расшифровки идут по одной', () {
      expect(svc.contains('_queueTail'), isTrue);
    });

    test('пробные тратятся только на удачную; замочек — когда их нет', () {
      expect(toggle.contains('if (ok && trial) await prefs.takeFree();'), isTrue);
      expect(toggle.contains('!tx.canTranscribe'), isTrue);
    });

    test('автоматически — только входящие, Premium и по выбору сети', () {
      final i = toggle.indexOf('Future<void> _maybeAutoTranscribe()');
      final body = toggle.substring(i, i + 900);
      expect(body.contains('!incoming'), isTrue);
      expect(body.contains('!unlocked'), isTrue);
      expect(body.contains('ConnectivityResult.wifi'), isTrue);
      expect(chat.contains('incoming:'), isTrue);
    });

    test('мат скрывается на показе, текст выделяется', () {
      expect(toggle.contains('maskProfanity(raw)'), isTrue);
      expect(toggle.contains('SelectableText('), isTrue);
    });

    test('кружки с расшифровкой, поиск по расшифровкам', () {
      final vn = chat.indexOf('child: VideoNoteBubble(');
      expect(chat.substring(vn, vn + 8000).contains('VoiceTranscriptionIconButton('),
          isTrue);
      expect(ctl.contains('.cachedTranscript(key)'), isTrue);
    });
  });
}
