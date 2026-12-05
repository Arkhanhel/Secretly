// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Лишние сбросы сессии (docs/TZ_SESSION_RESET_STORM_2026-11-29.md, этап Э2,
/// 29.11.2026). Блок `client3` заморожен (порядок полей = порядок подписи),
/// поэтому эти доли — отдельным подписанным блоком `heal1`.
enum Heal1Feature {
  /// Р-1: после подключения детекторы «собеседник молчит» и «не доходят»
  /// ждут, пока забранный ящик разобран.
  resumeDrainGate('resume_drain_gate_share'),

  /// Р-3: сброс по молчанию и «не доходят» — через выбор ведущего; остальные
  /// принудительные сбросы соблюдают 30-секундный тормоз.
  forceResetLeader('force_reset_leader_share'),

  /// Р-4: тормоза сбросов переживают перезапуск приложения.
  persistedThrottle('persisted_throttle_share'),

  /// Р-5: relay держит наши письма — не повторять и не сбрасывать; забрал,
  /// а отчёта нет — один повтор через 2 минуты; запас повторов — за всё время.
  resendHeldGate('resend_held_gate_share');

  const Heal1Feature(this.key);

  /// Имя поля в блоке и в подписи (порядок перечисления = порядок подписи).
  final String key;
}

/// Доли блока `heal1`. Не пришёл или подпись не сошлась — все 0, поведение
/// прежнее. Старые сборки блок не знают.
@immutable
class Heal1Flags {
  const Heal1Flags([this._shares = const <Heal1Feature, int>{}]);

  static const Heal1Flags defaults = Heal1Flags();

  final Map<Heal1Feature, int> _shares;

  int shareOf(Heal1Feature f) => (_shares[f] ?? 0).clamp(0, 100);

  static Heal1Flags fromConfigResponse(
    Map<String, dynamic> configResponse, {
    required bool verified,
  }) {
    if (!verified) return defaults;
    final payload = configResponse['heal1'];
    if (payload is! Map) return defaults;
    return Heal1Flags(<Heal1Feature, int>{
      for (final f in Heal1Feature.values)
        f: (payload[f.key] is num ? (payload[f.key] as num).toInt() : 0).clamp(
          0,
          100,
        ),
    });
  }

  /// Детерминированно по устройству: sha256('heal1-<поле>-v1|' + device_id),
  /// два первых байта, остаток от 100. Пустой id — нет.
  bool enabledFor(Heal1Feature f, String deviceId) {
    final share = shareOf(f);
    if (share <= 0) return false;
    final id = deviceId.trim();
    if (id.isEmpty) return false;
    if (share >= 100) return true;
    final digest = sha256.convert(utf8.encode('heal1-${f.key}-v1|$id')).bytes;
    return ((digest[0] << 8) | digest[1]) % 100 < share;
  }

  Map<String, Object?> toLogFields() => <String, Object?>{
    for (final f in Heal1Feature.values)
      if (shareOf(f) > 0) f.key: shareOf(f),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Heal1Flags &&
          Heal1Feature.values.every((f) => other.shareOf(f) == shareOf(f));

  @override
  int get hashCode => Object.hashAll(Heal1Feature.values.map((f) => shareOf(f)));
}
