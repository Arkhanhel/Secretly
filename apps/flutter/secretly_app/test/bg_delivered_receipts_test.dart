// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/app/client3_flags.dart';
import 'package:secretly_app/crypto/dart_crypto_provider.dart';
import 'package:secretly_app/messages/message_delivery_state.dart';
import 'package:secretly_app/models/e2e_payload_v1.dart';
import 'package:secretly_app/ratchet/double_ratchet_v3.dart';
import 'package:secretly_app/ratchet/session_manager_v3.dart';
import 'package:secretly_app/security/device_keys.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/transport/keys_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Э1 (28.11.2026, docs/TZ_DELIVERED_WHEN_CLOSED_2026-11-28.md): «доставлено»
/// из фонового разбора Android — что шифруется, что ждёт приложения.
const String aDev = 'A-device'; // отправитель сообщений (получит отчёт)
const String bDev = 'B-device'; // этот телефон, приложение выгружено

final Directory _tmp = Directory.systemTemp.createTempSync('bg_receipts_');
var _seq = 0;

RatchetSessionManagerV3 _manager(AppDb db) => RatchetSessionManagerV3(
  db: db,
  deviceKeys: DeviceKeys.create(),
  keysClient: KeysClient(baseUrl: Uri.parse('http://127.0.0.1:1')),
);

Future<(DoubleRatchetStateV3, DoubleRatchetStateV3)> _matchedPair(
  DoubleRatchetV3 dr,
) async {
  final x = X25519();
  final spk = await x.newKeyPairFromSeed(
    Uint8List.fromList(List<int>.generate(32, (i) => (7 + i) & 0xff)),
  );
  final eph = await x.newKeyPairFromSeed(
    Uint8List.fromList(List<int>.generate(32, (i) => (140 + i) & 0xff)),
  );
  final rk = Uint8List.fromList(List<int>.filled(32, 33));
  final init = await dr.initInitiator(
    peerDeviceId: bDev,
    rootKey: rk,
    handshakeEphKeyPair: eph,
    recipientSignedPrekeyPub: Uint8List.fromList(
      (await spk.extractPublicKey()).bytes,
    ),
  );
  final resp = await dr.initResponder(
    peerDeviceId: aDev,
    rootKey: rk,
    recipientSignedPrekeyKeyPair: spk,
    initiatorDhPub: Uint8List.fromList((await eph.extractPublicKey()).bytes),
  );
  return (init, resp);
}

Future<void> _seed(AppDb db, DoubleRatchetStateV3 s) => db.sessionV3Upsert(
  peerDeviceId: s.peerDeviceId,
  rootKeyB64: base64Encode(s.rootKey),
  dhSelfSeedB64: base64Encode(s.dhSelfSeed),
  dhSelfPubB64: base64Encode(s.dhSelfPub),
  dhRemotePubB64: s.dhRemotePub == null ? null : base64Encode(s.dhRemotePub!),
  sendChainKeyB64:
      s.sendChainKey == null ? null : base64Encode(s.sendChainKey!),
  recvChainKeyB64:
      s.recvChainKey == null ? null : base64Encode(s.recvChainKey!),
  ns: s.ns,
  nr: s.nr,
  pn: s.pn,
);

