// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Умные правки ✨ (Э4 «Студии текста», 29.11.2026): защита кусков, подсказки,
// проверка ответа и канал (подменён).

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/text_studio/smart_edit_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('protect / restore', () {
    test('ссылки, упоминания и код уходят в метки и возвращаются', () {
      const text = 'Привет @anna_k, смотри https://ex.com/a?b=1. '
          'Код `x = 1` и [тут](https://ya.ru/p) ok';
      final p = SmartEditText.protect(text);
      expect(p.text, isNot(contains('https://')));
      expect(p.text, isNot(contains('@anna_k')));
      expect(p.text, isNot(contains('`x = 1`')));
      // Точка после адреса — знак предложения, остаётся снаружи.
      expect(p.text, contains('⟦2⟧.'));
      // Текст ссылки виден модели, адрес — нет.
      expect(p.text, contains('[тут](⟦4⟧)'));
      expect(p.pieces[2], 'https://ex.com/a?b=1');
      expect(SmartEditText.restore(p.text, p.pieces), text);
    });

    test('блок кода — одной меткой', () {
      const text = 'До\n```\nfoo(**x**)\n```\nпосле';
      final p = SmartEditText.protect(text);
      expect(p.pieces.length, 1);
      expect(p.pieces[1], '```\nfoo(**x**)\n```');
    });

    test('значки разметки НЕ прячутся', () {
      final p = SmartEditText.protect('**жирно** и ||спойлер||');
      expect(p.pieces, isEmpty);
      expect(p.text, '**жирно** и ||спойлер||');
    });

    test('почта не считается упоминанием', () {
      final p = SmartEditText.protect('пиши на a@b.cd');
      expect(p.pieces, isEmpty);
    });

    test('кириллическое упоминание и известные токены с пробелом', () {
      final p = SmartEditText.protect(
        '@Иван_П и @Мария Петрова пришли',
        tokens: const ['@Мария Петрова'],
      );
      expect(p.pieces.values, containsAll(['@Иван_П', '@Мария Петрова']));
      expect(p.text, '⟦1⟧ и ⟦2⟧ пришли');
      expect(SmartEditText.restore(p.text, p.pieces), '@Иван_П и @Мария Петрова пришли');
    });

    test('потерянная метка → null', () {
      final p = SmartEditText.protect('см. https://a.com и @bob');
      expect(SmartEditText.restore('см. ⟦1⟧', p.pieces), isNull);
    });

    test('выдуманная метка → null', () {
      final p = SmartEditText.protect('см. https://a.com');
      expect(SmartEditText.restore('⟦1⟧ ⟦7⟧', p.pieces), isNull);
    });

    test('повтор метки допустим, переставленные — тоже', () {
      final p = SmartEditText.protect('@aa и @bb');
      expect(SmartEditText.restore('⟦2⟧, ⟦1⟧, ⟦1⟧', p.pieces), '@bb, @aa, @aa');
    });
  });

  group('проверка ответа', () {
    test('clean снимает метки <text> и пробелы', () {
      expect(SmartEditText.clean('  <text>\nПривет\n</text> '), 'Привет');
      expect(SmartEditText.clean('   '), isNull);
      expect(SmartEditText.clean(null), isNull);
    });

    test('acceptable: пусто и > 3× — брак', () {
      expect(SmartEditText.acceptable('', 'abc'), isFalse);
      final input = 'a' * 20;
      expect(SmartEditText.acceptable('b' * 60, input), isTrue);
      expect(SmartEditText.acceptable('b' * 61, input), isFalse);
      // Короткий вход: предел не меньше 40 знаков.
      expect(SmartEditText.acceptable('b' * 40, 'abc'), isTrue);
      expect(SmartEditText.acceptable('b' * 41, 'abc'), isFalse);
    });
  });

  group('подсказки', () {
    test('у каждого действия своя задача, язык ответа назван', () {
      final tasks = <String>{};
      for (final a in SmartEditAction.values) {
        final prompt = SmartEditText.buildPrompt(
          protectedText: 'Т',
          action: a,
          languageCode: 'ru',
          customInstruction: 'вежливее',
        );
        expect(prompt, contains('Answer in Russian.'));
        expect(prompt, endsWith('<text>\nТ\n</text>'));
        tasks.add(SmartEditText.taskFor(a, customInstruction: 'вежливее'));
      }
      expect(tasks.length, SmartEditAction.values.length);
    });

    test('указания требуют сохранить разметку и метки', () {
      final s = SmartEditText.systemInstructions('uk');
      expect(s, contains('Write in Ukrainian'));
      for (final m in ['**', '__', '~~', '```', '||', '"> "', '[label](url)', '⟦1⟧']) {
        expect(s, contains(m));
      }
    });

    test('неизвестный язык — «тот же, что у текста»', () {
      expect(SmartEditText.languageName('xx'), 'the same language as the text');
      expect(SmartEditText.languageName('pt-BR'), 'Portuguese');
    });

    test('свой запрос: одна строка, без двойных кавычек, ≤ 300', () {
      final s = SmartEditText.sanitizeInstruction('сделай\n"вежливее"  ${'x' * 400}');
      expect(s, isNot(contains('\n')));
      expect(s, isNot(contains('"')));
      expect(s.length, lessThanOrEqualTo(300));
      expect(
        SmartEditText.taskFor(SmartEditAction.custom, customInstruction: 'короче'),
        contains('"короче"'),
      );
    });

    test('исправление — низкая температура', () {
      expect(SmartEditText.temperatureFor(SmartEditAction.fixErrors), lessThan(0.5));
      expect(SmartEditText.temperatureFor(SmartEditAction.friendly), greaterThan(0.5));
    });
  });

  group('канал', () {
    const channel = MethodChannel(SmartEditService.channelName);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    late List<MethodCall> calls;

    setUp(() {
      calls = [];
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    });

    tearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      debugDefaultTargetPlatformOverride = null;
    });

    void mock(Future<Object?> Function(MethodCall call) handler) {
      messenger.setMockMethodCallHandler(channel, (call) {
        calls.add(call);
        return handler(call);
      });
    }

    SmartEditService service({Duration? timeout}) => SmartEditService.forTest(
          channel: channel,
          timeout: timeout ?? const Duration(seconds: 60),
        );

    test('availability: есть, действия разобраны', () async {
      mock((_) async => {
            'available': true,
            'actions': ['fixErrors', 'shorter', 'bogus'],
          });
      final a = await service().availability(languageCode: 'en');
      expect(a.available, isTrue);
      expect(a.actions, {SmartEditAction.fixErrors, SmartEditAction.shorter});
      expect(a.supports(SmartEditAction.summary), isFalse);
      expect(calls.single.arguments, {'language': 'en'});
    });

    test('availability: нет модели, можно скачать', () async {
      mock((_) async => {
            'available': false,
            'reason': 'model_not_ready',
            'downloadable': true,
          });
      final a = await service().availability(languageCode: 'en');
      expect(a.available, isFalse);
      expect(a.reason, 'model_not_ready');
      expect(a.downloadable, isTrue);
    });

    test('availability: ошибка канала и нет моста — без исключений', () async {
      mock((_) async => throw PlatformException(code: 'x'));
      expect((await service().availability()).reason, 'error');
      messenger.setMockMethodCallHandler(channel, null);
      expect((await service().availability()).reason, 'not_ios_or_android');
    });

    test('availability: не телефон — канал не зовётся', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      mock((_) async => {'available': true, 'actions': ['fixErrors']});
      final a = await service().availability();
      expect(a.reason, 'not_ios_or_android');
      expect(calls, isEmpty);
    });

    test('run: метки уходят, ответ собирается обратно', () async {
      mock((call) async {
        final args = call.arguments as Map;
        expect(args['text'], isNot(contains('https://')));
        expect(args['action'], 'fixErrors');
        expect(args['language'], 'ru');
        expect(args['system'], contains('Write in Russian'));
        expect(args['prompt'], contains('<text>'));
        expect(args['temperature'], 0.2);
        return '<text>Превет → Привет, ⟦1⟧ и ⟦2⟧.</text>';
      });
      final out = await service().run(
        text: 'Превет, https://a.com и @bob.',
        action: SmartEditAction.fixErrors,
        languageCode: 'ru',
      );
      expect(out, 'Превет → Привет, https://a.com и @bob.');
    });

    test('run: модель потеряла ссылку → null', () async {
      mock((_) async => 'Привет и @bob');
      final s = service();
      final out = await s.run(
        text: 'Превет, https://a.com и @bob',
        action: SmartEditAction.shorter,
        languageCode: 'ru',
      );
      expect(out, isNull);
      expect(s.lastError, 'lost_placeholder');
    });

    test('run: ответ-ошибка, пусто, разрослось → null', () async {
      final s = service();
      mock((_) async => {'error': 'refused'});
      expect(await s.run(text: 'abc', action: SmartEditAction.formal, languageCode: 'en'), isNull);
      expect(s.lastError, 'refused');
      mock((_) async => '   ');
      expect(await s.run(text: 'abc', action: SmartEditAction.formal, languageCode: 'en'), isNull);
      mock((_) async => 'x' * 50);
      expect(await s.run(text: 'abc', action: SmartEditAction.formal, languageCode: 'en'), isNull);
      expect(s.lastError, 'bad_length');
    });

    test('run: PlatformException → null', () async {
      mock((_) async => throw PlatformException(code: 'boom'));
      expect(
        await service().run(text: 'abc', action: SmartEditAction.clearer, languageCode: 'en'),
        isNull,
      );
    });

    test('run: вышло время → null', () async {
      final never = Completer<Object?>();
      mock((_) => never.future);
      final s = service(timeout: const Duration(milliseconds: 50));
      expect(
        await s.run(text: 'abc', action: SmartEditAction.summary, languageCode: 'en'),
        isNull,
      );
      expect(s.lastError, 'timeout');
    });

    test('run: пустой текст, длинный текст, пустой свой запрос — канал не зовётся', () async {
      mock((_) async => 'ok');
      final s = service();
      expect(await s.run(text: '  ', action: SmartEditAction.shorter, languageCode: 'en'), isNull);
      expect(
        await s.run(
          text: 'a' * (SmartEditText.maxInputChars + 1),
          action: SmartEditAction.shorter,
          languageCode: 'en',
        ),
        isNull,
      );
      expect(
        await s.run(
          text: 'abc',
          action: SmartEditAction.custom,
          customInstruction: '  ',
          languageCode: 'en',
        ),
        isNull,
      );
      expect(calls, isEmpty);
    });

    test('run: свой запрос доходит до канала', () async {
      mock((call) async {
        final args = call.arguments as Map;
        expect(args['instruction'], 'сделай вежливее');
        expect(args['prompt'], contains('"сделай вежливее"'));
        return 'Будьте добры';
      });
      expect(
        await service().run(
          text: 'Дай',
          action: SmartEditAction.custom,
          customInstruction: ' сделай\nвежливее ',
          languageCode: 'ru',
        ),
        'Будьте добры',
      );
    });

    test('download: только Android', () async {
      mock((_) async => true);
      expect(await service().download(languageCode: 'en'), isFalse);
      expect(calls, isEmpty);
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(await service().download(languageCode: 'en'), isTrue);
      expect(calls.single.method, 'download');
    });
  });
}
