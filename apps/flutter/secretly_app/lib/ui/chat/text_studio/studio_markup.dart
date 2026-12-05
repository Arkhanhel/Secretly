// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Студия текста» (docs/TZ_TEXT_STUDIO_2026-11-29.md): разметка черновика.
///
/// Чистая логика без виджетов — проверяется тестами. Текст остаётся ОБЫЧНОЙ
/// строкой со значками, которые понимают все версии приложения (`**`, `__`,
/// `~~`, `` ` ``, ```` ``` ````, `||`), плюс строки-списки (символы, видны
/// всем) и Э3: цитата `> ` и ссылка `[текст](адрес)`.
library;

import 'package:flutter/services.dart';

/// Строчные стили (вокруг выделения).
enum StudioInline {
  bold('**'),
  italic('__'),
  strike('~~'),
  mono('`'),
  spoiler('||');

  const StudioInline(this.marker);
  final String marker;
}

/// Стили строк (в начале каждой строки выделения).
enum StudioLine {
  bullet('• '),
  numbered('1. '),
  check('☐ '),
  quote('> ');

  const StudioLine(this.prefix);
  final String prefix;
}

final RegExp _numberedRe = RegExp(r'^(\s*)(\d{1,3})\. ');
// «— » сюда не входит: это тире прямой речи, а не пункт списка.
final RegExp _listPrefixRe = RegExp(r'^(\s*)(• |- |☐ |☑ |> |\d{1,3}\. )');

/// Префикс-список строки (с отступом) или `null`.
String? linePrefixOf(String line) => _listPrefixRe.firstMatch(line)?.group(0);

({int start, int end}) _lineBounds(String text, int start, int end) {
  final s = start <= 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
  var e = text.indexOf('\n', end > start ? end - 1 : end);
  if (e < 0) e = text.length;
  return (start: s, end: e);
}

TextSelection _sel(TextEditingValue v) {
  final s = v.selection;
  if (!s.isValid) {
    return TextSelection.collapsed(offset: v.text.length);
  }
  return TextSelection(
    baseOffset: s.start.clamp(0, v.text.length),
    extentOffset: s.end.clamp(0, v.text.length),
  );
}

/// Стиль уже стоит вокруг выделения (значки снаружи или внутри по краям).
bool isInlineActive(TextEditingValue v, StudioInline style) {
  final sel = _sel(v);
  final m = style.marker;
  final t = v.text;
  final outside = sel.start >= m.length &&
      sel.end + m.length <= t.length &&
      t.substring(sel.start - m.length, sel.start) == m &&
      t.substring(sel.end, sel.end + m.length) == m;
  if (outside) return true;
  final inner = t.substring(sel.start, sel.end);
  return inner.length >= 2 * m.length &&
      inner.startsWith(m) &&
      inner.endsWith(m);
}

