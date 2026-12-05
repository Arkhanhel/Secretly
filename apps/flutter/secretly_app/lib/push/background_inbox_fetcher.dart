// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, visibleForTesting;
import 'package:shared_preferences/shared_preferences.dart';

import '../diagnostics/diag_log.dart';
import '../security/auth_signer.dart';
import '../security/device_keys.dart';
import '../security/secure_secrets.dart';
import '../storage/app_db.dart';
import 'background_decrypt.dart';
import 'background_queued_receipt.dart';
import '../transport/resilient_http_client.dart';
import '../version/app_package_info.dart';
import 'background_worker.dart';
import '../transport/attested_senders.dart';
import '../transport/server_clock.dart';
import 'clock_retry.dart';

/// BACKGROUND DRAIN (2026-07-16, delivery-wake audit, client P0).
///
/// The FCM/APNs background handler used to only write a SharedPreferences
/// "wake hint" — the message body was fetched no earlier than the next
/// foreground open. This fetcher runs INSIDE the push-wake execution window
/// (~10-20s on Android high-priority FCM, ~30s on iOS content-available) and
/// stages the pending mailbox locally so that opening the app shows the
/// messages instantly — even with no network at that moment (elevator,
/// basement): "зашёл в приложение — и всё уже там".
///
/// Design: DECRYPT-AND-APPLY when it is safe to, STAGE otherwise
/// (TZ_BG_DECRYPT_2026-07-23). Originally this isolate only staged ciphertext,
/// which meant nothing was shown until the app was next opened by hand — on a
/// phone the OS keeps killed, that was hours of "notifications but no messages".
///   * It now DECRYPTS via [BackgroundDecrypt], which runs the real delivery
///     path (`_handleDelivered`) under the cross-isolate decrypt lease, then
///     persists and posts a notification with the decrypted preview.
///   * The Double Ratchet must have exactly ONE writer at a time. That is the
///     lease: the foreground holds it while alive, so this isolate cannot take
///     it until the app has been dead long enough to expire it; and the pass
///     re-checks the main-isolate heartbeat under the lease, so a foreground
///     that woke mid-fetch makes it yield. The clobber race that caused the
///     2026-07-08 message loss is thus structurally excluded, not merely
///     avoided by timing.
///   * On ANY obstacle — lease busy, no keys-URL snapshot yet, any error — it
///     falls back to the old STAGE path (`inboxQuarantineUpsert`), whose replay
///     driver applies rows idempotently on the next foreground open. So the
///     change can only ADD delivery and never removes the safety net.
///   * A staged (not decrypted) row is left un-acked so the relay redelivers
///     it; a decrypted row is marked seen so neither the next pass nor the
///     foreground re-processes it. Nothing is dropped, nothing is reordered.
///
/// Concurrency safety:
///   * Skipped entirely while the main isolate is provably alive (heartbeat
///     pref, see [prefsMainIsolateAliveAtMsKey]) — a live app drains itself.
///   * The DB is WAL with busy_timeout=7000; the lease is the logical guard on
///     top of that file-level serialization.
///   * The DB passphrase is read STRICTLY read-only
///     ([SecureSecrets.readDbPassphraseIfExists]) — a glitching keystore read
///     in the background must never rotate/delete the main app's passphrase.
class BackgroundInboxFetcher {
  BackgroundInboxFetcher._();

  /// Written by the main isolate whenever relay endpoints are (re)resolved —
  /// including per-profile server-binding overrides that a dart-define
  /// constant would miss.
  static const String prefsBaseUrlKey = 'bg_fetch_relay_http_base_url';
  // Keys-server base URL, so the background isolate can build the ratchet's
  // KeysClient (TZ_BG_DECRYPT_2026-07-23). A decrypt-only pass does not call the
  // keys network, but the client must point somewhere real, not a placeholder.
  static const String prefsKeysBaseUrlKey = 'bg_fetch_keys_http_base_url';

  /// Heartbeat stamped by the main isolate's pump timer (throttled). Fresh
  /// value ⇒ the main isolate owns draining and this fetcher stands down.
  static const String prefsMainIsolateAliveAtMsKey = 'main_isolate_alive_at_ms';

  /// Fresh-enough window for the heartbeat. The main-isolate stamp is written
  /// at least every ~10s while it is actually running (foreground or alive
  /// background), so 25s of silence ⇒ it is dead or frozen and cannot drain.
  static const int mainIsolateFreshMs = 25000;

