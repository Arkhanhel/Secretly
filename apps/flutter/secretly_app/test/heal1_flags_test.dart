// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/app/heal1_flags.dart';
import 'package:secretly_app/app/heal_ledger.dart';
import 'package:secretly_app/crypto/dart_crypto_provider.dart';
import 'package:secretly_app/entitlements/entitlement_signature.dart';
import 'package:secretly_app/storage/app_db.dart';

/// Блок `heal1` и учёт сбросов (ТЗ `docs/TZ_SESSION_RESET_STORM_2026-11-29.md`,
/// Э2 и Э0 п. 2–3, 29.11.2026).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('блок heal1', () {
    test('подпись побайтово как в Rust, порядок полей заморожен', () {
      // Тот же образец — в keys `heal1_signing_message_is_byte_stable…`.
      expect(
        heal1SigningMessage(sharesInOrder: const [5, 0, 25, 100], issuedAtMs: 1700),
        'secretly-heal1-v1|5|0|25|100|1700',
      );
      expect(Heal1Feature.values.map((f) => f.key).toList(), const [
        'resume_drain_gate_share',
        'force_reset_leader_share',
        'persisted_throttle_share',
        'resend_held_gate_share',
      ]);
    });

    test('без подписи или без блока — все 0; доли зажимаются', () {
      final cfg = <String, dynamic>{
        'heal1': <String, dynamic>{
          'resume_drain_gate_share': 150,
          'force_reset_leader_share': -3,
          'persisted_throttle_share': 'ten',
          'resend_held_gate_share': 40,
        },
      };
      expect(Heal1Flags.fromConfigResponse(cfg, verified: false),
          Heal1Flags.defaults);
      expect(
        Heal1Flags.fromConfigResponse(<String, dynamic>{}, verified: true),
        Heal1Flags.defaults,
      );
      final f = Heal1Flags.fromConfigResponse(cfg, verified: true);
      expect(f.shareOf(Heal1Feature.resumeDrainGate), 100);
      expect(f.shareOf(Heal1Feature.forceResetLeader), 0);
      expect(f.shareOf(Heal1Feature.persistedThrottle), 0);
      expect(f.shareOf(Heal1Feature.resendHeldGate), 40);
    });

    test('решение по устройству детерминированно и примерно по доле', () {
      const f = Heal1Flags(<Heal1Feature, int>{Heal1Feature.resendHeldGate: 25});
      var on = 0;
      for (var i = 0; i < 2000; i++) {
        final id = 'dev-$i';
        final a = f.enabledFor(Heal1Feature.resendHeldGate, id);
        expect(f.enabledFor(Heal1Feature.resendHeldGate, id), a);
        if (a) on++;
      }
      expect(on, inInclusiveRange(400, 600));
      expect(f.enabledFor(Heal1Feature.resumeDrainGate, 'dev-1'), isFalse);
      expect(f.enabledFor(Heal1Feature.resendHeldGate, ''), isFalse);
    });
  });

  group('учёт сбросов по дням', () {
    const day = Duration.millisecondsPerDay;
    final t0 = DateTime.utc(2026, 11, 29, 12).millisecondsSinceEpoch;

    test('сутки и неделя; старше восьми дней выбрасывается', () {
      var l = HealLedger.empty;
      l = l.record('reset.peer_silent', t0 - 9 * day);
      l = l.record('reset.peer_silent', t0 - 3 * day);
      l = l.record('reset.decrypt_failed', t0 - 3 * day);
      l = l.record('reset.peer_silent', t0);
      l = l.record('declined.relay_holds', t0);
      final back = HealLedger.decode(l.encode());
      expect(back.totals(nowMs: t0, days: 1, prefix: 'reset.'),
          {'peer_silent': 1});
      expect(back.totals(nowMs: t0, days: 7, prefix: 'reset.'),
          {'peer_silent': 2, 'decrypt_failed': 1});
      expect(back.totals(nowMs: t0, days: 7, prefix: 'declined.'),
          {'relay_holds': 1});
      expect(back.totals(nowMs: t0, days: 30), hasLength(3),
          reason: 'запись девятидневной давности выброшена при записи');
    });

    test('испорченная строка — пустой учёт', () {
      expect(HealLedger.decode('не json').totals(nowMs: t0, days: 7), isEmpty);
      expect(HealLedger.decode('[1,2]').totals(nowMs: t0, days: 7), isEmpty);
      expect(HealLedger.decode(null).totals(nowMs: t0, days: 7), isEmpty);
    });
  });

  group('Э2 в контроллере', () {
    late AppDb db;
    late AppController c;

    setUp(() async {
      db = await AppDb.openForTesting();
      c = AppController()
        ..seedRoomRuntimeForTesting(
          db: db,
          profileId: 'AAAA-AAAA-AAAA-A-AAAAAAA',
          deviceId: 'm-device',
          crypto: DartCryptoProvider(
            Uint8List.fromList(List<int>.generate(32, (i) => i)),
          ),
        );
    });

    tearDown(() async {
      await db.close();
    });

    const allOn = Heal1Flags(<Heal1Feature, int>{
      Heal1Feature.resumeDrainGate: 100,
      Heal1Feature.forceResetLeader: 100,
      Heal1Feature.persistedThrottle: 100,
      Heal1Feature.resendHeldGate: 100,
    });

    test('Р-1: пока забранный ящик не разобран — детекторы ждут, не дольше 20 с',
        () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      // Доля 0 — как раньше: не ждут.
      c.healGateOpenedAtMsForTesting = now;
      expect(c.healDetectorsHeldForTesting('t'), isFalse);

      c.heal1FlagsForTesting = allOn;
      c.healGateOpenedAtMsForTesting = now;
      expect(c.healDetectorsHeldForTesting('t'), isTrue);
      c.healGateMarkDrainedForTesting();
      expect(c.healDetectorsHeldForTesting('t'), isFalse);
      // Разбор так и не закончился — через 20 с детекторы работают.
      c.healGateOpenedAtMsForTesting = now - 21 * 1000;
      expect(c.healDetectorsHeldForTesting('t'), isFalse);
    });

    test('Р-3: принудительный сброс соблюдает 30-секундный тормоз', () {
      c.heal1FlagsForTesting = allOn;
      final stamps = c.sessionResetPingAtMsForTesting;
      final recent = DateTime.now().millisecondsSinceEpoch - 5000;
      stamps['peer-dev'] = recent;
      c.forceSessionResetPingForTesting('peer-dev', 'decrypt_failed');
      expect(stamps['peer-dev'], recent, reason: 'отказ: тормоз не прошёл');
      stamps['peer-dev'] = recent - 60 * 1000;
      c.forceSessionResetPingForTesting('peer-dev', 'decrypt_failed');
      expect(stamps['peer-dev'], greaterThan(recent), reason: 'тормоз прошёл');
    });

    test('Р-3: без доли — прежнее поведение, тормоз не действует', () {
      final stamps = c.sessionResetPingAtMsForTesting;
      final recent = DateTime.now().millisecondsSinceEpoch - 5000;
      stamps['peer-dev'] = recent;
      c.forceSessionResetPingForTesting('peer-dev', 'decrypt_failed');
      expect(stamps['peer-dev'], greaterThan(recent));
    });

    test('Р-4: тормоза переживают перезапуск; старше суток — нет', () async {
      c.heal1FlagsForTesting = allOn;
      final now = DateTime.now().millisecondsSinceEpoch;
      c.sessionResetPingAtMsForTesting['fresh-dev'] = now - 1000;
      c.sessionResetPingAtMsForTesting['old-dev'] = now - 25 * 60 * 60 * 1000;
      c.peerSilenceRecoveryAtMsForTesting['PEER'] = now - 2000;
      await c.saveHealThrottleForTesting();

      final again = AppController()
        ..seedRoomRuntimeForTesting(
          db: db,
          profileId: 'AAAA-AAAA-AAAA-A-AAAAAAA',
          deviceId: 'm-device',
        );
      await again.loadHealThrottleForTesting();
      expect(again.sessionResetPingAtMsForTesting['fresh-dev'], now - 1000);
      expect(again.sessionResetPingAtMsForTesting.containsKey('old-dev'),
          isFalse);
      expect(again.peerSilenceRecoveryAtMsForTesting['PEER'], now - 2000);
    });

    test('«Диагностика»: сбросы за сутки и неделю, отказы, нерасшифрованное',
        () async {
      c.healLedgerRecordForTesting('reset.peer_silent');
      c.healLedgerRecordForTesting('reset.peer_silent');
      c.healLedgerRecordForTesting('declined.relay_holds');
      await db.localKvCounterInc('spent_handshake_replay');
      final lines = await c.healDiagnosticsLines();
      expect(lines, contains('session_resets_24h: peer_silent=2'));
      expect(lines, contains('session_resets_7d: peer_silent=2'));
      expect(lines, contains('heal_declined_7d: relay_holds=1'));
      expect(
        lines.any((l) =>
            l.startsWith('undecryptable: карантин=0') &&
            l.contains('spent_handshake_replay=1')),
        isTrue,
      );
      expect(lines.last, startsWith('heal1: '));
    });
  });

  test('проводка: детекторы держатся воротами Р-1, повтор — по relay (Р-5)', () {
    final src = File('lib/app/app_controller.dart').readAsStringSync();
    expect(src.contains("if (_healDetectorsHeld('silence_sweep')) return;"),
        isTrue);
    expect(src.contains("if (_healDetectorsHeld('silence_peer')) return false;"),
        isTrue);
    expect(src.contains("if (_healDetectorsHeld('sender_convergence')) return;"),
        isTrue);
    expect(src.contains("'resend_skip_relay_holds'"), isTrue);
    expect(src.contains("'converge_skip_relay_holds'"), isTrue);
    expect(src.contains('final budgetEpoch = heldGate ? 0 : resendEpoch;'),
        isTrue);
    expect(src.contains("_healLedgerRecord('reset.\$cause');"), isTrue);
  });
}