/// Включить/выключить строчный стиль на выделении.
///
/// * пустое выделение — пара значков, курсор между ними;
/// * стиль уже стоит — значки снимаются (а не добавляются вторые);
/// * пробелы по краям выделения остаются СНАРУЖИ значков («**слово** »);
/// * выделение в несколько строк — значки на каждой непустой строке
///   (разметка через перевод строки не рисуется).
TextEditingValue toggleInline(TextEditingValue v, StudioInline style) {
  final sel = _sel(v);
  final m = style.marker;
  final t = v.text;
  if (sel.isCollapsed) {
    final out = t.replaceRange(sel.start, sel.start, '$m$m');
    return TextEditingValue(
      text: out,
      selection: TextSelection.collapsed(offset: sel.start + m.length),
    );
  }
  // Снять снаружи.
  if (sel.start >= m.length &&
      sel.end + m.length <= t.length &&
      t.substring(sel.start - m.length, sel.start) == m &&
      t.substring(sel.end, sel.end + m.length) == m) {
    final out = t.replaceRange(sel.end, sel.end + m.length, '')
        .replaceRange(sel.start - m.length, sel.start, '');
    return TextEditingValue(
      text: out,
      selection: TextSelection(
        baseOffset: sel.start - m.length,
        extentOffset: sel.end - m.length,
      ),
    );
  }
  final inner = t.substring(sel.start, sel.end);
  // Снять внутри.
  if (inner.length >= 2 * m.length && inner.startsWith(m) && inner.endsWith(m)) {
    final bare = inner.substring(m.length, inner.length - m.length);
    return TextEditingValue(
      text: t.replaceRange(sel.start, sel.end, bare),
      selection: TextSelection(
        baseOffset: sel.start,
        extentOffset: sel.start + bare.length,
      ),
    );
  }
  // Поставить: построчно, пробелы снаружи.
  final lines = inner.split('\n');
  final wrapped = <String>[];
  for (final line in lines) {
    final lead = RegExp(r'^\s*').firstMatch(line)!.group(0)!;
    final trail = RegExp(r'\s*$').firstMatch(line)!.group(0)!;
    final core = line.trim();
    if (core.isEmpty) {
      wrapped.add(line);
      continue;
    }
    // Список/цитата в начале строки остаются снаружи стиля.
    final prefix = linePrefixOf(core) ?? '';
    final body = core.substring(prefix.length);
    wrapped.add(body.isEmpty ? line : '$lead$prefix$m$body$m$trail');
  }
  final out = wrapped.join('\n');
  return TextEditingValue(
    text: t.replaceRange(sel.start, sel.end, out),
    selection: TextSelection(
      baseOffset: sel.start,
      extentOffset: sel.start + out.length,
    ),
  );
}

/// Включить/выключить стиль строк (список, нумерация, чек-лист, цитата) на
/// всех строках выделения. Все строки уже с ним — снимается; иначе ставится
/// (другой список заменяется). Нумерация идёт заново с 1.
TextEditingValue toggleLine(TextEditingValue v, StudioLine style) {
  final sel = _sel(v);
  final t = v.text;
  final b = _lineBounds(t, sel.start, sel.end);
  final lines = t.substring(b.start, b.end).split('\n');
  bool has(String l) {
    final p = linePrefixOf(l)?.trimLeft();
    if (p == null) return false;
    switch (style) {
      case StudioLine.numbered:
        return _numberedRe.hasMatch(l);
      case StudioLine.check:
        return p == '☐ ' || p == '☑ ';
      case StudioLine.bullet:
        return p == '• ' || p == '- ';
      case StudioLine.quote:
        return p == '> ';
    }
  }

  final nonEmpty = lines.where((l) => l.trim().isNotEmpty).toList();
  final allHave = nonEmpty.isNotEmpty && nonEmpty.every(has);
  var n = 0;
  final out = <String>[];
  for (final l in lines) {
    if (l.trim().isEmpty && lines.length > 1) {
      out.add(l);
      continue;
    }
    final existing = linePrefixOf(l);
    final lead = RegExp(r'^\s*').firstMatch(l)!.group(0)!;
    final body = existing == null ? l.substring(lead.length) : l.substring(existing.length);
    if (allHave) {
      out.add('$lead$body');
      continue;
    }
    n += 1;
    final prefix = style == StudioLine.numbered ? '$n. ' : style.prefix;
    out.add('$lead$prefix$body');
  }
  final replaced = out.join('\n');
  final text = t.replaceRange(b.start, b.end, replaced);
  final delta = replaced.length - (b.end - b.start);
  return TextEditingValue(
    text: text,
    selection: sel.isCollapsed
        ? TextSelection.collapsed(
            offset: (sel.start + delta).clamp(b.start, b.start + replaced.length),
          )
        : TextSelection(
            baseOffset: b.start,
            extentOffset: b.start + replaced.length,
          ),
  );
}

