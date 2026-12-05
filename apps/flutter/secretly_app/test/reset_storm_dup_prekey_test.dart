// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/crypto/dart_crypto_provider.dart';
import 'package:secretly_app/models/e2e_payload_v1.dart';
import 'package:secretly_app/ratchet/session_manager_v3.dart';
import 'package:secretly_app/security/device_keys.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/transport/keys_client.dart';

/// 🔴 Р-9 (29.11.2026, стенд ТЗ `docs/TZ_SESSION_RESET_STORM_2026-11-29.md`):
/// причина жалобы «уведомление есть, в чате пусто, одна галочка».
///
/// iPhone А спал. Собеседник Б за это время дважды сбросил сессию (К1, К2) —
/// оба рукопожатия расширение уведомлений сложило на диск. При открытии
/// приложение А разбирает их ДВАЖДЫ: сначала переигровкой карантина (импорт
/// из расширения), потом обычным разбором ящика — переигровка не ставит
/// `inbox_seen`, а relay письма ещё держит. На втором проходе рукопожатие К1
/// уже в архиве, ключ его сообщения истрачен, архивная ветка отказывает — и
/// провод проваливается в «первое знакомство»: X3DH заново, сессия А
/// откатывается к состоянию рукопожатия. Дальше то же с К2. А пишет по
/// откатанной сессии, Б это прочитать не может.
///
/// Исправлено 29.11.2026 без доли: И-1 — переигровка карантина ставит
/// `inbox_seen`; И-2 — повтор архивного рукопожатия отвергается
/// ([SpentHandshakeReplayException]), а не строит сессию заново.
class _Keys extends KeysClient {
  _Keys(this._devices) : super(baseUrl: Uri.parse('https://example.com'));

  final List<Map<String, Object?>> _devices;

  @override
  Future<List<Map<String, Object?>>> fetchBundle(
    String profileId, {
    String? requesterDeviceId,
    int? tsMs,
    String? nonceB64,
    String? signatureB64,
  }) async =>
      _devices;
}

Map<String, Object?> _deviceMap(String deviceId, DeviceKeyBundleV1 b) =>
    <String, Object?>{
      'device_id': deviceId,
      'identity_key_pub_b64': b.identityKeyPubB64,
      'signed_prekey_pub_b64': b.signedPrekeyPubB64,
      'signed_prekey_sig_b64': b.signedPrekeySigB64,
      'one_time_prekey': null,
    };

const _aProfile = 'AAAA-AAAA-AAAA-A-AAAAAAA';
const _aDevice = 'a-device-0001';
const _bProfile = 'BBBB-BBBB-BBBB-B-BBBBBBB';
const _bDevice = 'b-device-0001';

class _World {
  _World(this.a, this.aDb, this.b, this.bDb, this.aKeys);
  final RatchetSessionManagerV3 a;
  final AppDb aDb;
  final RatchetSessionManagerV3 b;
  final AppDb bDb;
  final KeysClient aKeys;
  var _clock = 1795000000000;

  Uint8List _payload(String device, String text) => Uint8List.fromList(
        E2ePayloadV1(
          senderDeviceId: device,
          createdAtMs: _clock += 1000,
          events: text.isEmpty
              ? const <E2eEventV1>[]
              : [MsgEventV1(eventId: 'ev-$text', text: text)],
        ).encode(),
      );

  Future<Uint8List> aSend(String text) => a.encryptToPeer(
        selfDeviceId: _aDevice,
        peerProfileId: _bProfile,
        peerDeviceId: _bDevice,
        plaintext: _payload(_aDevice, text),
      );

  Future<Uint8List> bSend(String text, {bool reset = false}) async {
    if (reset) await b.resetSessionForPeer(_aDevice);
    return b.encryptToPeer(
      selfDeviceId: _bDevice,
      peerProfileId: _aProfile,
      peerDeviceId: _aDevice,
      plaintext: _payload(_bDevice, text),
      forceSpkOnly: reset,
    );
  }

  Future<bool> aReads(Uint8List wire) => _reads(a, _aProfile, _aDevice, wire);
  Future<bool> bReads(Uint8List wire) => _reads(b, _bProfile, _bDevice, wire);

