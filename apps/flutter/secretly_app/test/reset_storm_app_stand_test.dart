// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/crypto/dart_crypto_provider.dart';
import 'package:secretly_app/models/e2e_payload_v1.dart';
import 'package:secretly_app/ratchet/session_manager_v3.dart';
import 'package:secretly_app/security/device_keys.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/transport/keys_client.dart';

/// Стенд ТЗ `docs/TZ_SESSION_RESET_STORM_2026-11-29.md`, этап Э0, уровень
/// приложения. Получатель Б — настоящий `AppController` (приём, карантин,
/// переигровка), отправитель А — слой шифрования. Вопрос: при каком порядке
/// событий сообщение, которое Б забрал, не появляется в его чате.
class _FixedBundleKeysClient extends KeysClient {
  _FixedBundleKeysClient(this._devices)
      : super(baseUrl: Uri.parse('https://example.com'));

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
  _World(this.a, this.aDb, this.b, this.bDb, this.bCtl);
  final RatchetSessionManagerV3 a;
  final AppDb aDb;
  final RatchetSessionManagerV3 b;
  final AppDb bDb;
  final AppController bCtl;
  var _n = 0;
  final _rnd = Random();
  var _clock = 1795000000000;

  /// Сообщение А → Б с настоящей нагрузкой чата.
  Future<({String msgId, String b64, String text})> chat(String text) async {
    final payload = E2ePayloadV1(
      senderDeviceId: _aDevice,
      createdAtMs: _clock += 1000,
      events: [MsgEventV1(eventId: 'ev-$text', text: text)],
    );
    return _aWire(text, payload);
  }

  /// Служебный провод А → Б без событий (сброс, подтверждение, отчёт).
  Future<({String msgId, String b64, String text})> service(
    String label, {
    bool reset = false,
  }) async {
    if (reset) await a.resetSessionForPeer(_bDevice);
    final payload = E2ePayloadV1(
      senderDeviceId: _aDevice,
      createdAtMs: _clock += 1000,
      events: const <E2eEventV1>[],
    );
    return _aWire(label, payload, spkOnly: reset);
  }

  Future<({String msgId, String b64, String text})> _aWire(
    String label,
    E2ePayloadV1 payload, {
    bool spkOnly = false,
  }) async {
    final wire = await a.encryptToPeer(
      selfDeviceId: _aDevice,
      peerProfileId: _bProfile,
      peerDeviceId: _bDevice,
      plaintext: Uint8List.fromList(payload.encode()),
      forceSpkOnly: spkOnly,
    );
    // Как на проде: идентификатор — случайный, а переигровка карантина идёт
    // по (время парковки, идентификатор), то есть НЕ в порядке relay.
    final rnd = (_rnd.nextInt(1 << 30)).toRadixString(16).padLeft(8, '0');
    return (msgId: '$rnd-${++_n}-$label', b64: base64Encode(wire), text: label);
  }

  /// Б сбрасывает сессию (слой шифрования, как `forceFreshPrekey`).
  Future<Uint8List> bReset() async {
    await b.resetSessionForPeer(_aDevice);
    return b.encryptToPeer(
      selfDeviceId: _bDevice,
      peerProfileId: _aProfile,
      peerDeviceId: _aDevice,
      plaintext: Uint8List.fromList(
        E2ePayloadV1(
          senderDeviceId: _bDevice,
          createdAtMs: _clock += 1000,
          events: const <E2eEventV1>[],
        ).encode(),
      ),
      forceSpkOnly: true,
    );
  }

  Future<Uint8List> bSend(String text) => b.encryptToPeer(
        selfDeviceId: _bDevice,
        peerProfileId: _aProfile,
        peerDeviceId: _aDevice,
        plaintext: Uint8List.fromList(
          E2ePayloadV1(
            senderDeviceId: _bDevice,
            createdAtMs: _clock += 1000,
            events: [MsgEventV1(eventId: 'evb-$text', text: text)],
          ).encode(),
        ),
      );

