// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Студия текста»: «живая разметка» (29.11.2026).
///
/// Текст остаётся обычной строкой со значками; поле только РИСУЕТ его
/// по-разному: жирное — жирным, спойлер — на подложке, код — моноширинным,
/// а сами значки `**` `||` — бледными; у курсора значки проявляются, чтобы
/// было видно, что именно стоит. Отправляется ровно то, что в поле.
library;

import 'package:flutter/material.dart';

/// Отрезок с добавочным стилем.
class _Layer {
  const _Layer(this.start, this.end, this.kind);
  final int start;
  final int end;
  final _Kind kind;
}

enum _Kind { marker, markerNear, bold, italic, strike, mono, spoiler, link, quote, bullet, checked, found, foundCurrent, flash, composing }

class StudioTextController extends TextEditingController {
  StudioTextController({super.text, this.liveMarkup = true});

  /// Рисовать ли разметку. Поле ввода чата — этот же контроллер: в обычном
  /// виде разметка не рисуется (поле как раньше), в развёрнутом — рисуется.
  bool liveMarkup;

  /// Цвет акцента (списки, ссылки) — задаёт экран.
  Color accent = const Color(0xFF3D8BFF);

  /// Подсветка только что вставленного (типографика, перевод, умные правки,
  /// история): мягко гаснет — глаз видит, ЧТО изменилось.
  TextRange _flash = TextRange.empty;
  double _flashAlpha = 0;

  void setFlash(TextRange range, double alpha) {
    _flash = range;
    _flashAlpha = alpha;
    notifyListeners();
  }

  /// «Найти и заменить»: что подсвечивать (без учёта регистра) и какое
  /// совпадение текущее.
  String _search = '';
  int _searchCurrent = -1;
  String get searchQuery => _search;

  void setSearch(String query, {int current = -1}) {
    if (query == _search && current == _searchCurrent) return;
    _search = query;
    _searchCurrent = current;
    notifyListeners();
  }

  /// Начала совпадений [searchQuery].
  List<int> searchMatches() {
    final q = _search.toLowerCase();
    if (q.isEmpty) return const <int>[];
    final t = text.toLowerCase();
    final out = <int>[];
    var from = 0;
    while (true) {
      final i = t.indexOf(q, from);
      if (i < 0) break;
      out.add(i);
      from = i + q.length;
    }
    return out;
  }