  static Future<bool> _reads(
    RatchetSessionManagerV3 m,
    String profile,
    String device,
    Uint8List wire,
  ) async {
    try {
      await m.decryptFromWire(
        selfProfileId: profile,
        selfDeviceId: device,
        wireBytes: wire,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> close() async {
    await aDb.close();
    await bDb.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorageChannel =
      MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  const pathProviderChannel =
      MethodChannel('plugins.flutter.io/path_provider');
  final secureStorageState = <String, String>{};
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('secretly-dup-prekey-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (_) async => tempDir.path);
  });

  tearDownAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
    try {
      await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  setUp(() {
    secureStorageState.clear();
    kPrekeyUntilConfirmedSend = true; // как на проде: доля 100
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (call) async {
      final args = Map<Object?, Object?>.from(
        call.arguments as Map<Object?, Object?>? ?? const {},
      );
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return key == null ? null : secureStorageState[key];
        case 'write':
          if (key != null) {
            secureStorageState[key] = (args['value'] as String?) ?? '';
          }
          return null;
        case 'delete':
          if (key != null) secureStorageState.remove(key);
          return null;
        case 'readAll':
          return Map<String, String>.from(secureStorageState);
        case 'deleteAll':
          secureStorageState.clear();
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    kPrekeyUntilConfirmedSend = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  Future<_World> world() async {
    final aDb = await AppDb.openForTesting();
    final bDb = await AppDb.openForTesting();
    final keys = DeviceKeys.create();
    final aBundle = await keys.createOrLoadAndAllocateOtk(
      profileId: _aProfile,
      deviceId: _aDevice,
      allocateOneTimePrekeys: 2,
    );
    final bBundle = await keys.createOrLoadAndAllocateOtk(
      profileId: _bProfile,
      deviceId: _bDevice,
      allocateOneTimePrekeys: 2,
    );
    final aKeys = _Keys([_deviceMap(_bDevice, bBundle)]);
    final a = RatchetSessionManagerV3(
      db: aDb,
      deviceKeys: DeviceKeys.create(),
      keysClient: aKeys,
    );
    final b = RatchetSessionManagerV3(
      db: bDb,
      deviceKeys: DeviceKeys.create(),
      keysClient: _Keys([_deviceMap(_aDevice, aBundle)]),
    );
    final w = _World(a, aDb, b, bDb, aKeys);
    // Давняя переписка: общая подтверждённая сессия.
    expect(await w.bReads(await w.aSend('привет')), isTrue);
    expect(await w.aReads(await w.bSend('ответ')), isTrue);
    return w;
  }

  /// Письма Б, пока А спал: сброс, сообщение и (если [twoResets]) ещё сброс.
  Future<List<Uint8List>> mailbox(_World w, {required bool twoResets}) async => [
        await w.bSend('', reset: true),
        await w.bSend('c1'),
        if (twoResets) await w.bSend('', reset: true),
      ];

  test('слой шифрования: один сброс в ящике — повторный разбор отвергается, '
      'сообщения А читаются', () async {
    final w = await world();
    addTearDown(w.close);
    final toA = await mailbox(w, twoResets: false);
    for (final wire in toA) {
      expect(await w.aReads(wire), isTrue);
    }
    expect(await w.bReads(await w.aSend('')), isTrue, reason: 'подтверждение');
    var accepted = 0;
    for (final wire in toA) {
      if (await w.aReads(wire)) accepted++;
    }
    expect(accepted, 0, reason: 'повтор живого рукопожатия — отказ, как и надо');
    expect(await w.bReads(await w.aSend('x1')), isTrue);
    expect(await w.bReads(await w.aSend('x2')), isTrue);
  });

  test('🔴 Р-9 / И-2, слой шифрования: два сброса в ящике — повторный разбор '
      'отвергается, сессия А цела, Б читает x1 и x2', () async {
    final w = await world();
    addTearDown(w.close);
    final toA = await mailbox(w, twoResets: true);
    for (final wire in toA) {
      expect(await w.aReads(wire), isTrue);
    }
    expect(await w.bReads(await w.aSend('')), isTrue, reason: 'подтверждение');
    final rootBefore = (await w.aDb.sessionV3Get(_bDevice))?['root_key_b64'];
    var accepted = 0, spent = 0;
    for (final wire in toA) {
      try {
        await w.a.decryptFromWire(
          selfProfileId: _aProfile,
          selfDeviceId: _aDevice,
          wireBytes: wire,
        );
        accepted++;
      } on SpentHandshakeReplayException {
        spent++;
      } catch (_) {}
    }
    expect(accepted, 0, reason: 'эти провода уже разобраны');
    // К1 и c1 (c1 несёт повтор рукопожатия К1 — «до подтверждения») — в
    // архиве: отказ «истраченное рукопожатие». К2 — живая сессия: её повтор
    // отвергает обычная ветка, как и раньше.
    expect(spent, 2, reason: 'К1 и c1');
    expect(
      (await w.aDb.sessionV3Get(_bDevice))?['root_key_b64'],
      rootBefore,
      reason: 'живая сессия не откатилась',
    );
    expect(await w.bReads(await w.aSend('x1')), isTrue);
    expect(await w.bReads(await w.aSend('x2')), isTrue);
  });

  test('И-2, приложение: повтор истраченного рукопожатия подтверждается '
      'и пропускается — без карантина', () async {
    final w = await world();
    addTearDown(w.close);
    final ctl = AppController()
      ..seedRoomRuntimeForTesting(
        db: w.aDb,
        profileId: _aProfile,
        deviceId: _aDevice,
        crypto: DartCryptoProvider(
          Uint8List.fromList(List<int>.generate(32, (i) => i)),
        ),
        ratchetV3: w.a,
      )
      ..seedKeysRuntimeForTesting(keys: w.aKeys);
    final toA = await mailbox(w, twoResets: true);
    for (var i = 0; i < toA.length; i++) {
      expect(
        await ctl.handleDeliveredForTesting(
          msgId: 'first-$i',
          ciphertextB64: base64Encode(toA[i]),
        ),
        isTrue,
      );
    }
    // Тот же К1 под другим msg_id (как повтор с relay после потерянного
    // подтверждения): обработчик отвечает «готово», карантин пуст.
    expect(
      await ctl.handleDeliveredForTesting(
        msgId: 'again-0',
        ciphertextB64: base64Encode(toA[0]),
      ),
      isTrue,
    );
    expect(await w.aDb.inboxQuarantineCountAll(), 0);
    expect(await w.bReads(await w.aSend('x1')), isTrue);
  });

  test('🔴 Р-9 / И-1, приложение: переигровка карантина ставит inbox_seen — '
      'обычный разбор тех же писем не трогает сессию, Б читает x1 и x2',
      () async {
    final w = await world();
    addTearDown(w.close);
    final ctl = AppController()
      ..seedRoomRuntimeForTesting(
        db: w.aDb,
        profileId: _aProfile,
        deviceId: _aDevice,
        crypto: DartCryptoProvider(
          Uint8List.fromList(List<int>.generate(32, (i) => i)),
        ),
        ratchetV3: w.a,
      )
      ..seedKeysRuntimeForTesting(keys: w.aKeys);

    final toA = await mailbox(w, twoResets: true);
    final ids = ['k1', 'c1', 'k2'];
    // Расширение уведомлений сложило письма; приложение кладёт их в карантин
    // (`_importStagedNseInbox`) — по порядку, как они лежали в ящике.
    for (var i = 0; i < toA.length; i++) {
      await w.aDb.inboxQuarantineUpsert(
        attestedFromDeviceId: _bDevice,
        msgId: ids[i],
        senderDeviceId: null,
        ciphertextB64: base64Encode(toA[i]),
        nowMs: 1795000000000 + i,
      );
    }
    // 1) При открытии — переигровка карантина: письма разобраны.
    await ctl.replayAllQuarantineForTesting();
    expect(await w.aDb.inboxQuarantineCountAll(), 0, reason: 'всё применено');
    for (final id in ids) {
      expect(await w.aDb.inboxHasSeen(id), isTrue, reason: id);
    }
    expect(await w.bReads(await w.aSend('')), isTrue, reason: 'подтверждение');

    // 2) Relay письма ещё держит и отдаёт снова. Обычный разбор теперь их
    //    пропускает по `inbox_seen` (relay_client.dart, seen_skip). Даже если
    //    повтор дойдёт до обработчика другим путём, И-2 не даст откатить
    //    сессию: обработчик подтверждает и пропускает.
    final rootBefore = (await w.aDb.sessionV3Get(_bDevice))?['root_key_b64'];
    for (var i = 0; i < toA.length; i++) {
      await ctl.handleDeliveredForTesting(
        msgId: ids[i],
        ciphertextB64: base64Encode(toA[i]),
      );
    }
    expect(
      (await w.aDb.sessionV3Get(_bDevice))?['root_key_b64'],
      rootBefore,
      reason: 'живая сессия не откатилась',
    );

    // 3) А пишет два сообщения — Б их читает.
    expect(await w.bReads(await w.aSend('x1')), isTrue);
    expect(await w.bReads(await w.aSend('x2')), isTrue);
  });
}
