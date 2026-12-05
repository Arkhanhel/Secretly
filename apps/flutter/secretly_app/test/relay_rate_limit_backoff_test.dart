// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:secretly_app/security/device_keys.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/transport/relay_client.dart';

/// 🔴 ОТСТУПЛЕНИЕ ПРИ «СЛИШКОМ МНОГО ЗАПРОСОВ».
///
/// ЗАМЕР 14.08 (8 минут поля, звонки владельца): **413 запросов выборки и 438
/// ответов 429**. Ящик был закрыт больше половины времени, принятый звонок не
/// собирался — `offer` и `ice` не могли доехать, `call_ended reason=timeout`.
///
/// Корень не в лимите реле, а в том, что клиент его НЕ ЗАМЕЧАЛ: на 429 он делал
/// `return` без паузы, и следующий запрос уходил через 0,4 секунды. Бакет не
/// успевал восстановиться никогда — приложение держало себя в блокировке само.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // 🔴 Ступень отступления укорочена НА ВРЕМЯ ТЕСТА. С настоящей секундой этот
  // файл держал прогон и сдвигал тайминг соседних тестов — один из них уже упал
  // так, проходя при этом в одиночку.
  setUp(() => RelayClient.rateLimitBackoffStartMsForTest = 120);
  tearDown(() => RelayClient.rateLimitBackoffStartMsForTest = 1000);

  Future<RelayClient> build({
    required AppDb db,
    required http.Client httpClient,
    required SimpleKeyPair identityKeyPair,
  }) async => RelayClient(
    db: db,
    deviceId: 'self-device',
    selfProfileId: 'self-profile',
    deviceKeys: DeviceKeys.create(),
    wsUrl: Uri.parse('ws://example.test/ws'),
    httpBaseUrl: Uri.parse('https://example.test'),
    httpClient: httpClient,
    identityKeyPairOverride: identityKeyPair,
    onDelivered: ({required msgId, required ciphertextB64}) async => true,
    loadNextSeq: () async => 1,
    saveNextSeq: (_) async {},
  );

  test('🔴 после 429 следующая выборка НЕ идёт в сеть', () async {
    final db = await AppDb.openForTesting();
    final kp = await Ed25519().newKeyPair();
    var requests = 0;
    final client = MockClient((request) async {
      requests += 1;
      return http.Response('rate_limited', 429);
    });
    final relay = await build(db: db, httpClient: client, identityKeyPair: kp);

    await relay.pumpInbox(force: true);
    expect(requests, 1, reason: 'первый запрос обязан уйти');

    // Раньше здесь уходил второй запрос — и так по разу в 0,4 секунды, пока
    // человек ждал звонка.
    await relay.pumpInbox(force: true);
    await relay.pumpInbox(force: true);
    expect(
      requests,
      1,
      reason: 'пока держится отступление, в сеть не ходим ни разу',
    );
  });

  test('🔴 успешный ответ снимает отступление — молчать вечно нельзя', () async {
    final db = await AppDb.openForTesting();
    final kp = await Ed25519().newKeyPair();
    var requests = 0;
    var refuse = true;
    final client = MockClient((request) async {
      requests += 1;
      if (refuse) return http.Response('rate_limited', 429);
      return http.Response('{"items":[]}', 200);
    });
    final relay = await build(db: db, httpClient: client, identityKeyPair: kp);

    await relay.pumpInbox(force: true);
    expect(requests, 1);

    // Ждём дольше первой ступени и отвечаем успехом.
    refuse = false;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await relay.pumpInbox(force: true);
    expect(requests, 2, reason: 'после паузы запрос обязан уйти');

    // Успех обнулил отступление: следующая выборка идёт сразу.
    await relay.pumpInbox(force: true);
    expect(
      requests,
      3,
      reason: 'лимит — состояние сервера, держаться за него дольше нужного '
          'значит терять доставку',
    );
  });

  test('🔴 ПАЧКА отказов не разгоняет паузу до потолка', () async {
    // ЗАМЕР ПОЛЯ 15.08 во время звонка: пауза выросла 1→2→4→8→16→30 секунд за
    // 160 МИЛЛИСЕКУНД, потому что удваивалась на каждый отказ из пачки.
    // Полминуты молчания посреди разговора убивают звонок вернее, чем
    // исходное долбление сервера.
    final db = await AppDb.openForTesting();
    final kp = await Ed25519().newKeyPair();
    var requests = 0;
    final client = MockClient((request) async {
      requests += 1;
      return http.Response('rate_limited', 429);
    });
    final relay = await build(db: db, httpClient: client, identityKeyPair: kp);

    // Пачка одновременных выборок — так и ведёт себя звонок.
    await Future.wait([
      relay.pumpInbox(force: true),
      relay.pumpInbox(force: true),
      relay.pumpInbox(force: true),
      relay.pumpInbox(force: true),
    ]);

    // Ждём чуть дольше ОДНОЙ ступени. Если пачка разогнала паузу — запрос не
    // уйдёт, и это тот самый отказ доставки посреди звонка.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final before = requests;
    await relay.pumpInbox(force: true);
    expect(
      requests,
      before + 1,
      reason: 'после ОДНОЙ ступени связь обязана вернуться, а не молчать 30 с',
    );
  });

  // Аудит 27.11.2026, п. 33: 429 на /v1/send засчитывал попытку — шесть
  // отказов, и сообщение «не отправлено». Теперь отказ лимита не попытка:
  // пачка останавливается, строки ждут конца паузы и уходят сами.
  test('🔴 429 при отправке: попытка не в счёт, пачка стоит, потом уходит',
      () async {
    final db = await AppDb.openForTesting();
    final kp = await Ed25519().newKeyPair();
    var sends = 0;
    var refuse = true;
    final client = MockClient((request) async {
      if (request.url.path != '/v1/send') {
        return http.Response('{"items":[]}', 200);
      }
      sends += 1;
      if (refuse) return http.Response('rate_limited', 429);
      return http.Response('{}', 200);
    });
    final relay = await build(db: db, httpClient: client, identityKeyPair: kp);
    final now = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0; i < 3; i++) {
      await db.outboxUpsert(
        msgId: 'm$i',
        toDeviceId: 'peer-device',
        ciphertextB64: 'Y2lwaGVy',
        ttlSeconds: 3600,
        state: 'pending',
        attemptCount: 0,
        nextRetryAtMs: now - 1,
        createdAtMs: now + i,
      );
    }

    await relay.pumpOutbox();
    expect(sends, 1, reason: 'после 429 остальные строки в сеть не идут');
    final counts = await db.outboxStateCounts();
    expect(counts['failed'] ?? 0, 0);
    expect(await db.outboxCountByState('sent'), 0);

    // Пауза кончается — будильник сам запускает насос.
    refuse = false;
    for (var i = 0; i < 40 && await db.outboxCountByState('sent') < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(await db.outboxCountByState('sent'), 3);
    expect(sends, 4);
    await relay.close();
  });

  // Аудит 27.11.2026, п. 34: пауза проверялась один раз до цикла, и после 429
  // на первом подтверждении уходили остальные — до 500 запросов в закрытую
  // дверь, продлевая блокировку ящика и сигналов звонка.
  test('🔴 429 на первом ACK — остальные ACK ждут, в очереди целы', () async {
    final db = await AppDb.openForTesting();
    final kp = await Ed25519().newKeyPair();
    var acks = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/v1/ack') {
        acks += 1;
        return http.Response('rate_limited', 429);
      }
      return http.Response('{"items":[]}', 200);
    });
    final relay = await build(db: db, httpClient: client, identityKeyPair: kp);
    final now = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0; i < 5; i++) {
      await db.pendingAckUpsert(msgId: 'a$i', seq: i + 1, nowMs: now);
    }

    await relay.pumpInbox(force: true);
    for (var i = 0; i < 20 && acks == 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(acks, 1, reason: 'после 429 подтверждения в сеть не идут');
    expect((await db.pendingAckList()).length, 5);
    await relay.close();
  });

  // ТЗ остатка аудита, Т1.5 (остаток): два принудительных насоса разом —
  // один запрос /v1/pending, а не два с одного места.
  test('принудительный насос: второй присоединяется к идущему', () async {
    final db = await AppDb.openForTesting();
    final kp = await Ed25519().newKeyPair();
    var pendingFetches = 0;
    final client = MockClient((request) async {
      if (request.url.path.startsWith('/v1/pending/')) pendingFetches++;
      return http.Response('{"items":[]}', 200);
    });
    final relay = await build(db: db, httpClient: client, identityKeyPair: kp);
    relay.forceInboxSingleFlight = true;
    await Future.wait([
      relay.pumpInbox(force: true),
      relay.pumpInbox(force: true),
    ]);
    expect(pendingFetches, 1);
    // Без доли — как раньше: каждый свой.
    relay.forceInboxSingleFlight = false;
    pendingFetches = 0;
    await Future.wait([
      relay.pumpInbox(force: true),
      relay.pumpInbox(force: true),
    ]);
    expect(pendingFetches, 2);
    await relay.close();
  });
}