  Future<bool> aReads(Uint8List wire) async {
    try {
      await a.decryptFromWire(
        selfProfileId: _aProfile,
        selfDeviceId: _aDevice,
        wireBytes: wire,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Тексты сообщений А, которые видны в чате Б.
  Future<Set<String>> visibleAtB() async {
    // На стенде профиль устройства А не сверяется с сервером, и чат может
    // лечь под `dev:<устройство>` — смотрим все чаты Б.
    final out = <String>{};
    for (final c in await bDb.convoList()) {
      final rows = await bDb.listEventsChronological(
        c['convo_id'] as String,
        limit: 200,
      );
      for (final r in rows) {
        final id = (r['payload_event_id'] as String?) ?? '';
        if (id.startsWith('ev-')) out.add(id.substring(3));
      }
    }
    return out;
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
    tempDir = await Directory.systemTemp.createTemp('secretly-reset-stand-');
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
    kPrekeyUntilConfirmedSend = true;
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
      allocateOneTimePrekeys: 4,
    );
    final bBundle = await keys.createOrLoadAndAllocateOtk(
      profileId: _bProfile,
      deviceId: _bDevice,
      allocateOneTimePrekeys: 4,
    );
    final a = RatchetSessionManagerV3(
      db: aDb,
      deviceKeys: DeviceKeys.create(),
      keysClient: _FixedBundleKeysClient([_deviceMap(_bDevice, bBundle)]),
    );
    final bKeys = _FixedBundleKeysClient([_deviceMap(_aDevice, aBundle)]);
    final b = RatchetSessionManagerV3(
      db: bDb,
      deviceKeys: DeviceKeys.create(),
      keysClient: bKeys,
    );
    // Б знает А как контакт с его устройством — как в жизни.
    await bDb.contactUpsert(profileId: _aProfile, displayName: 'А');
    await bDb.contactDeviceUpsert(
      profileId: _aProfile,
      deviceId: _aDevice,
      identityKeyPubB64: aBundle.identityKeyPubB64,
      signedPrekeyPubB64: aBundle.signedPrekeyPubB64,
      signedPrekeySigB64: aBundle.signedPrekeySigB64,
    );
    final bCtl = AppController()
      ..seedRoomRuntimeForTesting(
        db: bDb,
        profileId: _bProfile,
        deviceId: _bDevice,
        crypto: DartCryptoProvider(
          Uint8List.fromList(List<int>.generate(32, (i) => i)),
        ),
        ratchetV3: b,
      )
      ..seedKeysRuntimeForTesting(keys: bKeys);
    return _World(a, aDb, b, bDb, bCtl);
  }

  Future<bool> deliver(_World w, ({String msgId, String b64, String text}) x) =>
      w.bCtl.handleDeliveredForTesting(msgId: x.msgId, ciphertextB64: x.b64);

  /// Общая подготовка: давняя сессия, Б дважды сбросил, А открыл приложение,
  /// сделал свой сброс, разобрал ящик и написал x1, x2. Возвращает провода
  /// А → Б в порядке relay.
  Future<List<({String msgId, String b64, String text})>> prepare(
    _World w, {
    required bool aResetsFirst,
  }) async {
    expect(await deliver(w, await w.chat('привет')), isTrue);
    expect(await w.aReads(await w.bSend('ответ')), isTrue);
    expect(await deliver(w, await w.chat('m1')), isTrue);
    expect(await deliver(w, await w.chat('m2')), isTrue);
    expect(await w.visibleAtB(), containsAll(<String>['привет', 'm1', 'm2']));

    final k1 = await w.bReset();
    final c1 = await w.bSend('c1');
    final k2 = await w.bReset();
    // У Б от последнего сброса прошло 616 с — вне окна встречного сброса.
    final row = await w.bDb.sessionV3Get(_aDevice);
    final at = (row?['initiator_pending_at_ms'] as num?)?.toInt() ?? 0;
    if (at > 0) {
      await w.bDb.sessionV3SetInitiatorPendingAt(_aDevice, at - 616 * 1000);
    }

    final toB = <({String msgId, String b64, String text})>[];
    if (aResetsFirst) toB.add(await w.service('Z1', reset: true));
    expect(await w.aReads(k1), isTrue);
    expect(await w.aReads(c1), isTrue);
    expect(await w.aReads(k2), isTrue);
    if (!aResetsFirst) toB.add(await w.service('Z1', reset: true));
    toB.add(await w.service('отчёт'));
    toB.add(await w.service('подтверждение'));
    toB.add(await w.chat('x1'));
    toB.add(await w.chat('x2'));
    return toB;
  }

  const runs = 6;

  for (final aResetsFirst in const [true, false]) {
    final tag = aResetsFirst ? 'сброс А до разбора ящика' : 'сброс А после';

    test('приложение Б: обычный разбор по порядку relay ($tag)', () async {
      var lost = 0;
      for (var i = 0; i < runs; i++) {
        final w = await world();
        final toB = await prepare(w, aResetsFirst: aResetsFirst);
        for (final x in toB) {
          await deliver(w, x);
        }
        final seen = await w.visibleAtB();
        if (!seen.containsAll(<String>['x1', 'x2'])) lost++;
        await w.aDb.close();
        await w.bDb.close();
      }
      // ignore: avoid_print
      print('СТЕНД-ПРИЛ порядок relay ($tag): x1/x2 не в чате в $lost из $runs');
      expect(lost, 0);
    }, timeout: const Timeout(Duration(minutes: 5)));

    test('приложение Б: провода сначала в карантине (как после NSE), '
        'затем переигровка И обычный разбор ($tag)', () async {
      var lost = 0, lostAfterReplay = 0;
      for (var i = 0; i < runs; i++) {
        final w = await world();
        final toB = await prepare(w, aResetsFirst: aResetsFirst);
        // NSE сложил шифротексты; приложение при открытии кладёт их в
        // карантин (`_importStagedNseInbox`).
        for (final x in toB) {
          await w.bDb.inboxQuarantineUpsert(
            attestedFromDeviceId: _aDevice,
            msgId: x.msgId,
            senderDeviceId: null,
            ciphertextB64: x.b64,
            nowMs: 1795000000000,
          );
        }
        // Обычный разбор с relay приходит первым…
        for (final x in toB) {
          await deliver(w, x);
        }
        if (!(await w.visibleAtB()).containsAll(<String>['x1', 'x2'])) lost++;
        // …а переигровка карантина — следом.
        await w.bCtl.replayAllQuarantineForTesting();
        if (!(await w.visibleAtB()).containsAll(<String>['x1', 'x2'])) {
          lostAfterReplay++;
        }
        await w.aDb.close();
        await w.bDb.close();
      }
      // ignore: avoid_print
      print('СТЕНД-ПРИЛ карантин+разбор ($tag): не в чате в $lost из $runs, '
          'после переигровки — в $lostAfterReplay');
      expect(lost, 0);
      expect(lostAfterReplay, 0);
    }, timeout: const Timeout(Duration(minutes: 5)));

    test('приложение Б: переигровка карантина РАНЬШЕ обычного разбора ($tag)',
        () async {
      var lost = 0, resetByReplay = 0;
      for (var i = 0; i < runs; i++) {
        final w = await world();
        final toB = await prepare(w, aResetsFirst: aResetsFirst);
        for (final x in toB) {
          await w.bDb.inboxQuarantineUpsert(
            attestedFromDeviceId: _aDevice,
            msgId: x.msgId,
            senderDeviceId: null,
            ciphertextB64: x.b64,
            nowMs: 1795000000000,
          );
        }
        final before = (await w.bDb.sessionV3Get(_aDevice))?['root_key_b64'];
        await w.bCtl.replayAllQuarantineForTesting();
        for (final x in toB) {
          await deliver(w, x);
        }
        final after = await w.bDb.sessionV3Get(_aDevice);
        if (after == null || after['root_key_b64'] == before) resetByReplay++;
        if (!(await w.visibleAtB()).containsAll(<String>['x1', 'x2'])) lost++;
        await w.aDb.close();
        await w.bDb.close();
      }
      // ignore: avoid_print
      print('СТЕНД-ПРИЛ переигровка первой ($tag): не в чате в $lost из $runs; '
          'сессия Б не сменилась или удалена в $resetByReplay');
      // Здесь обработчик зовётся напрямую, мимо проверки `inbox_seen`, — то
      // есть второй разбор тех же писем, который в приложении с 29.11 (И-1)
      // не происходит. Сообщения при этом всё равно видны.
      expect(lost, 0);
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
