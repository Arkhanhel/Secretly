// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Текст сообщения одной простой строкой — без знаков разметки (29.11.2026).
///
/// Где нужен: уведомления, последнее сообщение и черновик в списке чатов,
/// поиск внутри чата. Раньше туда шёл сырой текст: `**жирный**`, `||спойлер||`
/// со всем содержимым, `[текст](https://…)`.
///
/// Правила пар — как у ленты (`chat_message_mentions.dart`,
/// `_buildChatPlainTextSpans`): берётся самый ранний открывающий знак, при
/// равенстве места — более длинный (```` ``` ```` раньше `` ` ``); закрывает
/// его следующий такой же знак; пустое содержимое — не пара. Знаки внутри
/// адреса — часть адреса. Одинокие `*`, `_`, `snake_case` не трогаются.
///
/// Сверх ленты: цитаты строк `> ` и ссылки `[текст](https://адрес)` —
/// остаётся текст; вложенная разметка (спойлер внутри жирного) тоже снимается,
/// чтобы спойлер не утёк ни при какой вложенности.
library;

// Тот же образец адреса, что у ленты (`_chatMessageUrlPattern`).
final RegExp _urlPattern = RegExp(
  r'(?:https?:\/\/|www\.)(?:(?!\]\()[^\s<>"`|])+',
  caseSensitive: false,
);

// `[текст](https://адрес)` — текст без скобок и переводов строки.
final RegExp _mdLinkPattern = RegExp(
  r'\[([^\[\]\n]+)\]\((https?:\/\/[^\s()<>]+)\)',
  caseSensitive: false,
);

// Цитата: строка начинается с `> ` (можно несколько раз) или состоит из `>`.
final RegExp _quotePrefix = RegExp(r'^(?:> )+|^>$');

final RegExp _anySpace = RegExp(r'\s+');

// Порядок как у ленты: длинные знаки первыми.
const List<(String, _Kind)> _markers = <(String, _Kind)>[
  ('```', _Kind.code),
  ('**', _Kind.text),
  ('__', _Kind.text),
  ('~~', _Kind.text),
  ('||', _Kind.spoiler),
  ('`', _Kind.code),
];

enum _Kind { text, code, spoiler }

class _Piece {
  const _Piece(this.text, {this.spoiler = false});
  final String text;
  final bool spoiler;
}

/// Сообщение одной строкой для превью: без разметки, спойлер — [spoilerMask]
/// (содержимое спойлера не попадает в результат никогда). [singleLine] —
/// переводы строк и лишние пробелы в один пробел, края обрезаны.
String chatPlainPreview(
  String text, {
  String spoilerMask = '▒▒▒',
  bool singleLine = true,
}) {
  final out = StringBuffer();
  for (final p in _pieces(text)) {
    out.write(p.spoiler ? spoilerMask : p.text);
  }
  final s = out.toString();
  return singleLine ? s.replaceAll(_anySpace, ' ').trim() : s;
}

/// Текст для поиска: без разметки, но спойлер — своим текстом (поиск его
/// находит), переводы строк на месте.
String chatSearchableText(String text) =>
    _pieces(text).map((p) => p.text).join();

/// Оба вида сразу и пересчёт места совпадения: ищем по [searchable], а
/// показываем [masked] (спойлер закрыт). Нужен поиску в чате: результат
/// (`ChatSearchHit.text`) показывается списком, и спойлер там раскрываться
/// не должен.
class ChatSearchableView {
  ChatSearchableView._(this.searchable, this.masked, this._spans);

  final String searchable;
  final String masked;
  // (начало в searchable, конец, начало в masked, конец, спойлер)
  final List<(int, int, int, int, bool)> _spans;

  /// Место [offset] из [searchable] в [masked]. Внутри спойлера — его начало,
  /// а для конца совпадения ([isEnd]) — его конец.
  int toMasked(int offset, {bool isEnd = false}) {
    for (final (s0, s1, m0, m1, spoiler) in _spans) {
      final inside = isEnd ? offset > s0 && offset <= s1 : offset < s1;
      if (offset < s0 || !inside) continue;
      if (spoiler) return isEnd ? m1 : m0;
      return m0 + (offset - s0);
    }
    return masked.length;
  }
}

ChatSearchableView chatSearchableView(
  String text, {
  String spoilerMask = '▒▒▒',
}) {
  final s = StringBuffer();
  final m = StringBuffer();
  final spans = <(int, int, int, int, bool)>[];
  for (final p in _pieces(text)) {
    final s0 = s.length;
    final m0 = m.length;
    s.write(p.text);
    m.write(p.spoiler ? spoilerMask : p.text);
    spans.add((s0, s.length, m0, m.length, p.spoiler));
  }
  return ChatSearchableView._(s.toString(), m.toString(), spans);
}

bool _mayHaveMarkup(String text) =>
    text.contains('**') ||
    text.contains('__') ||
    text.contains('~~') ||
    text.contains('||') ||
    text.contains('`') ||
    text.contains('](') ||
    text.contains('>');

List<_Piece> _pieces(String text) {
  if (text.isEmpty) return const <_Piece>[];
  if (!_mayHaveMarkup(text)) return <_Piece>[_Piece(text)];
  final out = <_Piece>[];
  _parse(_stripQuotes(text), out);
  return out;
}

