// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:secretly_app/ratchet/double_ratchet_v3.dart';
import 'package:secretly_app/ratchet/session_manager_v3.dart';
import 'package:secretly_app/ratchet/wire_v3.dart';
import 'package:secretly_app/security/device_keys.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/transport/keys_client.dart';

// helpers copied from session_manager_concurrent_decrypt_test.dart
// MESSAGE-LOSS REGRESSION (2026-07-08): a peer's inbound ratchet session row is
// read-modify-write. When two inbound messages from the SAME sender were
// processed concurrently (prod: the HTTP `/pending` drain and a realtime WS
// `Deliver` draining the same mailbox at once — one message acked over BOTH
// transports in the same second), both read the same base session state and the
// second persist clobbered the first's ratchet advance, leaving neighbouring
// messages of the burst permanently undecryptable. RatchetSessionManagerV3 now
// serialises all session ops per peer device. These tests fire a whole burst
// concurrently (and reordered) and assert zero loss.

const String aDev = 'A-device';
const String bDev = 'B-device';

RatchetSessionManagerV3 _manager(AppDb db) => RatchetSessionManagerV3(
      db: db,
      deviceKeys: DeviceKeys.create(),
      keysClient: KeysClient(baseUrl: Uri.parse('http://127.0.0.1:1')),
    );

Future<(DoubleRatchetStateV3, DoubleRatchetStateV3)> _matchedPair({
  required DoubleRatchetV3 dr,
  required int rkByte,
  required int spkBase,
  required int ephBase,
}) async {
  final x = X25519();
  final spk = await x.newKeyPairFromSeed(
    Uint8List.fromList(List<int>.generate(32, (i) => (spkBase + i) & 0xff)),
  );
  final spkPub = await spk.extractPublicKey();
  final eph = await x.newKeyPairFromSeed(
    Uint8List.fromList(List<int>.generate(32, (i) => (ephBase + i) & 0xff)),
  );
  final ephPub = await eph.extractPublicKey();
  final rk = Uint8List.fromList(List<int>.filled(32, rkByte));

  final init = await dr.initInitiator(
    peerDeviceId: bDev,
    rootKey: rk,
    handshakeEphKeyPair: eph,
    recipientSignedPrekeyPub: Uint8List.fromList(spkPub.bytes),
  );
  final resp = await dr.initResponder(
    peerDeviceId: aDev,
    rootKey: rk,
    recipientSignedPrekeyKeyPair: spk,
    initiatorDhPub: Uint8List.fromList(ephPub.bytes),
  );
  return (init, resp);
}

Future<void> _seedPrimary(AppDb db, DoubleRatchetStateV3 s) async {
  await db.sessionV3Upsert(
    peerDeviceId: s.peerDeviceId,
    rootKeyB64: base64Encode(s.rootKey),
    dhSelfSeedB64: base64Encode(s.dhSelfSeed),
    dhSelfPubB64: base64Encode(s.dhSelfPub),
    dhRemotePubB64:
        s.dhRemotePub == null ? null : base64Encode(s.dhRemotePub!),
    sendChainKeyB64:
        s.sendChainKey == null ? null : base64Encode(s.sendChainKey!),
    recvChainKeyB64:
        s.recvChainKey == null ? null : base64Encode(s.recvChainKey!),
    ns: s.ns,
    nr: s.nr,
    pn: s.pn,
  );
}

Future<String> _decrypt(RatchetSessionManagerV3 mgr, Uint8List wire) async {
  final pb = await mgr.decryptFromWire(
    selfProfileId: 'B-profile',
    selfDeviceId: bDev,
    wireBytes: wire,
  );
  return utf8.decode(pb);
}


int _n(Uint8List wire) =>
    ((RatchetWireV3.tryDecode(wire)!.header['n']) as num).toInt();

