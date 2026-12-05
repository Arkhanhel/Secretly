// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:shared_preferences/shared_preferences.dart';

import '../app/app_controller.dart';
import '../app/client3_flags.dart';
import '../crypto/crypto_factory.dart';
import '../security/secure_secrets.dart';
import '../diagnostics/diag_log.dart';
import '../ratchet/session_manager_v3.dart';
import '../security/device_keys.dart';
import '../storage/app_db.dart';
import '../transport/keys_client.dart';
import 'background_inbound_processor.dart';
import 'background_inbox_fetcher.dart';
import 'background_queued_receipt.dart';

/// Glue that lets the background inbox isolate DECRYPT what it fetches instead
/// of only staging ciphertext (TZ_BG_DECRYPT_2026-07-23). Lives in its own file
/// so the fetcher does not import AppController directly — AppController already
/// imports the fetcher for its pref keys, and a mutual import is a smell.
///
/// The cross-isolate lease is taken HERE, around the whole pass: it is what
/// makes this isolate the sole ratchet writer while the main isolate sleeps.
/// Every obstacle — no keys URL yet, lease busy (main is active), any error —
/// returns null, and the caller falls back to the old download-only staging,
/// so this can only ADD delivery, never remove the safety net.
class BackgroundDecrypt {
  const BackgroundDecrypt._();

  static const String _leaseHolder = 'bg-inbox';
  /// Срок аренды фонового прохода.
  ///
  /// 🔴 БЫЛО 2 МИНУТЫ (до 07.10.2026). Проход ограничен бюджетом в 12 секунд
  /// (`BackgroundInboxFetcher._overallBudget`), и, упёршись в него, может быть
  /// остановлен системой вместе с движком — не отпустив аренду. Тогда главный
  /// изолят ждал её две минуты. Дольше бюджета с запасом держать незачем.
  static const int _leaseTtlMs = 20 * 1000;

  /// Attempt an in-background decrypt pass over [items] (relay `/v1/pending`
  /// rows: `{msg_id, ciphertext_b64}`). Returns a short status string on a real
  /// attempt, or null when the caller should stage instead.
  static Future<BackgroundInboundResult?> run({
    required AppDb db,
    required SharedPreferences prefs,
    required String profileId,
    required String deviceId,
    required String keysBaseUrlRaw,
    required List<Map<String, dynamic>> items,
    required int nowMs,
    /// Подтверждает приём реле. `null` — не подтверждать (прежнее поведение).
    Future<bool> Function({required int seq, required String msgId})? ack,
    /// Перед каждым сообщением: `true` — прекратить и отдать базу.
    Future<bool> Function()? shouldYield,
    /// Э1: отправить конверт «доставлено» (подписанный `POST /v1/send`).
    /// `null` — отчёты из фона не отправляются (прежнее поведение).
    Future<bool> Function(BackgroundQueuedReceipt receipt)? sendReceipt,
    /// Э1: конец бюджета прохода (мс эпохи). Без него отчёты не шлются.
    int? deadlineMs,
  }) async {
    final keysBase = Uri.tryParse(keysBaseUrlRaw.trim());
    if (keysBase == null || !keysBase.hasScheme) {
      // No keys-URL snapshot yet (first run before the foreground wrote it).
      return null;
    }

    // Sole-writer guarantee. If the main isolate — or another background pass —
    // holds the lease, do not touch the ratchet; stage instead.
    final gotLease = await db.acquireDecryptLease(
      holder: _leaseHolder,
      nowMs: nowMs,
      ttlMs: _leaseTtlMs,
    );
    if (!gotLease) {
      DiagLog.event('push', 'bg_decrypt_lease_busy', const {});
      return null;
    }

    // Re-check the main-isolate heartbeat UNDER the lease. The fetch that got us
    // here can take seconds, during which the app may have been opened; if the
    // foreground came alive in that gap it is about to write the ratchet, so we
    // must not. This closes the "foreground woke while I was fetching" window;
    // the foreground closes the mirror window by waiting on this lease.
    try {
      await prefs.reload();
    } catch (_) {}
    final aliveAt =
        prefs.getInt(BackgroundInboxFetcher.prefsMainIsolateAliveAtMsKey) ?? 0;
    if (nowMs - aliveAt < BackgroundInboxFetcher.mainIsolateFreshMs) {
      await db.releaseDecryptLease(_leaseHolder);
      DiagLog.event('push', 'bg_decrypt_yield_main_alive', const {});
      return null;
    }

    try {
      // F-CONTENTKEY-2 (2026-07-31): read-only, and a miss ABORTS the pass.
      //
      // This isolate is woken by a push, which routinely means a locked device
      // — precisely when the keychain reports a perfectly good item as missing.
      // Going through get-or-create here could mint a fresh content key and
      // orphan every local copy the main app had written. There is nothing to
      // gain by continuing without the key either: the pass would decrypt the
      // wire and then be unable to store the plaintext.
      final contentKey = await SecureSecrets.create().readCryptoKeyIfExists();
      if (contentKey == null) {
        // The lease is released by this method's `finally`, unlike the early
        // returns above, which sit outside the try.
        DiagLog.event('push', 'bg_decrypt_no_content_key', const {});
        return null;
      }
      final crypto = CryptoFactory.fromKey(contentKey);
      // Э1: решение долей по этому устройству — из настроек (основной изолят
      // кладёт его из подписанного конфига, см. Client3BackgroundGate).
      // Атомарная запись сессии в этом изоляте — по той же доле, что и в
      // основном; без неё отчёты из фона не шифруются вовсе.
      final gate = AppController.client2AllOnForCheckBuild
          ? const Client3BackgroundGate(ratchetCas: true, bgReceipts: true)
          : Client3BackgroundGate.decode(
              prefs.getString(Client3BackgroundGate.prefsKey),
              nowMs: DateTime.now().millisecondsSinceEpoch,
            );
      // Только включаем, не выключаем: на iOS этот проход идёт в основном
      // изоляте, и его собственное решение затирать нельзя.
      if (gate.ratchetCas) RatchetSessionManagerV3.casPersistEnabled = true;
      final keysClient = KeysClient(baseUrl: keysBase);
      final ratchet = RatchetSessionManagerV3(
        db: db,
        deviceKeys: DeviceKeys.create(),
        keysClient: keysClient,
        // fetchBundleAuthed omitted: a decrypt-only pass never initiates a
        // session, so it never fetches a peer bundle. Foreground owns sending.
      );
      final controller = AppController();
      await controller.bootstrapForBackgroundInbound(
        db: db,
        crypto: crypto,
        ratchetV3: ratchet,
        keys: keysClient,
        prefs: prefs,
        profileId: profileId,
        deviceId: deviceId,
      );

      final wires = <BackgroundInboundWire>[
        for (final it in items)
          BackgroundInboundWire(
            msgId: (it['msg_id'] as String?)?.trim() ?? '',
            ciphertextB64: it['ciphertext_b64'] as String? ?? '',
            // Номер из ответа реле. Раньше терялся здесь, и подтвердить приём
            // было нечем: он входит в подписываемое сообщение.
            seq: (it['seq'] as num?)?.toInt(),
          ),
      ];

      // No controller.dispose(): it would tear down the shared db handle the
      // caller still closes in its own finally, and this isolate is thrown away
      // the moment the pass returns.
      // 🔴 Э0 п. 3 (28.11.2026, ТЗ «доставлено при закрытом», Н-4): перед
      // КАЖДЫМ конвертом — продлить аренду. Не продлилась — её забрал
      // основной изолят (силой после 3 с ожидания) или она истекла и её занял
      // другой: дальше храповик не трогаем. Раньше аренда бралась один раз на
      // весь проход (до ~20 с при сроке 20 с) и не перепроверялась.
      Future<bool> yieldOrLeaseLost() async {
        if (shouldYield != null && await shouldYield()) return true;
        final still = await db.acquireDecryptLease(
          holder: _leaseHolder,
          nowMs: DateTime.now().millisecondsSinceEpoch,
          ttlMs: _leaseTtlMs,
        );
        if (!still) {
          DiagLog.event('push', 'bg_decrypt_lease_lost', const {});
          return true;
        }
        return false;
      }

      final result = await BackgroundInboundProcessor.applyWires(
        db: db,
        wires: wires,
        decrypt: controller.handleDeliveredInBackground,
        ack: ack,
        nowMs: nowMs,
        shouldYield: yieldOrLeaseLost,
      );
      if (sendReceipt != null && deadlineMs != null && gate.bgReceiptsUsable) {
        await _sendDeliveredReceipts(
          controller: controller,
          db: db,
          sendReceipt: sendReceipt,
          deadlineMs: deadlineMs,
          yieldOrLeaseLost: yieldOrLeaseLost,
        );
      }
      return result;
    } catch (e) {
      DiagLog.event('push', 'bg_decrypt_error', {'err': e.runtimeType.toString()});
      return null; // caller stages everything as before
    } finally {
      await db.releaseDecryptLease(_leaseHolder);
    }
  }

