// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Студия текста»: история черновика (29.11.2026). Снимки только на этом
/// телефоне: не чаще раза в 30 с правок, до 20 на чат, живут не дольше
/// суток ([maxAge]) и стираются вместе с черновиком (отправка, очистка
/// поля) — открытый текст не должен копиться бессрочно.
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StudioSnapshot {
  const StudioSnapshot(this.atMs, this.text);
  final int atMs;
  final String text;

  Map<String, Object> toJson() => <String, Object>{'t': atMs, 's': text};

  static StudioSnapshot? fromJson(Object? j) {
    if (j is! Map) return null;
    final t = j['t'];
    final s = j['s'];
    if (t is! int || s is! String) return null;
    return StudioSnapshot(t, s);
  }
}

class StudioDraftHistory {
  StudioDraftHistory(this.convoId, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final String convoId;
  final DateTime Function() _now;

  static const int maxSnapshots = 20;
  static const Duration minGap = Duration(seconds: 30);
  static const Duration maxAge = Duration(hours: 24);

  String get _key => 'text_studio_history_v1_$convoId';

  Future<List<StudioSnapshot>> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_key);
      if (raw == null) return const <StudioSnapshot>[];
      final list = jsonDecode(raw);
      if (list is! List) return const <StudioSnapshot>[];
      final cutoff = _now().subtract(maxAge).millisecondsSinceEpoch;
      return [
        for (final j in list)
          if (StudioSnapshot.fromJson(j) case final s? when s.atMs >= cutoff) s,
      ];
    } catch (_) {
      return const <StudioSnapshot>[];
    }
  }

  /// Снимок, если текст заметно изменился и прошло [minGap] с прошлого
  /// ([force] — без ожидания, например при уходе из редактора).
  Future<bool> maybeSnapshot(String text, {bool force = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    final list = (await load()).toList();
    final now = _now().millisecondsSinceEpoch;
    if (list.isNotEmpty) {
      final last = list.last;
      if (last.text == text) return false;
      if (!force && now - last.atMs < minGap.inMilliseconds) return false;
      // Мелкая правка (≤ 3 знака разницы в длине) не стоит отдельного снимка
      // — заменяет прошлый.
      if (!force && (last.text.length - text.length).abs() <= 3) {
        list.removeLast();
      }
    }
    list.add(StudioSnapshot(now, text));
    while (list.length > maxSnapshots) {
      list.removeAt(0);
    }
    await _save(list);
    return true;
  }

  Future<void> clear() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_key);
    } catch (_) {}
  }

  Future<void> _save(List<StudioSnapshot> list) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_key, jsonEncode([for (final s in list) s.toJson()]));
    } catch (_) {}
  }
}
