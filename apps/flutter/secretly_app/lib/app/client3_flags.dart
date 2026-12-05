// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Доставка и сессии, этап 0 и дальше (docs/TZ_DELIVERED_WHEN_CLOSED_2026-11-28.md,
/// 28.11.2026). Блок `client2` заморожен (порядок полей = порядок подписи),
/// поэтому новые доли — отдельным подписанным блоком `client3`.
enum Client3Feature {
  /// Э0 п. 1: атомарная запись сессии после шифрования.
  ratchetCas('ratchet_cas_share'),

  /// Э0 п. 4: сохранять NACK («перешли заново») в очередь отчётов — до сих
  /// пор он молча выбрасывался.
  nackStore('nack_store_share'),

  /// Э1: «доставлено» из фонового разбора Android.
  bgReceipts('bg_receipts_share');

  const Client3Feature(this.key);

  /// Имя поля в блоке и в подписи (порядок перечисления = порядок подписи).
  final String key;
}

/// Доли блока `client3`. Не пришёл или подпись не сошлась — все 0, поведение
/// прежнее. Старые сборки блок не знают.
@immutable
class Client3Flags {
  const Client3Flags([this._shares = const <Client3Feature, int>{}]);

  static const Client3Flags defaults = Client3Flags();

  final Map<Client3Feature, int> _shares;

  int shareOf(Client3Feature f) => (_shares[f] ?? 0).clamp(0, 100);

  static Client3Flags fromConfigResponse(
    Map<String, dynamic> configResponse, {
    required bool verified,
  }) {
    if (!verified) return defaults;
    final payload = configResponse['client3'];
    if (payload is! Map) return defaults;
    return Client3Flags(<Client3Feature, int>{
      for (final f in Client3Feature.values)
        f: (payload[f.key] is num ? (payload[f.key] as num).toInt() : 0).clamp(
          0,
          100,
        ),
    });
  }

  /// Детерминированно по устройству: sha256('client3-<поле>-v1|' + device_id),
  /// два первых байта, остаток от 100. Пустой id — нет.
  bool enabledFor(Client3Feature f, String deviceId) {
    final share = shareOf(f);
    if (share <= 0) return false;
    final id = deviceId.trim();
    if (id.isEmpty) return false;
    if (share >= 100) return true;
    final digest = sha256.convert(utf8.encode('client3-${f.key}-v1|$id')).bytes;
    return ((digest[0] << 8) | digest[1]) % 100 < share;
  }

  Map<String, Object?> toLogFields() => <String, Object?>{
    for (final f in Client3Feature.values)
      if (shareOf(f) > 0) f.key: shareOf(f),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Client3Flags &&
          Client3Feature.values.every((f) => other.shareOf(f) == shareOf(f));

  @override
  int get hashCode =>
      Object.hashAll(Client3Feature.values.map((f) => shareOf(f)));
}

/// Э1 (28.11.2026): решение долей для фонового изолята.
///
/// Фон не ходит за конфигом и не проверяет подпись: решение по ЭТОМУ
/// устройству, принятое основным изолятом из подписанного `/v1/config`,
/// он читает из `SharedPreferences`. Запись старше [maxAgeMs] не действует —
/// так выключение доли доходит до фона самое позднее за трое суток, даже если
/// человек не открывал приложение (открыл — сразу).
@immutable
class Client3BackgroundGate {
  const Client3BackgroundGate({required this.ratchetCas, required this.bgReceipts});

  static const String prefsKey = 'client3_bg_gate_v1';
  static const int maxAgeMs = 72 * 60 * 60 * 1000;
  static const Client3BackgroundGate off =
      Client3BackgroundGate(ratchetCas: false, bgReceipts: false);

  final bool ratchetCas;
  final bool bgReceipts;

  /// Отчёты из фона — только вместе с атомарной записью сессии (Э0 п. 1).
  bool get bgReceiptsUsable => bgReceipts && ratchetCas;

  static String encode({
    required bool ratchetCas,
    required bool bgReceipts,
    required int nowMs,
  }) => jsonEncode(<String, Object?>{
    'cas': ratchetCas,
    'bgr': bgReceipts,
    'at': nowMs,
  });

  /// Нет записи, она испорчена, из будущего или старше [maxAgeMs] — [off].
  static Client3BackgroundGate decode(String? raw, {required int nowMs}) {
    if (raw == null || raw.isEmpty) return off;
    try {
      final m = jsonDecode(raw);
      if (m is! Map) return off;
      final at = m['at'];
      if (at is! num) return off;
      final age = nowMs - at.toInt();
      if (age < 0 || age > maxAgeMs) return off;
      return Client3BackgroundGate(
        ratchetCas: m['cas'] == true,
        bgReceipts: m['bgr'] == true,
      );
    } catch (_) {
      return off;
    }
  }
}
