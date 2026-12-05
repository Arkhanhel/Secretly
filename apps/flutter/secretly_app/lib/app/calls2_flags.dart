// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Блок `calls2` подписанного `/v1/config` (30.11.2026,
/// docs/TZ_CALLS_STAGE2_CLIENT_2026-11-30.md): доли исправлений звонков.
///
/// Порядок значений ЗАМОРОЖЕН — он же порядок полей подписываемой строки
/// (`calls2SigningMessage`, зеркало Rust `calls2_signing_message`). Новое
/// поле — только блоком `calls3`. Неподписанный блок — все доли 0: поведение
/// выпущенной 1.9.2 (817).
enum Calls2Feature {
  recoveryBackoff('recovery_backoff_share'),
  negoDropRetry('nego_drop_retry_share'),
  signalPriority('signal_priority_share'),
  resendAfterHeal('resend_after_heal_share'),
  ringing('ringing_share'),
  iceBatch('ice_batch_share'),
  glareClock('glare_clock_share'),
  iosAudioKeep('ios_audio_keep_share'),
  mediaQuality('media_quality_share'),
  acceptGuard('accept_guard_share'),
  groupNoAutoRejoin('group_no_auto_rejoin_share'),
  groupConnectBackoff('group_connect_backoff_share'),
  groupHoldOn1to1('group_hold_on_1to1_share'),
  groupPollDuringTalk('group_poll_during_talk_share');

  const Calls2Feature(this.key);

  final String key;
}

@immutable
class Calls2Flags {
  const Calls2Flags([this._shares = const <Calls2Feature, int>{}]);

  static const Calls2Flags defaults = Calls2Flags();

  final Map<Calls2Feature, int> _shares;

  int shareOf(Calls2Feature f) => (_shares[f] ?? 0).clamp(0, 100);

  static Calls2Flags fromConfigResponse(
    Map<String, dynamic> configResponse, {
    required bool verified,
  }) {
    if (!verified) return defaults;
    final payload = configResponse['calls2'];
    if (payload is! Map) return defaults;
    return Calls2Flags(<Calls2Feature, int>{
      for (final f in Calls2Feature.values)
        f: (payload[f.key] is num ? (payload[f.key] as num).toInt() : 0).clamp(
          0,
          100,
        ),
    });
  }

  /// Включено ли для устройства: доля по хэшу, у каждой функции своя.
  bool enabledFor(Calls2Feature f, String deviceId) {
    final share = shareOf(f);
    if (share <= 0) return false;
    final id = deviceId.trim();
    if (id.isEmpty) return false;
    if (share >= 100) return true;
    final digest = sha256.convert(utf8.encode('calls2-${f.key}-v1|$id')).bytes;
    return ((digest[0] << 8) | digest[1]) % 100 < share;
  }

  Map<String, Object?> toLogFields() => <String, Object?>{
    for (final f in Calls2Feature.values)
      if (shareOf(f) > 0) f.key: shareOf(f),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Calls2Flags &&
          Calls2Feature.values.every((f) => other.shareOf(f) == shareOf(f));

  @override
  int get hashCode =>
      Object.hashAll(Calls2Feature.values.map((f) => shareOf(f)));
}
