// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Учёт сбросов сессии по дням (ТЗ `docs/TZ_SESSION_RESET_STORM_2026-11-29.md`,
/// Э0 п. 2–3, 29.11.2026). Только на этом устройстве, без сети: строка
/// «Диагностики» за сутки и за неделю, а не за один запуск.
///
/// Хранится одной JSON-строкой `{"yyyy-mm-dd": {"причина": n}}`, не больше
/// [keepDays] дней. Испорченная строка — пустой учёт, не ошибка.
@immutable
class HealLedger {
  const HealLedger(this._days);

  static const String kvKey = 'heal_ledger_daily_v1';
  static const int keepDays = 8;

  static const HealLedger empty = HealLedger(<String, Map<String, int>>{});

  final Map<String, Map<String, int>> _days;

  static String dayOf(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  static HealLedger decode(String? raw) {
    if (raw == null || raw.isEmpty) return empty;
    try {
      final m = jsonDecode(raw);
      if (m is! Map) return empty;
      final out = <String, Map<String, int>>{};
      m.forEach((day, causes) {
        if (day is! String || causes is! Map) return;
        final c = <String, int>{};
        causes.forEach((k, v) {
          if (k is String && v is num && v > 0) c[k] = v.toInt();
        });
        if (c.isNotEmpty) out[day] = c;
      });
      return HealLedger(out);
    } catch (_) {
      return empty;
    }
  }

  String encode() => jsonEncode(_days);

  /// Новый учёт с +1 к [key] за день [nowMs]; старше [keepDays] — выброшено.
  HealLedger record(String key, int nowMs) {
    final today = dayOf(nowMs);
    final oldest = dayOf(nowMs - (keepDays - 1) * Duration.millisecondsPerDay);
    final next = <String, Map<String, int>>{};
    _days.forEach((day, causes) {
      if (day.compareTo(oldest) >= 0) next[day] = Map<String, int>.of(causes);
    });
    final bucket = next.putIfAbsent(today, () => <String, int>{});
    bucket[key] = (bucket[key] ?? 0) + 1;
    return HealLedger(next);
  }

  /// Сумма по причинам за [days] последних календарных дней (UTC), включая
  /// сегодняшний. Ключи с [prefix] — только они, префикс срезается.
  Map<String, int> totals({
    required int nowMs,
    required int days,
    String prefix = '',
  }) {
    final oldest = dayOf(nowMs - (days - 1) * Duration.millisecondsPerDay);
    final out = <String, int>{};
    _days.forEach((day, causes) {
      if (day.compareTo(oldest) < 0) return;
      causes.forEach((k, v) {
        if (!k.startsWith(prefix)) return;
        final key = k.substring(prefix.length);
        out[key] = (out[key] ?? 0) + v;
      });
    });
    return out;
  }
}
