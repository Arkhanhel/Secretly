// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Студия текста»: типографика и очистка вставленного (29.11.2026).
///
/// Правила под язык текста: кавычки «ёлочки» (ру/укр/бел), „лапки“ (нем.),
/// “английские”, « французские » с неразрывными пробелами; тире вместо
/// дефиса между словами; многоточие; лишние пробелы. Код (`…`, ```…```) и
/// адреса не трогаются.
library;

import 'package:flutter/services.dart';

const String _nbsp = ' ';

/// Типографика для текста на языке [lang] (ISO-639-1; неизвестный — как
/// русский, если в тексте кириллица, иначе как английский).
String applyTypography(String text, {String? lang}) {
  final l = (lang ?? '').toLowerCase();
  final cyr = RegExp(r'[а-яёіїєґў]', caseSensitive: false).hasMatch(text);
  final style = switch (l) {
    'ru' || 'uk' || 'be' || 'kk' => _Quotes.guillemets,
    'de' => _Quotes.german,
    'fr' => _Quotes.french,
    'en' => _Quotes.english,
    _ => cyr ? _Quotes.guillemets : _Quotes.english,
  };
  final ruLike = style == _Quotes.guillemets;

  // Код и адреса прячутся на время правки.
  final kept = <String>[];
  String keep(Match m) {
    kept.add(m.group(0)!);
    return '\u0000${kept.length - 1}\u0000';
  }

  var s = text
      .replaceAllMapped(RegExp(r'```[\s\S]*?```'), keep)
      .replaceAllMapped(RegExp(r'`[^`\n]+`'), keep)
      .replaceAllMapped(RegExp(r'https?://\S+'), keep)
      .replaceAllMapped(RegExp(r'\[[^\]\n]+\]\(https?://[^\s)]+\)'), keep);

  // Многоточие.
  s = s.replaceAll(RegExp(r'\.{3,}'), '…');
  // Тире: « - », « -- » между словами; в начале реплики «- » тоже.
  s = s.replaceAll(RegExp(r'(?<=\S) +-{1,2} +(?=\S)'), ruLike ? '$_nbsp— ' : ' — ');
  s = s.replaceAllMapped(RegExp(r'^(\s*)-{1,2} (?=\S)', multiLine: true), (m) => '${m.group(1)}— ');
  // Лишние пробелы внутри строки и перед знаками препинания.
  s = s.replaceAllMapped(RegExp(r'(?<=\S)[ \t]{2,}'), (_) => ' ');
  // Только перед ЗАКРЫВАЮЩИМИ знаками: «“» — открывающая английская.
  s = s.replaceAll(RegExp(r'[ \t]+(?=[,.;:!?…)\]»”])'), '');
  s = s.replaceAll(RegExp(r'[ \t]+$', multiLine: true), '');

  // Кавычки: открывающая — в начале или после пробела/скобки.
  s = _quotes(s, style);

  if (ruLike) {
    // Неразрывный пробел после коротких предлогов и союзов: не остаются
    // висеть в конце строки.
    s = s.replaceAllMapped(
      RegExp(
        r'(^|[\s«„(])(в|к|с|и|а|о|у|я|на|не|по|за|из|от|до|об|во|ко|со|но|ни|же|ли|бы|та|то|що|чи|й|із|зі)( )(?=\S)',
        multiLine: true,
        caseSensitive: false,
      ),
      (m) => '${m.group(1)}${m.group(2)}$_nbsp',
    );
  }

  return s.replaceAllMapped(RegExp('\u0000(\\d+)\u0000'), (m) => kept[int.parse(m.group(1)!)]);
}

enum _Quotes { guillemets, german, french, english }

String _quotes(String s, _Quotes style) {
  final (open, close, inOpen, inClose) = switch (style) {
    _Quotes.guillemets => ('«', '»', '„', '“'),
    _Quotes.german => ('„', '“', '‚', '‘'),
    _Quotes.french => ('«$_nbsp', '$_nbsp»', '“', '”'),
    _Quotes.english => ('“', '”', '‘', '’'),
  };
  final out = StringBuffer();
  var depth = 0;
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (c == '"') {
      final prev = i == 0 ? ' ' : s[i - 1];
      final opening = RegExp(r'[\s(\[{«„“\u0000-]').hasMatch(prev) || i == 0;
      if (opening) {
        out.write(depth == 0 ? open : inOpen);
        depth += 1;
      } else {
        depth = depth > 0 ? depth - 1 : 0;
        out.write(depth == 0 ? close : inClose);
      }
      continue;
    }
    if (c == '\n') depth = 0;
    if (style == _Quotes.english && c == "'") {
      final prev = i == 0 ? ' ' : s[i - 1];
      final opening = RegExp(r'[\s(\[{“-]').hasMatch(prev) || i == 0;
      out.write(opening ? '‘' : '’');
      continue;
    }
    out.write(c);
  }
  return out.toString();
}

/// Вставленный текст из браузера, почты, документов: переводы строк Windows,
/// невидимые символы, неразрывные пробелы, мягкие переносы, табуляция,
/// лишние пустые строки, пробелы в конце строк.
String cleanPastedText(String text) {
  var s = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  s = s.replaceAll(RegExp('[​‌‍⁠﻿­]'), '');
  s = s.replaceAll(RegExp('[   ]'), ' ');
  s = s.replaceAll('\t', '  ');
  // Пробелы в конце строк — но не в конце самого куска: «…теста. » перед
  // словом «Дальше» не должно склеиться в «теста.Дальше».
  s = s.replaceAll(RegExp(r'[ ]+(?=\n)'), '');
  s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  return s;
}

/// Вставка большого куска (≥ 24 знаков за раз) чистится [cleanPastedText].
class StudioPasteCleanup extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // Клавиатура ещё набирает слово (голосовой ввод, подсказки) — не мешаем:
    // иначе сбивается её сессия и текст может задвоиться.
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) return newValue;
    final o = oldValue.text;
    final n = newValue.text;
    final sel = oldValue.selection.isValid
        ? oldValue.selection
        : TextSelection.collapsed(offset: o.length);
    final start = sel.start.clamp(0, o.length);
    final end = sel.end.clamp(0, o.length);
    // Вставка = замена выделения куском: начало и конец текста совпадают.
    final head = o.substring(0, start);
    final tail = o.substring(end);
    if (!n.startsWith(head) || !n.endsWith(tail)) return newValue;
    final pieceEnd = n.length - tail.length;
    if (pieceEnd < start) return newValue;
    final piece = n.substring(start, pieceEnd);
    if (piece.length < 24) return newValue;
    final cleaned = cleanPastedText(piece);
    if (cleaned == piece) return newValue;
    return TextEditingValue(
      text: '$head$cleaned$tail',
      selection: TextSelection.collapsed(offset: start + cleaned.length),
    );
  }
}
