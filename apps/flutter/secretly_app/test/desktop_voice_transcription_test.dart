// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// 🔴 РАСШИФРОВКА ГОЛОСОВЫХ НА ПК (01.12.2026, C7 паритета с 1.9.2).
//
//   · на macOS — тот же канал и тот же ответ, что у iPhone, и ТОЛЬКО на
//     устройстве (`requiresOnDeviceRecognition`): звук не уходит в Apple;
//   · у ПК нет Whisper — после отказа Apple модель не качается;
//   · кнопка и текст — общие виджеты телефона (кэш, Premium, пробные);
//   · на Windows распознавания на устройстве нет — и кнопки нет;
//   · у телефона поведение прежнее (условия только дописаны macOS).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String p) => File(p).readAsStringSync();

void main() {
  test('🔴 Mac распознаёт только на устройстве, тем же каналом, что iPhone', () {
    final swift = _read('macos/Runner/MainFlutterWindow.swift');
    expect(swift, contains('name: "secretly/speech_transcribe"'));
    expect(swift, contains('request.requiresOnDeviceRecognition = true'));
    expect(swift, contains('guard recognizer.supportsOnDeviceRecognition'));
    expect(swift, contains('speechTranscribeBridge.attach('));
    // Без объяснения macOS не спросит разрешения — и отказал бы молча.
    final plist = _read('macos/Runner/Info.plist');
    expect(plist, contains('NSSpeechRecognitionUsageDescription'));
  });

  test('🔴 на Mac — путь Apple, без отката на Whisper', () {
    final svc = _read('lib/ui/voice/voice_transcription.dart');
    expect(svc, contains('if (Platform.isIOS || Platform.isMacOS) {'));
    expect(svc, contains('if (Platform.isMacOS) return null;'));
    // Откат на Whisper стоит ПОСЛЕ отказа Apple и ДО загрузки модели.
    expect(
      svc.indexOf('if (Platform.isMacOS) return null;'),
      lessThan(svc.indexOf('if (!await ensureModel()) return null;')),
    );
  });

  test('кнопка — только на macOS, общий контроллер телефона', () {
    final chats = _read('lib/ui/desktop/app/desktop_chats_section.dart');
    expect(chats, contains('!kVoiceTranscriptionAvailable || !Platform.isMacOS'));
    expect(chats, contains('VoiceTranscriptionController('));
    // Контроллеры не текут при смене переписки.
    expect(chats, contains('_disposeVoiceTx();'));
    final bubble = _read('lib/ui/desktop/chat/message_bubble.dart');
    expect(bubble, contains('VoiceTranscriptionIconButton('));
    expect(bubble, contains('VoiceTranscriptionBody('));
  });
}