  /// Срок аренды храповика основного изолята — та же величина, что
  /// `AppController._decryptLeaseTtlMs` (продлевается вместе с отметкой
  /// живости). 🔴 Н-12 (28.11.2026): уступка ждала только отметку (25 с), а
  /// аренда держалась ещё 5 с — повторный проход приходил в эту щель,
  /// получал `bg_decrypt_lease_busy` и складывал конверты нерасшифрованными до
  /// открытия приложения (журнал 780: 16 конвертов, 2,5 с до конца аренды).
  static const int mainLeaseTtlMs = 30000;

  static const Duration _overallBudget = Duration(seconds: 12);
  static const Duration _httpTimeout = Duration(seconds: 8);

  /// Таймаут повтора после отказа по времени. Ожидание главного изолята
  /// оставляет на работу [_workReserve] (7 с): первый отказ укладывается в 3 с
  /// (`sendSignedWithClockRetry`), повтор — в 4.
  static const Duration _retryHttpTimeout = Duration(seconds: 4);
  static const int _fetchLimit = 200;

  /// Entry point for the push background handler. Never throws; never runs
  /// longer than [_overallBudget].
  /// Идущий проход в этом изоляте (23.11.2026, журнал Xiaomi: на каждый
  /// пуш — свой проход, и они дрались за базу — `SqfliteDatabaseException`
  /// и таймауты). Проход забирает весь ящик, поэтому пуш во время прохода
  /// ничего не добавляет — пропускаем его.
  static Future<void>? _inFlight;

  static Future<void> runFromPushWake() {
    final running = _inFlight;
    if (running != null) {
      DiagLog.event('push', 'bg_fetch_skip_busy', const {});
      return running;
    }
    final pass = _runFromPushWakeOnce();
    _inFlight = pass;
    return pass.whenComplete(() {
      if (identical(_inFlight, pass)) _inFlight = null;
    });
  }

  static Future<void> _runFromPushWakeOnce() async {
    // 🔴 23.11.2026: `timeout` не останавливает работу — проход продолжал
    // держать базу после «bg_fetch_timeout», и открытое приложение ждало
    // её десятки секунд (журнал Xiaomi: запуск 90 с). Флаг останавливает
    // проход на следующем сообщении.
    final stop = _PassStop();
    final work = _run(stop);
    try {
      final outcome = await work.timeout(_overallBudget);
      DiagLog.event('push', 'bg_fetch_done', {'outcome': outcome});
    } on TimeoutException {
      DiagLog.event('push', 'bg_fetch_timeout', const {});
      // 🔴 НЕ ВОЗВРАЩАТЬСЯ, ПОКА ПРОХОД НЕ ЗАКРЫЛ БАЗУ (23.11.2026, журнал
      // Xiaomi). Раньше обработчик пуша отчитывался «готово» по таймауту,
      // система гасила фоновый движок, а его подключение с незакрытой
      // записью оставалось висеть: «database is locked» у открытого
      // приложения минутами, вплоть до сообщений, которые нечем записать.
      // Теперь проход дорабатывает текущее сообщение, закрывает базу в
      // своём finally, и только потом мы возвращаемся.
      stop.stopped = true;
      try {
        await work.timeout(const Duration(seconds: 8));
      } catch (_) {
        DiagLog.event('push', 'bg_fetch_stop_slow', const {});
      }
    } catch (e) {
      DiagLog.event('push', 'bg_fetch_failed', {
        'err_type': '${e.runtimeType}',
      });
    }
  }

  /// Test-only window onto [_run]'s outcome codes (guards are pure prefs
  /// logic and must stay covered without plugin mocks).
  @visibleForTesting
  static Future<String> debugRunForTest() => _run(_PassStop());

  /// Приложение открыто (главный изолят поставил свежую отметку) — фоновому
  /// проходу пора отдать базу. Отметку ставит запуск приложения первым
  /// шагом и насос каждые ~10 с.
  static Future<bool> mainIsolateIsAlive(SharedPreferences prefs) async {
    try {
      await prefs.reload();
    } catch (_) {}
    final aliveAt = prefs.getInt(prefsMainIsolateAliveAtMsKey) ?? 0;
    return DateTime.now().millisecondsSinceEpoch - aliveAt < mainIsolateFreshMs;
  }

