// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Исправления клиента по аудиту 26.11.2026, которые меняют поведение
/// (docs/TZ_AUDIT_REMAINING_2026-11-27.md §0.1). Каждое — своя доля в блоке
/// `client2` подписанного `/v1/config`.
enum Client2Feature {
  voiceLane('voice_lane_share'),
  albumPipeline('album_pipeline_share'),
  durableUploads('durable_uploads_share'),
  finalizeDetach('finalize_detach_share'),
  downloadRaf('download_raf_share'),
  stablePart('stable_part_share'),
  quarantineSqlFilter('quarantine_sql_filter_share'),
  wakeSingleFlight('wake_single_flight_share'),
  searchFts('search_fts_share'),
  streamingUpload('streaming_upload_share');

  const Client2Feature(this.key);

  /// Имя поля в блоке и в подписи (порядок перечисления = порядок подписи).
  final String key;
}

/// Доли блока `client2`.
///
/// **Отказ.** Блок не пришёл или подпись не сошлась — [defaults]: все доли 0,
/// поведение прежнее (новое поведение включается только подтверждённым
/// сервером). Старые сборки блок не знают и не видят.
@immutable
class Client2Flags {
  const Client2Flags([this._shares = const <Client2Feature, int>{}]);

  static const Client2Flags defaults = Client2Flags();

  final Map<Client2Feature, int> _shares;

  int shareOf(Client2Feature f) => (_shares[f] ?? 0).clamp(0, 100);

  static Client2Flags fromConfigResponse(
    Map<String, dynamic> configResponse, {
    required bool verified,
  }) {
    if (!verified) return defaults;
    final payload = configResponse['client2'];
    if (payload is! Map) return defaults;
    return Client2Flags(<Client2Feature, int>{
      for (final f in Client2Feature.values)
        f: (payload[f.key] is num ? (payload[f.key] as num).toInt() : 0).clamp(
          0,
          100,
        ),
    });
  }

  /// Детерминированно по устройству: sha256('client2-<поле>-v1|' + device_id),
  /// два первых байта, остаток от 100. Расширение доли не выключает уже
  /// включённых. Пустой id — нет.
  bool enabledFor(Client2Feature f, String deviceId) {
    final share = shareOf(f);
    if (share <= 0) return false;
    final id = deviceId.trim();
    if (id.isEmpty) return false;
    if (share >= 100) return true;
    final digest = sha256.convert(utf8.encode('client2-${f.key}-v1|$id')).bytes;
    return ((digest[0] << 8) | digest[1]) % 100 < share;
  }

  Map<String, Object?> toLogFields() => <String, Object?>{
    for (final f in Client2Feature.values)
      if (shareOf(f) > 0) f.key: shareOf(f),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Client2Flags &&
          Client2Feature.values.every((f) => other.shareOf(f) == shareOf(f));

  @override
  int get hashCode =>
      Object.hashAll(Client2Feature.values.map((f) => shareOf(f)));
}