  /// Отрезки разметки — для тестов.
  @visibleForTesting
  List<(int, int, String)> debugLayers() => [
        for (final l in _layers(text, selection, value.composing))
          (l.start, l.end, l.kind.name),
      ];

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (!liveMarkup) {
      return super.buildTextSpan(context: context, style: style, withComposing: withComposing);
    }
    final base = style ?? const TextStyle();
    final t = text;
    if (t.isEmpty) return TextSpan(style: base, text: t);
    final layers = _layers(
      t,
      selection,
      withComposing ? value.composing : TextRange.empty,
    );
    if (_flashAlpha > 0.01 && _flash.isValid && _flash.end <= t.length && !_flash.isCollapsed) {
      layers.add(_Layer(_flash.start, _flash.end, _Kind.flash));
    }
    final matches = searchMatches();
    for (var i = 0; i < matches.length; i++) {
      layers.add(_Layer(
        matches[i],
        matches[i] + _search.length,
        i == _searchCurrent ? _Kind.foundCurrent : _Kind.found,
      ));
    }
    if (layers.isEmpty) return TextSpan(style: base, text: t);
    final ink = base.color ?? Theme.of(context).colorScheme.onSurface;
    // Один проход по событиям «начало/конец слоя» (длинный текст — сотни
    // слоёв; перебор всех слоёв на каждый разрез был квадратичным).
    final events = <(int, int, int)>[]; // (место, 0=конец/1=начало, номер слоя)
    for (var i = 0; i < layers.length; i++) {
      final l = layers[i];
      if (l.end <= l.start) continue;
      events
        ..add((l.start, 1, i))
        ..add((l.end, 0, i));
    }
    events.sort((x, y) => x.$1 != y.$1 ? x.$1 - y.$1 : x.$2 - y.$2);
    final active = <int>[];
    final children = <InlineSpan>[];
    var at = 0;
    TextStyle? cached;
    var cacheKey = '';
    for (final e in events) {
      if (e.$1 > at) {
        final key = active.join(',');
        if (key != cacheKey) {
          cacheKey = key;
          var st = const TextStyle();
          for (final i in active) {
            st = st.merge(_styleFor(layers[i].kind, ink, base));
          }
          cached = st;
        }
        children.add(TextSpan(text: t.substring(at, e.$1), style: active.isEmpty ? null : cached));
        at = e.$1;
      }
      if (e.$2 == 1) {
        active.add(e.$3);
      } else {
        active.remove(e.$3);
      }
    }
    if (at < t.length) children.add(TextSpan(text: t.substring(at)));
    return TextSpan(style: base, children: children);
  }

  TextStyle _styleFor(_Kind k, Color ink, TextStyle base) {
    final size = base.fontSize ?? 17;
    switch (k) {
      case _Kind.marker:
        // Размер прежний: меняется только цвет — иначе у курсора строка
        // переносилась бы иначе и текст прыгал под пальцем.
        return TextStyle(color: ink.withValues(alpha: 0.3));
      case _Kind.markerNear:
        return TextStyle(color: accent.withValues(alpha: 0.85));
      case _Kind.bold:
        return const TextStyle(fontWeight: FontWeight.w700);
      case _Kind.italic:
        return const TextStyle(fontStyle: FontStyle.italic);
      case _Kind.strike:
        return TextStyle(
          decoration: TextDecoration.lineThrough,
          decorationColor: ink.withValues(alpha: 0.7),
        );
      case _Kind.mono:
        return TextStyle(
          fontFamily: 'Menlo',
          fontFamilyFallback: const <String>['monospace', 'Roboto Mono', 'Courier'],
          fontSize: size * 0.92,
          backgroundColor: ink.withValues(alpha: 0.08),
        );
      case _Kind.spoiler:
        return TextStyle(backgroundColor: ink.withValues(alpha: 0.16));
      case _Kind.link:
        return TextStyle(
          color: accent,
          decoration: TextDecoration.underline,
          decorationColor: accent.withValues(alpha: 0.5),
        );
      case _Kind.quote:
        return TextStyle(color: ink.withValues(alpha: 0.72));
      case _Kind.bullet:
        return TextStyle(color: accent, fontWeight: FontWeight.w600);
      case _Kind.checked:
        return TextStyle(
          color: ink.withValues(alpha: 0.5),
          decoration: TextDecoration.lineThrough,
          decorationColor: ink.withValues(alpha: 0.4),
        );
      case _Kind.found:
        return TextStyle(backgroundColor: const Color(0xFFFFC94D).withValues(alpha: 0.35));
      case _Kind.foundCurrent:
        return TextStyle(
          backgroundColor: const Color(0xFFFFB020).withValues(alpha: 0.8),
          color: const Color(0xFF1A1A1A),
        );
      case _Kind.flash:
        return TextStyle(backgroundColor: accent.withValues(alpha: 0.28 * _flashAlpha));
      case _Kind.composing:
        return const TextStyle(decoration: TextDecoration.underline);
    }
  }

  static final RegExp _fence = RegExp(r'```[\s\S]*?```');
  static final RegExp _code = RegExp(r'`[^`\n]+`');
  static final RegExp _url = RegExp(r'https?://\S+');
  static final RegExp _link = RegExp(r'\[([^\]\n]+)\]\((https?://[^\s)]+)\)');
  static final RegExp _linePrefix = RegExp(r'^(\s*)(• |- |☐ |☑ |> |\d{1,3}\. )', multiLine: true);

  static const List<(String, _Kind)> _pairs = <(String, _Kind)>[
    ('**', _Kind.bold),
    ('__', _Kind.italic),
    ('~~', _Kind.strike),
    ('||', _Kind.spoiler),
  ];

  static List<_Layer> _layers(String t, TextSelection sel, TextRange composing) {
    final out = <_Layer>[];
    final busy = <(int, int)>[]; // код и адреса — разметки внутри нет
    bool free(int a, int b) => busy.every((r) => b <= r.$1 || a >= r.$2);
    final caret = sel.isValid ? sel.extentOffset : -1;
    void marker(int a, int b) {
      final near = caret >= a && caret <= b;
      out.add(_Layer(a, b, near ? _Kind.markerNear : _Kind.marker));
    }

    for (final m in _fence.allMatches(t)) {
      busy.add((m.start, m.end));
      marker(m.start, m.start + 3);
      out.add(_Layer(m.start + 3, m.end - 3, _Kind.mono));
      marker(m.end - 3, m.end);
    }
    for (final m in _code.allMatches(t)) {
      if (!free(m.start, m.end)) continue;
      busy.add((m.start, m.end));
      marker(m.start, m.start + 1);
      out.add(_Layer(m.start + 1, m.end - 1, _Kind.mono));
      marker(m.end - 1, m.end);
    }
    for (final m in _link.allMatches(t)) {
      if (!free(m.start, m.end)) continue;
      busy.add((m.start, m.end));
      final labelEnd = m.start + 1 + m.group(1)!.length;
      marker(m.start, m.start + 1);
      out.add(_Layer(m.start + 1, labelEnd, _Kind.link));
      marker(labelEnd, m.end);
    }
    for (final m in _url.allMatches(t)) {
      if (!free(m.start, m.end)) continue;
      busy.add((m.start, m.end));
      out.add(_Layer(m.start, m.end, _Kind.link));
    }
    for (final (mk, kind) in _pairs) {
      var from = 0;
      while (true) {
        final a = t.indexOf(mk, from);
        if (a < 0) break;
        final lineEnd = t.indexOf('\n', a);
        final limit = lineEnd < 0 ? t.length : lineEnd;
        final b = t.indexOf(mk, a + mk.length);
        if (b < 0 || b >= limit || b == a + mk.length) {
          from = a + mk.length;
          continue;
        }
        if (!free(a, b + mk.length)) {
          from = a + mk.length;
          continue;
        }
        marker(a, a + mk.length);
        out.add(_Layer(a + mk.length, b, kind));
        marker(b, b + mk.length);
        from = b + mk.length;
      }
    }
    for (final m in _linePrefix.allMatches(t)) {
      final p = m.group(2)!;
      final pStart = m.start + m.group(1)!.length;
      final lineEnd = t.indexOf('\n', m.end);
      final end = lineEnd < 0 ? t.length : lineEnd;
      if (p == '> ') {
        marker(pStart, pStart + 2);
        out.add(_Layer(pStart + 2, end, _Kind.quote));
      } else {
        out.add(_Layer(pStart, m.end, _Kind.bullet));
        if (p == '☑ ') out.add(_Layer(m.end, end, _Kind.checked));
      }
    }
    if (composing.isValid && !composing.isCollapsed && composing.end <= t.length) {
      out.add(_Layer(composing.start, composing.end, _Kind.composing));
    }
    return out;
  }
}
