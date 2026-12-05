// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/voice/voice_transcript_polish.dart';

TxSegment seg(String t, int startMs, int endMs, {double noSpeech = 0}) =>
    TxSegment(
      text: t,
      start: Duration(milliseconds: startMs),
      end: Duration(milliseconds: endMs),
      noSpeechProbability: noSpeech,
    );

void main() {
  group('языки человека', () {
    test('язык приложения первым, без повторов, только поддержанные', () {
      expect(
        preferredWhisperLanguages(
          appLanguage: 'ru',
          deviceLanguages: ['uk', 'ru', 'pt_BR', 'xx', 'zh-Hans'],
        ),
        ['ru', 'uk', 'pt', 'zh'],
      );
      expect(preferredWhisperLanguages(), isEmpty);
    });

    test('«болгарский» у русскоязычного — ошибка, английский — нет', () {
      const pref = ['ru', 'uk'];
      expect(
        shouldRetryWithPreferredLanguage(detected: 'bg', probability: -1, preferred: pref),
        isTrue,
      );
      expect(preferredLanguageFor('bg', pref), 'ru');
      expect(preferredLanguageFor('uk', ['en', 'uk']), 'uk');
      expect(
        shouldRetryWithPreferredLanguage(detected: 'en', probability: -1, preferred: pref),
        isFalse,
      );
      expect(
        shouldRetryWithPreferredLanguage(detected: 'uk', probability: -1, preferred: pref),
        isFalse,
        reason: 'свой язык',
      );
      expect(
        shouldRetryWithPreferredLanguage(detected: 'unknown', probability: -1, preferred: pref),
        isTrue,
      );
      // С уверенностью модели: ниже 0,8 — свой язык.
      expect(
        shouldRetryWithPreferredLanguage(detected: 'en', probability: 0.5, preferred: pref),
        isTrue,
      );
      expect(
        shouldRetryWithPreferredLanguage(detected: 'bg', probability: -1, preferred: const []),
        isFalse,
      );
    });

    test('образец грамотной речи — с запятыми и без имён', () {
      for (final l in ['ru', 'uk', 'en', 'de', 'fr', 'es', 'pt', 'pl', 'be']) {
        final p = initialPromptFor(l)!;
        expect(p.contains(','), isTrue, reason: l);
        expect(p.length, lessThan(120), reason: l);
      }
      expect(initialPromptFor(null), isNull);
      expect(initialPromptFor('ja'), isNull);
    });
  });

  group('сборка текста', () {
    test('выдуманные фразы на тишине выкидываются, настоящие — нет', () {
      final t = assembleTranscript([
        seg('привет, как дела?', 0, 2000),
        seg(' Продолжение следует...', 2100, 4000),
        seg('Субтитры сделал DimaTorzok', 4100, 6000),
        seg('[музыка]', 6100, 7000),
        seg('Спасибо, что позвонил.', 7100, 9000),
      ]);
      // Выкинутое лежало в тишине — после неё новый абзац.
      expect(t, 'Привет, как дела?\n\nСпасибо, что позвонил.');
    });

    test('модель считает кусок тишиной — короткий выкидывается', () {
      expect(
        assembleTranscript([
          seg('Да.', 0, 800, noSpeech: 0.9),
          seg('Встречаемся в шесть.', 900, 2500),
        ]),
        'Встречаемся в шесть.',
      );
    });

    test('пустота и одна тишина — null', () {
      expect(assembleTranscript(const []), isNull);
      expect(assembleTranscript([seg('Продолжение следует...', 0, 2000)]), isNull);
    });

    test('пауза ≥ 1,5 с — новый абзац', () {
      final t = assembleTranscript([
        seg('Первое дело сделал.', 0, 3000),
        seg('И второе тоже.', 3200, 5000),
        seg('а теперь о другом.', 7000, 9000),
      ]);
      expect(t, 'Первое дело сделал. И второе тоже.\n\nА теперь о другом.');
    });

    test('длинный абзац делится на конце предложения', () {
      final long = 'слово ' * 80;
      final t = assembleTranscript([
        seg('${long.trim()}.', 0, 10000),
        seg('Следующее предложение.', 10100, 12000),
      ])!;
      expect(t.split('\n\n'), hasLength(2));
    });

    test('зацикленный повтор обрезается на втором', () {
      final t = assembleTranscript([
        seg('Алло.', 0, 500),
        seg('Алло.', 600, 1100),
        seg('Алло.', 1200, 1700),
        seg('Алло.', 1800, 2300),
      ]);
      expect(t, 'Алло. Алло.');
    });
  });

  test('сервис: определение языка, лучший из вариантов, без меток неречи', () {
    final svc = File('lib/ui/voice/voice_transcription.dart').readAsStringSync();
    expect(svc.contains('detectOnly: true'), isTrue);
    expect(svc.contains('WhisperSamplingStrategy.beamSearch'), isTrue);
    expect(svc.contains('suppressNonSpeechTokens: true'), isTrue);
    expect(svc.contains('initialPrompt: initialPromptFor('), isTrue);
    expect(svc.contains('assembleTranscript('), isTrue);
    expect(svc.contains('silenceremove='), isTrue);
    // Фильтр тишины не сработал — перегон как раньше, без него.
    expect(svc.contains('for (final filter in <String?>[trim, null])'), isTrue);
  });
}
