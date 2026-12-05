// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/text_studio/studio_diff.dart';
import 'package:secretly_app/ui/chat/text_studio/studio_draft_history.dart';
import 'package:secretly_app/ui/chat/text_studio/studio_markup.dart';
import 'package:secretly_app/ui/chat/text_studio/studio_text_controller.dart';
import 'package:secretly_app/ui/chat/text_studio/studio_typography.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// «Студия текста» (docs/TZ_TEXT_STUDIO_2026-11-29.md), 29.11.2026.
TextEditingValue v(String text, int start, [int? end]) => TextEditingValue(
      text: text,
      selection: TextSelection(baseOffset: start, extentOffset: end ?? start),
    );

void main() {
  group('строчные стили', () {
    test('ставится вокруг выделения, пробелы — снаружи', () {
      final r = toggleInline(v('привет мир ', 0, 11), StudioInline.bold);
      expect(r.text, '**привет мир** ');
    });

    test('повторное нажатие снимает, а не добавляет вторые значки', () {
      final once = toggleInline(v('слово', 0, 5), StudioInline.italic);
      expect(once.text, '__слово__');
      final twice = toggleInline(once, StudioInline.italic);
      expect(twice.text, 'слово');
      // Выделено только слово внутри значков.
      final inner = toggleInline(v('**жир**', 2, 5), StudioInline.bold);
      expect(inner.text, 'жир');
      expect(isInlineActive(v('**жир**', 2, 5), StudioInline.bold), isTrue);
    });

    test('без выделения — пара значков, курсор между', () {
      final r = toggleInline(v('a ', 2), StudioInline.spoiler);
      expect(r.text, 'a ||||');
      expect(r.selection.baseOffset, 4);
    });

    test('несколько строк — значки на каждой, список снаружи', () {
      final r = toggleInline(v('• один\n\n• два', 0, 13), StudioInline.bold);
      expect(r.text, '• **один**\n\n• **два**');
    });
  });

  group('строки', () {
    test('список ставится и снимается на всех строках', () {
      final on = toggleLine(v('раз\nдва', 0, 7), StudioLine.bullet);
      expect(on.text, '• раз\n• два');
      final off = toggleLine(on, StudioLine.bullet);
      expect(off.text, 'раз\nдва');
    });

    test('нумерация идёт с 1, другой список заменяется', () {
      final r = toggleLine(v('• раз\n• два\n• три', 0, 17), StudioLine.numbered);
      expect(r.text, '1. раз\n2. два\n3. три');
    });

    test('цитата и чек-лист', () {
      expect(toggleLine(v('мысль', 2), StudioLine.quote).text, '> мысль');
      final c = toggleLine(v('купить хлеб', 0), StudioLine.check);
      expect(c.text, '☐ купить хлеб');
      expect(toggleCheckAtCaret(c.copyWith(selection: const TextSelection.collapsed(offset: 0))).text,
          '☑ купить хлеб');
    });
  });

  group('продолжение списков', () {
    final f = StudioListContinuation();
    TextEditingValue enter(String before) {
      final old = TextEditingValue(text: before, selection: TextSelection.collapsed(offset: before.length));
      final next = TextEditingValue(text: '$before\n', selection: TextSelection.collapsed(offset: before.length + 1));
      return f.formatEditUpdate(old, next);
    }

    test('Enter продолжает пункт и номер', () {
      expect(enter('• хлеб').text, '• хлеб\n• ');
      expect(enter('1. раз\n2. два').text, '1. раз\n2. два\n3. ');
      expect(enter('☑ готово').text, '☑ готово\n☐ ');
      expect(enter('> цитата').text, '> цитата\n> ');
    });

    test('Enter на пустом пункте завершает список', () {
      final r = enter('• хлеб\n• ');
      expect(r.text, '• хлеб\n');
      expect(r.selection.baseOffset, r.text.length);
    });

    test('обычный текст не трогается', () {
      expect(enter('просто текст').text, 'просто текст\n');
    });
  });

  group('ссылки и снятие форматирования', () {
    test('ссылка с подписью; адрес без схемы — https', () {
      expect(normalizeLinkUrl('example.com/a'), 'https://example.com/a');
      expect(normalizeLinkUrl('javascript:alert(1)'), isNull);
      expect(normalizeLinkUrl('не адрес'), isNull);
      final r = insertLink(v('смотри тут', 7, 10), label: 'тут', url: 'https://a.io');
      expect(r.text, 'смотри [тут](https://a.io)');
    });

    test('снимается всё, адреса с __ остаются целыми', () {
      final r = clearFormatting(v('**жир** и __курс__ https://a.com/__x__\n• пункт\n> цит', 0));
      expect(r.text, 'жир и курс https://a.com/__x__\nпункт\nцит');
    });
  });

  test('счётчики и деление на части', () {
    final s = StudioStats.of('Привет, мир!\n\nВторой абзац.');
    expect(s.words, 4);
    expect(s.paragraphs, 2);
    expect(countParagraphs('a\nb\n\nc'), 3);
    final long = List<String>.generate(30, (i) => 'Абзац номер $i. ${'слово ' * 40}').join('\n\n');
    final parts = splitForSending(long, limit: 1000);
    expect(parts.length, greaterThan(1));
    for (final p in parts) {
      expect(p.runes.length, lessThanOrEqualTo(1000));
    }
    expect(parts.join(' ').replaceAll(RegExp(r'\s+'), ' '),
        long.replaceAll(RegExp(r'\s+'), ' ').trim());
  });

  group('типографика', () {
    test('ёлочки, тире, многоточие, пробелы (русский)', () {
      final r = applyTypography('Он сказал "привет" - и ушёл...  Вот ,так', lang: 'ru');
      expect(r.contains('«привет»'), isTrue);
      expect(r.contains(' — '), isTrue);
      expect(r.contains('…'), isTrue);
      expect(r.contains(' ,'), isFalse);
      expect(r.contains('  '), isFalse);
    });

    test('английские кавычки и апостроф', () {
      expect(applyTypography('"Hi" it\'s me', lang: 'en'), '“Hi” it’s me');
    });

    test('код и адреса не трогаются', () {
      const t = 'код `a - "b"` тут https://x.io/a--b...';
      expect(applyTypography(t, lang: 'ru'), t);
    });

    test('очистка вставки', () {
      expect(cleanPastedText('a\r\nb\u200B\u00A0c\t\n\n\n\nd  '), 'a\nb c\n\nd  ');
    });
  });

  group('исправления по проверке 29.11', () {
    test('деление на части сохраняет переводы строк в длинном списке', () {
      final list = List<String>.generate(120, (i) => '${i + 1}. Пункт номер ${i + 1} — достаточно длинный текст.').join('\n');
      final parts = splitForSending(list, limit: 1000);
      expect(parts.length, greaterThan(1));
      for (final p in parts) {
        expect(p.runes.length, lessThanOrEqualTo(1000));
        expect(p.contains('\n'), isTrue);
        expect(RegExp(r'\. \d+\. Пункт').hasMatch(p), isFalse, reason: 'пункты не склеились в строку');
      }
      expect(parts.join('\n'), list);
    });

    test('тире прямой речи — не пункт списка', () {
      expect(linePrefixOf('— Привет, — сказал он.'), isNull);
      final f = StudioListContinuation();
      const before = '— Реплика';
      final r = f.formatEditUpdate(
        const TextEditingValue(text: before, selection: TextSelection.collapsed(offset: 9)),
        const TextEditingValue(text: '$before\n', selection: TextSelection.collapsed(offset: 10)),
      );
      expect(r.text, '$before\n');
    });

    test('открывающая английская кавычка не приклеивается', () {
      expect(applyTypography('He said “hello”', lang: 'en'), 'He said “hello”');
    });

    test('очистка вставки: пробел в конце куска остаётся, набор слова не трогается', () {
      final f = StudioPasteCleanup();
      const old = TextEditingValue(text: 'Дальше', selection: TextSelection.collapsed(offset: 0));
      const pasted = 'Вставленный кусок для теста. ';
      final r = f.formatEditUpdate(
        old,
        const TextEditingValue(text: '$pastedДальше', selection: TextSelection.collapsed(offset: pasted.length)),
      );
      expect(r.text, '$pastedДальше');
      final composing = f.formatEditUpdate(
        old,
        const TextEditingValue(
          text: 'Очень\u00A0длинное слово из голосового ввода Дальше',
          selection: TextSelection.collapsed(offset: 44),
          composing: TextRange(start: 0, end: 44),
        ),
      );
      expect(composing.text.contains('\u00A0'), isTrue, reason: 'идёт набор — не трогаем');
    });
  });

  test('сравнение по словам', () {
    final d = wordDiff('мама мыла раму', 'мама вымыла раму');
    expect(d.map((p) => p.op).toList(), [DiffOp.same, DiffOp.delete, DiffOp.insert, DiffOp.same]);
    expect(d.where((p) => p.op != DiffOp.delete).map((p) => p.text).join(), 'мама вымыла раму');
  });

  group('живая разметка', () {
    test('жирное, спойлер, код, ссылка, список — отрезки; текст не меняется', () {
      final c = StudioTextController(text: '**жир** ||тайна|| `код` [тут](https://a.io)\n• пункт');
      final kinds = c.debugLayers().map((l) => l.$3).toSet();
      expect(kinds.containsAll(<String>{'bold', 'spoiler', 'mono', 'link', 'bullet', 'marker'}), isTrue);
    });

    testWidgets('текст поля побайтно равен строке', (tester) async {
      const text = '**жир** __к__ ~~з~~ ||с|| `м`\n> ц\n1. п';
      final c = StudioTextController(text: text);
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: TextField(controller: c, maxLines: null))));
      final span = c.buildTextSpan(context: tester.element(find.byType(TextField)), withComposing: false);
      expect(span.toPlainText(), text);
      c.setSearch('ж');
      expect(c.searchMatches(), [2]);
    });
  });

  group('история черновика', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('снимки не чаще раза в 30 с, не больше 20', () async {
      var now = DateTime(2026, 11, 29, 12);
      final h = StudioDraftHistory('c1', now: () => now);
      expect(await h.maybeSnapshot('первый вариант'), isTrue);
      expect(await h.maybeSnapshot('первый вариант и ещё'), isFalse);
      now = now.add(const Duration(seconds: 31));
      expect(await h.maybeSnapshot('первый вариант и ещё'), isTrue);
      for (var i = 0; i < 30; i++) {
        now = now.add(const Duration(minutes: 1));
        await h.maybeSnapshot('версия $i — ${'x' * i * 5}');
      }
      expect((await h.load()).length, StudioDraftHistory.maxSnapshots);
      await h.clear();
      expect(await h.load(), isEmpty);
    });
  });

  test('проводка в чате: карандаш в капле поля над эмодзи, с 3-го абзаца', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat.contains('_studioPencil(drop, value.text),'), isTrue);
    expect(chat.contains('countParagraphs(text) >= 3'), isTrue);
    expect(chat.contains('_withTextStudioIsland('), isFalse, reason: 'отдельного островка нет');
    expect(File('lib/ui/chat/text_studio/text_studio_island.dart').existsSync(), isFalse);
    expect(chat.contains('void _expandComposer()'), isTrue);
  });

  test('редактор: формат текста — только значки, понятные всем версиям', () {
    expect(StudioInline.values.map((s) => s.marker).toSet(), <String>{'**', '__', '~~', '`', '||'});
    // Значки ввода — те же, что понимает разбор сообщений.
    final mentions = File('lib/ui/chat_message_mentions.dart').readAsStringSync();
    for (final m in <String>['**', '__', '~~', '||']) {
      expect(mentions.contains("'$m'"), isTrue, reason: m);
    }
    // Вставка и список подключены.
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat.contains('StudioListContinuation()'), isTrue);
    expect(chat.contains('StudioPasteCleanup()'), isTrue);
    expect(LogicalKeyboardKey.enter, isNotNull);
  });
}