/// Чек-лист: ☐ ↔ ☑ в строке курсора.
TextEditingValue toggleCheckAtCaret(TextEditingValue v) {
  final sel = _sel(v);
  final b = _lineBounds(v.text, sel.start, sel.start);
  final line = v.text.substring(b.start, b.end);
  final m = RegExp(r'^(\s*)(☐|☑) ').firstMatch(line);
  if (m == null) return v;
  final at = b.start + m.group(1)!.length;
  final next = m.group(2) == '☐' ? '☑' : '☐';
  return v.copyWith(text: v.text.replaceRange(at, at + 1, next));
}

/// Ссылка с текстом: выделенное становится подписью; без выделения
/// вставляется подпись целиком.
TextEditingValue insertLink(TextEditingValue v, {required String label, required String url}) {
  final sel = _sel(v);
  final clean = label.replaceAll('[', '(').replaceAll(']', ')').trim();
  final shown = clean.isEmpty ? url : clean;
  final insert = '[$shown]($url)';
  return TextEditingValue(
    text: v.text.replaceRange(sel.start, sel.end, insert),
    selection: TextSelection.collapsed(offset: sel.start + insert.length),
  );
}

/// Адрес подходит для ссылки с текстом (только http/https).
String? normalizeLinkUrl(String raw) {
  var u = raw.trim();
  if (u.isEmpty || u.contains(' ')) return null;
  if (!RegExp(r'^https?://', caseSensitive: false).hasMatch(u)) {
    if (RegExp(r'^[\w-]+(\.[\w-]+)+(/.*)?$').hasMatch(u)) {
      u = 'https://$u';
    } else {
      return null;
    }
  }
  final parsed = Uri.tryParse(u);
  if (parsed == null || parsed.host.isEmpty) return null;
  return u;
}

final List<RegExp> _allMarkers = <RegExp>[
  RegExp(r'```'),
  RegExp(r'\*\*'),
  RegExp(r'__'),
  RegExp(r'~~'),
  RegExp(r'\|\|'),
  RegExp(r'`'),
];

/// Снять всё форматирование с выделения (или со всего текста). Ссылки
/// становятся подписью, списки и цитаты — обычными строками.
TextEditingValue clearFormatting(TextEditingValue v) {
  final sel = _sel(v);
  final whole = sel.isCollapsed;
  final start = whole ? 0 : _lineBounds(v.text, sel.start, sel.end).start;
  final end = whole ? v.text.length : _lineBounds(v.text, sel.start, sel.end).end;
  var part = v.text.substring(start, end);
  part = part.replaceAllMapped(
    RegExp(r'\[([^\]\n]+)\]\((https?://[^\s)]+)\)'),
    (m) => m.group(1)!,
  );
  // Значки — только вне адресов (в адресе `__` бывает частью пути).
  final urls = <String>[];
  part = part.replaceAllMapped(RegExp(r'https?://\S+'), (m) {
    urls.add(m.group(0)!);
    return '\u0000${urls.length - 1}\u0000';
  });
  for (final re in _allMarkers) {
    part = part.replaceAll(re, '');
  }
  part = part.replaceAllMapped(RegExp('\u0000(\\d+)\u0000'), (m) => urls[int.parse(m.group(1)!)]);
  part = part
      .split('\n')
      .map((l) {
        final p = linePrefixOf(l);
        return p == null ? l : l.substring(p.length);
      })
      .join('\n');
  return TextEditingValue(
    text: v.text.replaceRange(start, end, part),
    selection: TextSelection(baseOffset: start, extentOffset: start + part.length),
  );
}