/// Снимает `> ` в начале строк; внутри блока ```` ``` ```` — не трогает.
String _stripQuotes(String text) {
  if (!text.contains('>')) return text;
  final lines = text.split('\n');
  var inFence = false;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (!inFence) lines[i] = line.replaceFirst(_quotePrefix, '');
    if ('```'.allMatches(line).length.isOdd) inFence = !inFence;
  }
  return lines.join('\n');
}

void _parse(String text, List<_Piece> out) {
  if (text.isEmpty) return;
  final links = <(int, int, String)>[
    for (final m in _mdLinkPattern.allMatches(text))
      (m.start, m.end, m.group(1) ?? ''),
  ];
  final urls = <(int, int)>[
    for (final m in _urlPattern.allMatches(text))
      (m.start, m.start + _trimUrlTail(m.group(0) ?? '').length),
  ];
  bool guarded(int at) =>
      links.any((l) => at >= l.$1 && at < l.$2) ||
      urls.any((u) => at >= u.$1 && at < u.$2);
  int markerAt(String token, int from) {
    var at = text.indexOf(token, from);
    while (at >= 0) {
      if (!guarded(at)) return at;
      at = text.indexOf(token, at + 1);
    }
    return -1;
  }

  // Простой кусок: ссылки `[текст](адрес)` — их текстом.
  void plain(int from, int to) {
    var at = from;
    for (final (l0, l1, label) in links) {
      if (l0 < at || l1 > to) continue;
      if (l0 > at) out.add(_Piece(text.substring(at, l0)));
      _parse(label, out);
      at = l1;
    }
    if (at < to) out.add(_Piece(text.substring(at, to)));
  }

  var cursor = 0;
  while (cursor < text.length) {
    var bestOpen = -1;
    var bestLen = 0;
    var bestClose = -1;
    var bestKind = _Kind.text;
    for (final (token, kind) in _markers) {
      final openIdx = markerAt(token, cursor);
      if (openIdx < 0) continue;
      final innerStart = openIdx + token.length;
      final closeIdx = markerAt(token, innerStart);
      if (closeIdx < 0 || closeIdx <= innerStart) continue;
      final earlier = bestOpen < 0 || openIdx < bestOpen;
      final longerTie = openIdx == bestOpen && token.length > bestLen;
      if (earlier || longerTie) {
        bestOpen = openIdx;
        bestLen = token.length;
        bestClose = closeIdx;
        bestKind = kind;
      }
    }
    if (bestOpen < 0) {
      plain(cursor, text.length);
      break;
    }
    if (cursor < bestOpen) plain(cursor, bestOpen);
    final inner = text.substring(bestOpen + bestLen, bestClose);
    switch (bestKind) {
      case _Kind.code:
        // Код — как написан, разметка внутри него не работает.
        out.add(_Piece(inner));
      case _Kind.spoiler:
        final hidden = <_Piece>[];
        _parse(inner, hidden);
        out.add(_Piece(hidden.map((p) => p.text).join(), spoiler: true));
      case _Kind.text:
        _parse(inner, out);
    }
    cursor = bestClose + bestLen;
  }
}

// Как `_trimTrailingUrlPunctuation` у ленты: хвостовые знаки — не адрес.
String _trimUrlTail(String value) {
  var end = value.length;
  while (end > 0 && '.,!?;:)]}*~_'.contains(value[end - 1])) {
    end--;
  }
  return value.substring(0, end);
}

/// Текст превью по строкам (06.12.2026): без разметки, спойлер закрыт,
/// каждая строка ужата по пробелам, пустые строки выброшены. Для строки
/// списка «как в Telegram», где сообщение в две строки так и показывается.
String chatPreviewLines(String text, {String spoilerMask = '▒▒▒'}) =>
    chatPlainPreview(text, spoilerMask: spoilerMask, singleLine: false)
        .split(RegExp(r'[\r\n\u2028\u2029]+'))
        .map((l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((l) => l.isNotEmpty)
        .join('\n');

/// Длинное слово без пробелов рвётся по буквам, как в Telegram: иначе iOS
/// переносит его целиком на следующую строку и первая остаётся пустой (за
/// галочкой). В словах длиннее [minRun] между двумя буквами или цифрами
/// ставится невидимый разрыв; эмодзи и знаки-надстрочники не разрываются.
String chatPreviewBreakable(String text, {int minRun = 12}) =>
    text.splitMapJoin(
      RegExp(r'[^\s]+'),
      onMatch: (m) {
        final w = m[0]!;
        final runes = w.runes.toList();
        if (runes.length <= minRun) return w;
        final out = StringBuffer();
        for (var i = 0; i < runes.length; i++) {
          final ch = String.fromCharCode(runes[i]);
          if (i > 0 &&
              _wordChar.hasMatch(ch) &&
              _wordChar.hasMatch(String.fromCharCode(runes[i - 1]))) {
            out.write('\u200B');
          }
          out.write(ch);
        }
        return out.toString();
      },
    );

final RegExp _wordChar = RegExp(r'^[\p{L}\p{N}]$', unicode: true);
