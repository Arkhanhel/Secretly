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

/// (копия помощников стенда reset_storm_app_stand_test)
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
  final enabled = Platform.environment['SECRETLY_BENCH'] == '1';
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

  Future<_World> world({String? bPath}) async {
    final aDb = bPath == null
        ? await AppDb.openForTesting()
        : await AppDb.openForTesting(path: '$bPath.a');
    final bDb = bPath == null
        ? await AppDb.openForTesting()
        : await AppDb.openForTesting(path: bPath);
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


  final onDisk = Platform.environment['SECRETLY_BENCH_DISK'] == '1';
  {
    test('замер: догрузка 300 сообщений (${onDisk ? 'файл' : 'память'})',
        () async {
      final w = await world(
        bPath: onDisk ? '${tempDir.path}/b-${DateTime.now().microsecondsSinceEpoch}.db' : null,
      );
      // Первое — рукопожатие, отдельно.
      expect(
        await w.bCtl.handleDeliveredForTesting(
          msgId: 'first',
          ciphertextB64: (await w.chat('привет')).b64,
        ),
        isTrue,
      );
      const n = 300;
      final wires = <({String msgId, String b64, String text})>[];
      for (var i = 0; i < n; i++) {
        wires.add(await w.chat('m$i'));
      }
      final sw = Stopwatch()..start();
      final per = <int>[];
      for (final x in wires) {
        final t = sw.elapsedMicroseconds;
        final ok = await w.bCtl.handleDeliveredForTesting(
          msgId: x.msgId,
          ciphertextB64: x.b64,
        );
        expect(ok, isTrue);
        per.add(sw.elapsedMicroseconds - t);
      }
      sw.stop();
      per.sort();
      // ignore: avoid_print
      print('BENCH ${onDisk ? 'disk' : 'mem'}: $n msgs in ${sw.elapsedMilliseconds} ms, '
          '${(n * 1000 / sw.elapsedMilliseconds).toStringAsFixed(1)} msg/s, '
          'p50=${per[n ~/ 2] ~/ 1000} ms p90=${per[n * 9 ~/ 10] ~/ 1000} ms '
          'max=${per.last ~/ 1000} ms');
    }, skip: !enabled, timeout: const Timeout(Duration(minutes: 5)));
  }
}