  /// Сколько оставляем прохода на саму работу после ожидания.
  ///
  /// Бюджет прохода 12 секунд, и в поле он уже не всегда выдерживается. Ждать
  /// дольше — значит успеть дождаться и не успеть забрать, то есть поменять
  /// одну неудачу на другую.
  static const Duration _workReserve = Duration(seconds: 7);

  /// Ждёт, пока отметка «главный изолят жив» протухнет.
  ///
  /// Возвращает `true`, если главного больше нет и работать можно.
  ///
  /// 🔴 ПОСЛЕ ОЖИДАНИЯ ОТМЕТКА ПЕРЕЧИТЫВАЕТСЯ. Если главный за это время подал
  /// признак жизни — уступаем, как и раньше. Иначе мы бы дождались протухания,
  /// которого уже нет, и полезли в ратчет вторым писателем.
  static Future<bool> _awaitMainIsolateStandDown(SharedPreferences prefs) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final aliveAt = prefs.getInt(prefsMainIsolateAliveAtMsKey) ?? 0;
    final ageMs = now - aliveAt;
    // Н-12: ждём не отметку, а конец аренды — её продлевают тем же ударом.
    if (ageMs >= mainLeaseTtlMs) return true;

    // Сколько аренде осталось жить, плюс небольшой запас на разъезд часов.
    final remainingMs = mainLeaseTtlMs - ageMs + 500;
    final budgetMs = _overallBudget.inMilliseconds - _workReserve.inMilliseconds;
    if (remainingMs > budgetMs) {
      // Не влезает: уступаем как раньше. Ждать дольше бюджета бессмысленно —
      // проход всё равно оборвут, и мы потеряем ещё и время на работу.
      //
      // 🔴 НО УСТУПАЕМ НЕ В ПУСТОТУ. Заказываем один проход на момент, когда
      // отметка протухнет. Без этого именно здесь сообщения и оставались
      // лежать: пуши кончались раньше, чем истекала живость.
      DiagLog.event('push', 'bg_fetch_skip_main_alive', {
        'age_ms': ageMs,
        'need_ms': remainingMs,
      });
      await BackgroundWorker.scheduleStandDownRetry(
        prefs: prefs,
        delay: Duration(milliseconds: remainingMs + 2000),
      );
      return false;
    }

    DiagLog.event('push', 'bg_wait_main_standdown', {
      'age_ms': ageMs,
      'wait_ms': remainingMs,
    });
    await Future<void>.delayed(Duration(milliseconds: remainingMs));