  /// Э1: сколько прохода нужно в запасе, чтобы начать отчёты / отправить
  /// ещё один конверт (запрос отправки ограничен 4 с).
  static const int receiptsStartReserveMs = 5000;
  static const int receiptSendReserveMs = 4500;

  /// Э1: «доставлено» из фона — под той же арендой, после разбора. Никогда не
  /// бросает: не вышло — строки в `pending_receipts` или в исходящих, их
  /// отправит приложение (relay отбрасывает повтор того же msg_id).
  static Future<void> _sendDeliveredReceipts({
    required AppController controller,
    required AppDb db,
    required Future<bool> Function(BackgroundQueuedReceipt receipt) sendReceipt,
    required int deadlineMs,
    required Future<bool> Function() yieldOrLeaseLost,
  }) async {
    int leftMs() => deadlineMs - DateTime.now().millisecondsSinceEpoch;
    try {
      if (leftMs() < receiptsStartReserveMs) {
        DiagLog.event('receipt', 'bg_no_budget', {'left_ms': leftMs()});
        return;
      }
      final queued = await controller.queueDeliveredReceiptsFromBackground(
        shouldStop: () async =>
            leftMs() < receiptSendReserveMs || await yieldOrLeaseLost(),
      );
      var sent = 0;
      for (final q in queued) {
        if (leftMs() < receiptSendReserveMs) break;
        var ok = false;
        try {
          ok = await sendReceipt(q);
        } catch (_) {
          ok = false;
        }
        if (!ok) continue; // строка в исходящих — отправит приложение
        try {
          await db.outboxMarkSent(q.msgId);
        } catch (_) {}
        sent += 1;
      }
      if (queued.isNotEmpty) {
        DiagLog.event('receipt', 'bg_sent', {
          'sent': sent,
          'queued': queued.length,
        });
      }
    } catch (e) {
      DiagLog.event('receipt', 'bg_receipts_error', {
        'err': e.runtimeType.toString(),
      });
    }
  }
}
