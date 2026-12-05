// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Скорость без визуальных потерь (docs/TZ_PERF_NO_VISUAL_LOSS_2026-12.md,
/// 04.12.2026): доли опытных пунктов отдельным подписанным блоком `perf1`.
/// Без подтверждённого блока все 0 — поведение прежнее. Порядок полей =
/// порядок подписи; заморожено: новое поле — только блоком `perf2`.
enum Perf1Feature {
  /// Э2: «застывшее стекло» островов шапки чата.
  frozenGlass('frozen_glass_share'),

  /// Э3б: свой кэш кадров стикеров.
  stickerFrameCache('sticker_frame_cache_share');

  const Perf1Feature(this.key);

  final String key;
}

@immutable
class Perf1Flags {
  const Perf1Flags([this._shares = const <Perf1Feature, int>{}]);

  static const Perf1Flags defaults = Perf1Flags();

  final Map<Perf1Feature, int> _shares;

  int shareOf(Perf1Feature f) => (_shares[f] ?? 0).clamp(0, 100);

  static Perf1Flags fromConfigResponse(
    Map<String, dynamic> configResponse, {
    required bool verified,
  }) {
    if (!verified) return defaults;
    final payload = configResponse['perf1'];
    if (payload is! Map) return defaults;
    return Perf1Flags(<Perf1Feature, int>{
      for (final f in Perf1Feature.values)
        f: (payload[f.key] is num ? (payload[f.key] as num).toInt() : 0).clamp(
          0,
          100,
        ),
    });
  }

  /// Детерминированно по устройству: sha256('perf1-<поле>-v1|' + device_id),
  /// два первых байта, остаток от 100. Пустой id — нет.
  bool enabledFor(Perf1Feature f, String deviceId) {
    final share = shareOf(f);
    if (share <= 0) return false;
    final id = deviceId.trim();
    if (id.isEmpty) return false;
    if (share >= 100) return true;
    final digest = sha256.convert(utf8.encode('perf1-${f.key}-v1|$id')).bytes;
    return ((digest[0] << 8) | digest[1]) % 100 < share;
  }

  Map<String, Object?> toLogFields() => <String, Object?>{
    for (final f in Perf1Feature.values)
      if (shareOf(f) > 0) f.key: shareOf(f),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Perf1Flags &&
          Perf1Feature.values.every((f) => other.shareOf(f) == shareOf(f));

  @override
  int get hashCode => Object.hashAll(Perf1Feature.values.map((f) => shareOf(f)));
}