    try {
      await prefs.reload();
    } catch (_) {}
    final afterNow = DateTime.now().millisecondsSinceEpoch;
    final afterAlive = prefs.getInt(prefsMainIsolateAliveAtMsKey) ?? 0;
    final afterAge = afterNow - afterAlive;
    if (afterAge < mainIsolateFreshMs) {
      // Главный ожил, пока мы ждали. Это удача, а не потеря: он и вычерпает.
      DiagLog.event('push', 'bg_wait_main_revived', {'age_ms': afterAge});
      return false;
    }
    return true;
  }

  static Future<String> _run(_PassStop stop) async {
    final prefs = await SharedPreferences.getInstance();
    // SharedPreferences caches per isolate; make sure we read the MAIN
    // isolate's latest heartbeat/config, not a stale snapshot.
    try {
      await prefs.reload();
    } catch (_) {}

    // 🔴 УСТУПАЯ — ПОДОЖДАТЬ, А НЕ БРОСИТЬ (12.08.2026).
    //
    // Замер: главный изолят замёрз в 00:59:42, пуши пришли на 13-й, 17-й и 22-й
    // секунде — все внутри окна живости в 25 с, и проход трижды ушёл ни с чем.
    // На 25-й секунде отметка протухла, но будить стало НЕЧЕМ: пуши кончились, а
    // дедуп реле не даст разбудить теми же конвертами. Сообщения пролежали
    // четыре минуты и разобрались лишь когда переотправка отправителя создала
    // новые конверты.
    //
    // Сама уступка ПРАВИЛЬНА и остаётся: за время выборки человек может открыть
    // приложение, и тогда ратчет тронет главный изолят. Мы чиним не право, а то,
    // что уступка ничем не заканчивалась.
    //
    // Ждать надо не фиксированные 25 секунд, а СКОЛЬКО ОСТАЛОСЬ отметке жить:
    // она обновляется раз в 10 с, поэтому её возраст в момент пуша — случайная
    // величина, и в замере не хватало всего 3–12 секунд.
    final waited = await _awaitMainIsolateStandDown(prefs);
    if (!waited) return 'skip_main_alive';

    final baseRaw = (prefs.getString(prefsBaseUrlKey) ?? '').trim();
    final deviceId = (prefs.getString('device_id') ?? '').trim();
    final profileId = (prefs.getString('profile_id') ?? '').trim();
    if (baseRaw.isEmpty || deviceId.isEmpty || profileId.isEmpty) {
      DiagLog.event('push', 'bg_fetch_skip_unconfigured', {
        'has_base': baseRaw.isNotEmpty,
        'has_dev': deviceId.isNotEmpty,
      });
      return 'skip_unconfigured';
    }
    final base = Uri.tryParse(baseRaw);
    if (base == null) return 'skip_bad_base_url';
    final fromSeq = prefs.getInt('relay_next_seq') ?? 1;

    // Authed GET /v1/pending — same signature scheme as the main pump. The
    // relay MIN-clamps from_seq, so even a stale cursor returns every unacked
    // row.
    final identityKeyPair = await DeviceKeys.create().loadIdentityKeyPair(
      profileId: profileId,
      deviceId: deviceId,
    );
    List<Map<String, dynamic>> items;
    final client = createResilientHttpClient();
    try {
      final uri = base.resolve(
        '/v1/pending/$deviceId?from_seq=$fromSeq&limit=$_fetchLimit',
      );
      // Поправка часов в этом изоляте стартует с нуля: при отказе по времени
      // запрос подписывается заново и уходит ещё раз (sendSignedWithClockRetry).
      final resp = await sendSignedWithClockRetry((tsMs, isRetry) async {
        final nonceB64 = AuthSigner.randomNonceB64(bytes: 16);
        final sigB64 = await AuthSigner.signEd25519B64(
          identityKeyPair: identityKeyPair,
          message: AuthSigner.relayHttpPendingMessage(
            deviceId: deviceId,
            fromSeq: fromSeq,
            limit: _fetchLimit,
            tsMs: tsMs,
            nonceB64: nonceB64,
          ),
        );
        return client
            .get(
              uri,
              headers: {
                'x-secretly-device-id': deviceId,
                'x-secretly-ts-ms': tsMs.toString(),
                'x-secretly-nonce-b64': nonceB64,
                'x-secretly-signature-b64': sigB64,
                // 🔴 Номер сборки для замера раскатки. Фоновый изолят собирает
                // заголовки вручную и не проходит через _signedRelayHeaders, из-за
                // чего устройства, живущие в фоне, в замер не попадали вовсе.
                if (AppPackageInfo.buildNumberFromEnv.isNotEmpty)
                  'x-secretly-client-build': AppPackageInfo.buildNumberFromEnv,
              },
            )
            .timeout(isRetry ? _retryHttpTimeout : _httpTimeout);
      });
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        DiagLog.event('push', 'bg_fetch_http_status', {
          'status': resp.statusCode,
        });
        return 'http_${resp.statusCode}';
      }
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      items = (json['items'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
      // ИД-1 / С-1: the relay's word on who sent each wire, for the
      // background decrypt in this isolate and for the park below.
      for (final it in items) {
        AttestedSenders.record(it['msg_id'] as String?, it['from_device_id']);
      }
    } catch (_) {
      client.close();
      rethrow;
    }
    // 🔴 КЛИЕНТ ЗАКРЫВАТЬ ЗДЕСЬ НЕЛЬЗЯ. Ниже им же уходят подтверждения, и
    // закрытие в этом месте (12.08.2026) обесценивало их ВСЕ: каждый POST падал
    // мгновенно на «клиент уже закрыт», ящик реле не пустел, и реле бесконечно
    // будило телефон по тем же самым конвертам. Замер: 0 принятых подтверждений
    // у устройства при seq, выросшем с 271 до 285.
    if (items.isEmpty) {
      client.close();
      return 'empty';
    }

    // Stage ciphertexts. Passphrase strictly read-only: no key present (fresh
    // install pre-registration, keystore hiccup) ⇒ skip silently.
    final passRead = await SecureSecrets.create().readDbPassphraseWithReason();
    final dbPass = passRead.value;
    if (dbPass == null) {
      client.close();
      DiagLog.event('push', 'bg_fetch_skip_no_passphrase', {
        'reason': passRead.reason ?? 'absent',
      });
      return 'skip_no_passphrase';
    }
    final AppDb db;
    try {
      // Своё соединение: `close()` в конце не должен закрыть базу основному
      // приложению, если оно живо (см. [AppDb.open]).
      db = await AppDb.open(passphrase: dbPass, shared: false);
    } catch (_) {
      client.close();
      rethrow;
    }
    try {
      // TZ_BG_DECRYPT_2026-07-23: try to DECRYPT here, so the message shows the
      // moment it arrives instead of waiting for the user to open the app. The
      // decrypt pass takes the cross-isolate lease and falls back to staging on
      // any obstacle (lease busy = main isolate active, no keys URL yet, error),
      // so it can only ADD delivery over the old download-only behaviour.
      final keysBaseRaw = (prefs.getString(prefsKeysBaseUrlKey) ?? '').trim();
      // 🔴 ПОДТВЕРЖДЕНИЕ ИЗ ФОНА (12.08.2026).
      //
      // Раньше фоновый проход применял сообщение и не говорил об этом реле:
      // в комментарии стояло допущение «подтвердит следующий насос переднего
      // плана». Верно — но только когда человек ОТКРОЕТ приложение. До тех пор
      // конверт висит в ящике реле (замер 11.08: остаток 6 → 7 → 7 → 7, ноль
      // подтверждений за 25 минут).
      //
      // Подписываем тем же ключом и той же схемой, что и выборку выше.
      Future<bool> ackOne({required int seq, required String msgId}) async {
        try {
          // Время сервера, как у выборки выше: сырое время устройства со
          // сбитыми часами делало КАЖДОЕ фоновое подтверждение недействительным,
          // и реле снова будило телефон по тем же конвертам.
          final ackTsMs = ServerClock.instance.nowMs();
          final ackNonceB64 = AuthSigner.randomNonceB64(bytes: 16);
          final ackSigB64 = await AuthSigner.signEd25519B64(
            identityKeyPair: identityKeyPair,
            message: AuthSigner.relayHttpAckMessage(
              deviceId: deviceId,
              seq: seq,
              tsMs: ackTsMs,
              nonceB64: ackNonceB64,
            ),
          );
          final resp = await client
              .post(
                base.resolve('/v1/ack'),
                headers: <String, String>{
                  'content-type': 'application/json',
                  'x-secretly-device-id': deviceId,
                  'x-secretly-ts-ms': ackTsMs.toString(),
                  'x-secretly-nonce-b64': ackNonceB64,
                  'x-secretly-signature-b64': ackSigB64,
                  if (AppPackageInfo.buildNumberFromEnv.isNotEmpty)
                    'x-secretly-client-build':
                        AppPackageInfo.buildNumberFromEnv,
                },
                body: jsonEncode(<String, Object?>{
                  'device_id': deviceId,
                  'seq': seq,
                  'msg_id': msgId,
                }),
              )
              .timeout(const Duration(seconds: 4));
          return resp.statusCode >= 200 && resp.statusCode < 300;
        } catch (_) {
          // Отказ подписи на заблокированном телефоне, обрыв сети, таймаут.
          // Вызывающий положит подтверждение в очередь; реле пришлёт снова.
          return false;
        }
      }

      // Э1: «доставлено» тем же ключом и той же схемой, что фоновая отправка
      // исходящих (BackgroundWorker): msg_id уже в исходящих, relay отбросит
      // повтор, если его потом отправит и приложение.
      Future<bool> sendReceiptOne(BackgroundQueuedReceipt r) async {
        try {
          final resp = await sendSignedWithClockRetry((tsMs, _) async {
            final nonceB64 = AuthSigner.randomNonceB64(bytes: 16);
            final sigB64 = await AuthSigner.signEd25519B64(
              identityKeyPair: identityKeyPair,
              message: AuthSigner.relayHttpSendMessage(
                fromDeviceId: deviceId,
                toDeviceId: r.toDeviceId,
                msgId: r.msgId,
                ciphertextB64: r.ciphertextB64,
                ttlSeconds: r.ttlSeconds,
                transportMetaJson: null,
                tsMs: tsMs,
                nonceB64: nonceB64,
              ),
            );
            return client
                .post(
                  base.resolve('/v1/send'),
                  headers: <String, String>{
                    'content-type': 'application/json',
                    'x-secretly-device-id': deviceId,
                    'x-secretly-ts-ms': tsMs.toString(),
                    'x-secretly-nonce-b64': nonceB64,
                    'x-secretly-signature-b64': sigB64,
                    if (AppPackageInfo.buildNumberFromEnv.isNotEmpty)
                      'x-secretly-client-build':
                          AppPackageInfo.buildNumberFromEnv,
                  },
                  body: jsonEncode(<String, Object?>{
                    'to_device_id': r.toDeviceId,
                    'msg_id': r.msgId,
                    'ciphertext_b64': r.ciphertextB64,
                    'ttl_seconds': r.ttlSeconds,
                  }),
                )
                .timeout(const Duration(seconds: 4));
          }, retryOnlyWithin: const Duration(seconds: 1));
          return resp.statusCode >= 200 && resp.statusCode < 300;
        } catch (_) {
          return false;
        }
      }

      Future<bool> yieldNow() async =>
          stop.stopped || await mainIsolateIsAlive(prefs);
      final decrypted = await BackgroundDecrypt.run(
        db: db,
        prefs: prefs,
        profileId: profileId,
        deviceId: deviceId,
        keysBaseUrlRaw: keysBaseRaw,
        items: items,
        nowMs: DateTime.now().millisecondsSinceEpoch,
        ack: ackOne,
        shouldYield: yieldNow,
        // Э1 (Android) и Э2 (iPhone, 28.11.2026: замер показал, что iOS будит
        // приложение на каждый пуш). Одна доля `bg_receipts_share` на обе
        // платформы: блок `client3` заморожен подписью, отдельная доля iPhone —
        // это новый блок и выкладка keys.
        sendReceipt: defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS
            ? sendReceiptOne
            : null,
        deadlineMs: stop.startedAtMs + _overallBudget.inMilliseconds,
      );
      if (decrypted != null) {
        DiagLog.event('push', 'bg_fetch_decrypted', {
          'applied': decrypted.applied,
          'staged': decrypted.staged,
          'skipped': decrypted.skipped,
          'from_seq': fromSeq,
        });
        return 'decrypted_${decrypted.applied}_staged_${decrypted.staged}';
      }

      // Приложение уже открыто — складывать нечего: оно заберёт ящик само,
      // а запись в базу сейчас только задержит его запуск.
      if (await yieldNow()) {
        DiagLog.event('push', 'bg_fetch_yield_main_alive', const {});
        return 'yield_main_alive';
      }
      // Fallback: the download-only path. Stage ciphertext for the foreground to
      // decrypt on its next wake — unchanged from before background decrypt.
      var staged = 0;
      for (final it in items) {
        if (await yieldNow()) break;
        final msgId = (it['msg_id'] as String?)?.trim() ?? '';
        final ciphertextB64 = it['ciphertext_b64'] as String? ?? '';
        if (msgId.isEmpty || ciphertextB64.isEmpty) continue;
        if (await db.inboxHasSeen(msgId)) continue;
        await db.inboxQuarantineUpsert(
          attestedFromDeviceId: it['from_device_id'] as String?,
          msgId: msgId,
          senderDeviceId: null,
          ciphertextB64: ciphertextB64,
          nowMs: DateTime.now().millisecondsSinceEpoch,
        );
        staged++;
      }
      DiagLog.event('push', 'bg_fetch_staged', {
        'staged': staged,
        'fetched': items.length,
        'from_seq': fromSeq,
      });
      // Н-12: сложили, а приложение не открыто — разобрать некому, пока не
      // придёт новый пуш (дедуп реле тех же конвертов не повторит). Заказать
      // повторный проход: конверты не подтверждены, реле отдаст их снова.
      // Частоту держит ограничитель заказов (не чаще раза в минуту).
      if (staged > 0 && !await mainIsolateIsAlive(prefs)) {
        await BackgroundWorker.scheduleStandDownRetry(
          prefs: prefs,
          delay: const Duration(seconds: 8),
        );
      }
      return 'staged_$staged';
    } finally {
      client.close();
      await db.close();
    }
  }
}

/// Флаг остановки фонового прохода (вышло время прохода).
class _PassStop {
  bool stopped = false;
  /// Начало прохода — от него считается бюджет (Э1: хватит ли на отчёты).
  final int startedAtMs = DateTime.now().millisecondsSinceEpoch;
}