/// Списки продолжаются сами: Enter после «• », «1. », «☐ », «> » даёт
/// следующий пункт; Enter на пустом пункте завершает список.
class StudioListContinuation extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.length != oldValue.text.length + 1) return newValue;
    final caret = newValue.selection.baseOffset;
    if (!newValue.selection.isCollapsed || caret <= 0) return newValue;
    if (newValue.text[caret - 1] != '\n') return newValue;
    // Перевод строки вставлен ровно в позицию курсора.
    if (oldValue.text != newValue.text.replaceRange(caret - 1, caret, '')) {
      return newValue;
    }
    final prevEnd = caret - 1;
    final prevStart = newValue.text.lastIndexOf('\n', prevEnd - 1) + 1;
    final prev = newValue.text.substring(prevStart, prevEnd);
    final prefix = linePrefixOf(prev);
    if (prefix == null) return newValue;
    final body = prev.substring(prefix.length);
    if (body.trim().isEmpty) {
      // Пустой пункт — конец списка: убираем его префикс и перевод.
      final text = newValue.text.replaceRange(prevStart, caret, '');
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: prevStart),
      );
    }
    var next = prefix;
    final num = _numberedRe.firstMatch(prev);
    if (num != null) {
      next = '${num.group(1)}${int.parse(num.group(2)!) + 1}. ';
    } else if (prefix.trimLeft() == '☑ ') {
      next = prefix.replaceFirst('☑', '☐');
    }
    return TextEditingValue(
      text: newValue.text.replaceRange(caret, caret, next),
      selection: TextSelection.collapsed(offset: caret + next.length),
    );
  }
}

/// Счётчики для шапки.
class StudioStats {
  const StudioStats({required this.chars, required this.words, required this.paragraphs});
  final int chars;
  final int words;
  final int paragraphs;

  /// Минуты чтения (~200 слов/мин), не меньше 1 при непустом тексте.
  int get readMinutes => words == 0 ? 0 : (words / 200).ceil();

  static StudioStats of(String text) {
    final words = RegExp(r"[\p{L}\p{N}][\p{L}\p{N}'’-]*", unicode: true)
        .allMatches(text)
        .length;
    return StudioStats(
      chars: text.runes.length,
      words: words,
      paragraphs: countParagraphs(text),
    );
  }
}

/// Абзацы — непустые строки (как их видит человек в поле ввода).
int countParagraphs(String text) =>
    text.split('\n').where((l) => l.trim().isNotEmpty).length;

/// Деление длинного текста на части не длиннее [limit] знаков (29.11.2026).
///
/// Режется по строкам, длинная строка — по предложениям, длинное
/// предложение — по словам, длинное слово — кусками. Пробелы и переводы
/// строк между кусками сохраняются как в исходнике (кроме самого места
/// разреза): список из сотни пунктов остаётся списком.
List<String> splitForSending(String text, {int limit = 4096}) {
  final t = text.trim();
  if (t.runes.length <= limit) return <String>[t];
  final tokens = <String>[];
  void addLong(String piece, List<RegExp> levels) {
    if (piece.length <= limit) {
      tokens.add(piece);
      return;
    }
    if (levels.isEmpty) {
      for (var i = 0; i < piece.length; i += limit) {
        tokens.add(piece.substring(i, (i + limit).clamp(0, piece.length)));
      }
      return;
    }
    final parts = levels.first.allMatches(piece).map((m) => m.group(0)!).toList();
    if (parts.length <= 1) {
      addLong(piece, levels.sublist(1));
      return;
    }
    for (final p in parts) {
      addLong(p, levels.sublist(1));
    }
  }

  // Строки вместе с их переводом строки.
  final lines = RegExp(r'[^\n]*\n|[^\n]+$').allMatches(t).map((m) => m.group(0)!);
  for (final line in lines) {
    addLong(line, <RegExp>[
      RegExp(r'[^.!?…]+(?:[.!?…]+|$)\s*'),
      RegExp(r'\S+\s*|\s+'),
    ]);
  }
  final parts = <String>[];
  final buf = StringBuffer();
  for (final tok in tokens) {
    if (buf.isNotEmpty && buf.length + tok.length > limit) {
      final s = buf.toString().trimRight();
      if (s.trim().isNotEmpty) parts.add(s);
      buf.clear();
    }
    buf.write(buf.isEmpty ? tok.trimLeft() : tok);
  }
  final last = buf.toString().trimRight();
  if (last.trim().isNotEmpty) parts.add(last);
  return parts;
}