/// Э0 п. 1 (28.11.2026, docs/TZ_DELIVERED_WHEN_CLOSED_2026-11-28.md, Н-1/Н-2).
///
/// Шифрование читает сессию, ждёт и пишет строку целиком. Второй писатель
/// между чтением и записью (фоновый разбор, изолят, оттаявший после заморозки
/// процесса) — это повтор номера ключа сообщения. Тест изображает его
/// крючком перед записью: другой экземпляр менеджера на той же базе шифрует
/// своё сообщение.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({List<Uint8List> wires, AppDb dbA, AppDb dbB})> race({
    required bool cas,
  }) async {
    final dbA = await AppDb.openForTesting(path: '${_tmp.path}/a_${cas}_${_seq++}.db');
    final dbB = await AppDb.openForTesting(path: '${_tmp.path}/b_${cas}_${_seq++}.db');
    final dr = DoubleRatchetV3();
    final (init, resp) =
        await _matchedPair(dr: dr, rkByte: 21, spkBase: 5, ephBase: 130);
    await _seedPrimary(dbA, init);
    await _seedPrimary(dbB, resp);
    final mgrA = _manager(dbA);
    final other = _manager(dbA); // «другой изолят» на той же базе
    final wires = <Uint8List>[];
    RatchetSessionManagerV3.casPersistEnabled = cas;
    var fired = false;
    RatchetSessionManagerV3.debugBeforeEncryptPersist = (dev) async {
      if (fired) return;
      fired = true;
      wires.add(await other.encryptToPeer(
        selfDeviceId: aDev,
        peerProfileId: 'B-profile',
        peerDeviceId: bDev,
        plaintext: Uint8List.fromList(utf8.encode('from-other')),
      ));
    };
    try {
      wires.add(await mgrA.encryptToPeer(
        selfDeviceId: aDev,
        peerProfileId: 'B-profile',
        peerDeviceId: bDev,
        plaintext: Uint8List.fromList(utf8.encode('from-main')),
      ));
    } finally {
      RatchetSessionManagerV3.debugBeforeEncryptPersist = null;
      RatchetSessionManagerV3.casPersistEnabled = false;
    }
    return (wires: wires, dbA: dbA, dbB: dbB);
  }

  setUpAll(() async {
    _tmp = await Directory.systemTemp.createTemp('ratchet_cas');
  });
  tearDownAll(() async {
    await _tmp.delete(recursive: true);
  });

  test('без атомарной записи второй писатель даёт повтор номера (как было)', () async {
    final r = await race(cas: false);
    try {
      expect(r.wires.length, 2);
      expect(_n(r.wires[0]), _n(r.wires[1]),
          reason: 'это и есть дыра: два разных сообщения под одним номером');
    } finally {
      await r.dbA.close();
      await r.dbB.close();
    }
  });

  test('🔴 с атомарной записью — перешифровка: разные номера, оба читаются', () async {
    final r = await race(cas: true);
    try {
      expect(r.wires.length, 2);
      expect(_n(r.wires[0]), isNot(_n(r.wires[1])));
      final mgrB = _manager(r.dbB);
      final got = <String>[
        for (final w in r.wires) await _decrypt(mgrB, w),
      ];
      expect(got, ['from-other', 'from-main']);
      final row = await r.dbA.sessionV3Get(bDev);
      expect((row!['ns'] as num).toInt(), 2, reason: 'оба шага сохранены');
    } finally {
      await r.dbA.close();
      await r.dbB.close();
    }
  });

  test('конфликт без конца — отправка падает, а не пишет поверх', () async {
    final dbA = await AppDb.openForTesting(path: '${_tmp.path}/loop.db');
    try {
      final dr = DoubleRatchetV3();
      final (init, _) =
          await _matchedPair(dr: dr, rkByte: 33, spkBase: 9, ephBase: 40);
      await _seedPrimary(dbA, init);
      final mgrA = _manager(dbA);
      RatchetSessionManagerV3.casPersistEnabled = true;
      var bumps = 0;
      RatchetSessionManagerV3.debugBeforeEncryptPersist = (dev) async {
        bumps++;
        final row = (await dbA.sessionV3Get(bDev))!;
        await dbA.sessionV3Upsert(
          peerDeviceId: bDev,
          rootKeyB64: row['root_key_b64'] as String,
          dhSelfSeedB64: row['dh_self_seed_b64'] as String,
          dhSelfPubB64: row['dh_self_pub_b64'] as String,
          dhRemotePubB64: row['dh_remote_pub_b64'] as String?,
          sendChainKeyB64: row['send_chain_key_b64'] as String?,
          recvChainKeyB64: row['recv_chain_key_b64'] as String?,
          ns: (row['ns'] as num).toInt() + 100,
          nr: (row['nr'] as num).toInt(),
          pn: (row['pn'] as num).toInt(),
        );
      };
      await expectLater(
        mgrA.encryptToPeer(
          selfDeviceId: aDev,
          peerProfileId: 'B-profile',
          peerDeviceId: bDev,
          plaintext: Uint8List.fromList(utf8.encode('x')),
        ),
        throwsA(isA<SessionCasConflictException>()),
      );
      expect(bumps, RatchetSessionManagerV3.casMaxAttempts);
    } finally {
      RatchetSessionManagerV3.debugBeforeEncryptPersist = null;
      RatchetSessionManagerV3.casPersistEnabled = false;
      await dbA.close();
    }
  });
}

late Directory _tmp;
var _seq = 0;