Future<void> _pending(
  AppDb db, {
  required String dev,
  required String profile,
  required String event,
  required String convo,
  String status = MessageReceiptState.delivered,
}) => db.pendingReceiptUpsert(
  peerDeviceId: dev,
  peerProfileId: profile,
  payloadEventId: event,
  convoId: convo,
  status: status,
  createdAtMs: 1000,
  updatedAtMs: DateTime.now().millisecondsSinceEpoch,
  allowNack: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDb dbA;
  late AppDb dbB;

  Future<AppController> bg() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final keys = KeysClient(baseUrl: Uri.parse('http://127.0.0.1:1'));
    final c = AppController();
    await c.bootstrapForBackgroundInbound(
      db: dbB,
      crypto: DartCryptoProvider(Uint8List(32)),
      ratchetV3: _manager(dbB),
      keys: keys,
      prefs: prefs,
      profileId: 'B-profile',
      deviceId: bDev,
      initNotifications: false,
    );
    return c;
  }

  setUp(() async {
    dbA = await AppDb.openForTesting(path: '${_tmp.path}/a_${_seq++}.db');
    dbB = await AppDb.openForTesting(path: '${_tmp.path}/b_${_seq++}.db');
    final (init, resp) = await _matchedPair(DoubleRatchetV3());
    await _seed(dbA, init);
    await _seed(dbB, resp);
    RatchetSessionManagerV3.casPersistEnabled = true;
  });

  tearDown(() async {
    RatchetSessionManagerV3.casPersistEnabled = false;
    await dbA.close();
    await dbB.close();
  });

  test('пачка «доставлено» — один конверт, отправитель его читает', () async {
    for (final e in ['m1', 'm2', 'm3']) {
      await _pending(dbB, dev: aDev, profile: 'A-profile', event: e, convo: 'A-profile');
    }
    final c = await bg();
    final queued = await c.queueDeliveredReceiptsFromBackground(
      shouldStop: () async => false,
    );
    expect(queued, hasLength(1));
    expect(queued.single.toDeviceId, aDev);
    expect(queued.single.records.map((r) => r.payloadEventId), ['m1', 'm2', 'm3']);
    expect(await dbB.pendingReceiptList(limit: 50), isEmpty,
        reason: 'строки ушли в исходящие одной транзакцией');
    final due = await dbB.rawQueryOutboxDueForBackground(
      nowMs: DateTime.now().millisecondsSinceEpoch + 1,
      limit: 10,
    );
    expect(due.map((r) => r['msg_id']), [queued.single.msgId],
        reason: 'не отправит фон — отправит приложение');

    final plain = await _manager(dbA).decryptFromWire(
      selfProfileId: 'A-profile',
      selfDeviceId: aDev,
      wireBytes: base64Decode(queued.single.ciphertextB64),
    );
    final payload = E2ePayloadV1.decode(plain);
    expect(payload.senderDeviceId, bDev);
    final receipts = payload.events.whereType<ReceiptEventV1>().toList();
    expect(receipts.map((r) => r.refEventId), ['m1', 'm2', 'm3']);
    expect(receipts.every((r) => r.status == MessageReceiptState.delivered), isTrue);
    expect(receipts.every((r) => r.refKind == null), isTrue);
  });

  test('NACK, комнаты, нет сессии, нет профиля — ждут приложения', () async {
    await _pending(dbB, dev: aDev, profile: 'A-profile', event: 'nack1',
        convo: 'A-profile', status: MessageReceiptState.nackUndecryptable);
    await _pending(dbB, dev: aDev, profile: 'A-profile', event: 'room1',
        convo: 'group:R1');
    await _pending(dbB, dev: 'C-device', profile: 'C-profile', event: 'nosess',
        convo: 'C-profile');
    await _pending(dbB, dev: 'D-device', profile: '', event: 'noprof',
        convo: 'dev:D-device');
    final c = await bg();
    final queued = await c.queueDeliveredReceiptsFromBackground(
      shouldStop: () async => false,
    );
    expect(queued, isEmpty);
    final left = (await dbB.pendingReceiptList(limit: 50))
        .map((r) => r.payloadEventId)
        .toSet();
    expect(left, {'nack1', 'room1', 'nosess', 'noprof'});
    expect(await dbB.sessionV3Get('C-device'), isNull,
        reason: 'рукопожатие из фона не заводится');
  });

  test('без атомарной записи сессии — ничего не шифруется', () async {
    await _pending(dbB, dev: aDev, profile: 'A-profile', event: 'm1', convo: 'A-profile');
    RatchetSessionManagerV3.casPersistEnabled = false;
    final c = await bg();
    final before = await dbB.sessionV3Get(aDev);
    expect(
      await c.queueDeliveredReceiptsFromBackground(shouldStop: () async => false),
      isEmpty,
    );
    expect(await dbB.pendingReceiptList(limit: 50), hasLength(1));
    expect((await dbB.sessionV3Get(aDev))!['ns'], before!['ns']);
  });

  test('аренда потеряна / бюджет кончился — храповик не тронут', () async {
    await _pending(dbB, dev: aDev, profile: 'A-profile', event: 'm1', convo: 'A-profile');
    final c = await bg();
    final before = await dbB.sessionV3Get(aDev);
    expect(
      await c.queueDeliveredReceiptsFromBackground(shouldStop: () async => true),
      isEmpty,
    );
    expect(await dbB.pendingReceiptList(limit: 50), hasLength(1));
    expect((await dbB.sessionV3Get(aDev))!['ns'], before!['ns']);
  });

  test('основной изолят этим путём не шифрует', () async {
    await _pending(dbB, dev: aDev, profile: 'A-profile', event: 'm1', convo: 'A-profile');
    final c = AppController();
    expect(
      await c.queueDeliveredReceiptsFromBackground(shouldStop: () async => false),
      isEmpty,
    );
    expect(await dbB.pendingReceiptList(limit: 50), hasLength(1));
  });

  group('решение долей для фона', () {
    const now = 10 * 24 * 3600 * 1000;
    test('свежая запись читается', () {
      final g = Client3BackgroundGate.decode(
        Client3BackgroundGate.encode(ratchetCas: true, bgReceipts: true, nowMs: now),
        nowMs: now + 1000,
      );
      expect(g.bgReceiptsUsable, isTrue);
    });
    test('отчёты без атомарной записи — нельзя', () {
      final g = Client3BackgroundGate.decode(
        Client3BackgroundGate.encode(ratchetCas: false, bgReceipts: true, nowMs: now),
        nowMs: now,
      );
      expect(g.bgReceipts, isTrue);
      expect(g.bgReceiptsUsable, isFalse);
    });
    test('старше трёх суток, из будущего, мусор, пусто — выключено', () {
      final raw = Client3BackgroundGate.encode(
        ratchetCas: true, bgReceipts: true, nowMs: now,
      );
      for (final g in [
        Client3BackgroundGate.decode(raw, nowMs: now + Client3BackgroundGate.maxAgeMs + 1),
        Client3BackgroundGate.decode(raw, nowMs: now - 1),
        Client3BackgroundGate.decode('{oops', nowMs: now),
        Client3BackgroundGate.decode(null, nowMs: now),
      ]) {
        expect(g.ratchetCas || g.bgReceipts, isFalse);
      }
    });
  });

  group('проводка', () {
    final fetcher = File('lib/push/background_inbox_fetcher.dart').readAsStringSync();
    final decrypt = File('lib/push/background_decrypt.dart').readAsStringSync();
    final ctl = File('lib/app/app_controller.dart').readAsStringSync();

    test('отчёты из фона — Android (Э1) и iPhone (Э2), одна доля', () {
      expect(
        fetcher.contains(
          'sendReceipt: defaultTargetPlatform == TargetPlatform.android ||\n'
          '                defaultTargetPlatform == TargetPlatform.iOS\n'
          '            ? sendReceiptOne\n'
          '            : null,',
        ),
        isTrue,
      );
    });

    test('после разбора, под арендой, только при доле и атомарной записи', () {
      final i = decrypt.indexOf('final result = await BackgroundInboundProcessor.applyWires(');
      final j = decrypt.indexOf('await _sendDeliveredReceipts(');
      final k = decrypt.indexOf('await db.releaseDecryptLease(_leaseHolder);', j);
      expect(i > 0 && j > i && k > j, isTrue);
      expect(decrypt.contains('gate.bgReceiptsUsable'), isTrue);
      expect(decrypt.contains('if (gate.ratchetCas) RatchetSessionManagerV3.casPersistEnabled = true;'), isTrue);
    });

    test('решение для фона пишется только из подписанного конфига', () {
      expect('_applyClient3Flags(repo.client3Flags, resolved: true)'.allMatches(ctl).length, 2);
      final i = ctl.indexOf('void _applyClient3Flags(Client3Flags next, {bool resolved = false}) {');
      final body = ctl.substring(i, i + 400);
      expect(body.contains('if (resolved && !_backgroundInboundMode) {'), isTrue);
    });

    test('слив отчётов приложения в фоне по-прежнему выключен (Э0)', () {
      final i = ctl.indexOf('Future<int> _flushPendingReceiptsBestEffort()');
      expect(ctl.substring(i, i + 700).contains('if (_backgroundInboundMode) {'), isTrue);
    });
  });
}
