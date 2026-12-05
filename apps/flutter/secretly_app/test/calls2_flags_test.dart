// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/calls2_flags.dart';
import 'package:secretly_app/entitlements/entitlement_signature.dart';

/// Блок `calls2` (ТЗ `docs/TZ_CALLS_STAGE2_CLIENT_2026-11-30.md`, 30.11.2026).
void main() {
  group('блок calls2', () {
    test('подпись побайтово как в Rust, порядок полей заморожен', () {
      // Тот же образец — в keys `calls2_signing_message_is_byte_stable…`.
      expect(
        calls2SigningMessage(
          sharesInOrder: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14],
          issuedAtMs: 1700,
        ),
        'secretly-calls2-v1|1|2|3|4|5|6|7|8|9|10|11|12|13|14|1700',
      );
      expect(Calls2Feature.values.map((f) => f.key).toList(), const [
        'recovery_backoff_share',
        'nego_drop_retry_share',
        'signal_priority_share',
        'resend_after_heal_share',
        'ringing_share',
        'ice_batch_share',
        'glare_clock_share',
        'ios_audio_keep_share',
        'media_quality_share',
        'accept_guard_share',
        'group_no_auto_rejoin_share',
        'group_connect_backoff_share',
        'group_hold_on_1to1_share',
        'group_poll_during_talk_share',
      ]);
    });

    test('без подписи или без блока — все 0; доли зажимаются', () {
      final cfg = <String, dynamic>{
        'calls2': <String, dynamic>{
          'recovery_backoff_share': 150,
          'nego_drop_retry_share': -3,
          'ringing_share': 'ten',
          'ice_batch_share': 40,
        },
      };
      expect(Calls2Flags.fromConfigResponse(cfg, verified: false),
          Calls2Flags.defaults);
      expect(
        Calls2Flags.fromConfigResponse(<String, dynamic>{}, verified: true),
        Calls2Flags.defaults,
      );
      final f = Calls2Flags.fromConfigResponse(cfg, verified: true);
      expect(f.shareOf(Calls2Feature.recoveryBackoff), 100);
      expect(f.shareOf(Calls2Feature.negoDropRetry), 0);
      expect(f.shareOf(Calls2Feature.ringing), 0);
      expect(f.shareOf(Calls2Feature.iceBatch), 40);
      expect(f.shareOf(Calls2Feature.glareClock), 0);
    });

    test('решение по устройству детерминированно и примерно по доле', () {
      const f = Calls2Flags(<Calls2Feature, int>{Calls2Feature.ringing: 25});
      var on = 0;
      for (var i = 0; i < 2000; i++) {
        final id = 'dev-$i';
        final a = f.enabledFor(Calls2Feature.ringing, id);
        expect(f.enabledFor(Calls2Feature.ringing, id), a);
        if (a) on++;
      }
      expect(on, inInclusiveRange(400, 600));
      expect(f.enabledFor(Calls2Feature.iceBatch, 'dev-1'), isFalse);
      expect(f.enabledFor(Calls2Feature.ringing, ''), isFalse);
      expect(Calls2Flags.defaults.enabledFor(Calls2Feature.ringing, 'dev-1'),
          isFalse, reason: 'по умолчанию — поведение 817');
    });
  });
}
