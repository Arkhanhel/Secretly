// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:secretly_app/ratchet/session_manager_v3.dart';
import 'package:secretly_app/ratchet/wire_v3.dart';
import 'package:secretly_app/security/device_keys.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/transport/keys_client.dart';

/// Стенд ТЗ `docs/TZ_SESSION_RESET_STORM_2026-11-29.md`, этап Э0.
///
/// Воспроизводит жалобу 29.11.2026 на слое шифрования: два устройства,
/// почтовые ящики с задержкой, встречные сбросы сессии. Шаги взяты из журнала
/// relay (раздел 3 ТЗ). Вопрос стенда: в каком порядке событий сообщение,
/// которое получатель ЗАБРАЛ, не расшифровывается.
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

class _Party {
  _Party(this.name, this.profile, this.device, this.mgr, this.db);
  final String name;
  final String profile;
  final String device;
  final RatchetSessionManagerV3 mgr;
  final AppDb db;
}

/// Провод в ящике: кто послал, что внутри (для отчёта), сами байты.
class _Wire {
  _Wire(this.label, this.bytes);
  final String label;
  final Uint8List bytes;
  bool get isPrekey =>
      RatchetWireV3.tryDecode(bytes)?.kind == RatchetWireKindV3.prekey;
}

Future<_Wire> _send(_Party from, _Party to, String text) async => _Wire(
      text,
      await from.mgr.encryptToPeer(
        selfDeviceId: from.device,
        peerProfileId: to.profile,
        peerDeviceId: to.device,
        plaintext: Uint8List.fromList(utf8.encode(text)),
      ),
    );

/// Сброс сессии — как `_encryptToPeerSerialized(forceFreshPrekey: true,
/// forceSpkOnly: true)`: архив + удаление + свежее рукопожатие.
Future<_Wire> _reset(_Party from, _Party to, String label) async {
  await from.mgr.resetSessionForPeer(to.device);
  return _Wire(
    label,
    await from.mgr.encryptToPeer(
      selfDeviceId: from.device,
      peerProfileId: to.profile,
      peerDeviceId: to.device,
      plaintext: Uint8List.fromList(utf8.encode(label)),
      forceSpkOnly: true,
    ),
  );
}

/// Разбор провода. `null` — не расшифровано.
Future<String?> _recv(_Party p, _Wire w) async {
  try {
    final plain = await p.mgr.decryptFromWire(
      selfProfileId: p.profile,
      selfDeviceId: p.device,
      wireBytes: w.bytes,
    );
    return utf8.decode(plain);
  } catch (_) {
    return null;
  }
}

/// Свой сброс «состарен»: чужое рукопожатие разберём уже вне окна.
Future<void> _agePending(_Party p, _Party peer, int ageMs) async {
  final row = await p.db.sessionV3Get(peer.device);
  final at = (row?['initiator_pending_at_ms'] as num?)?.toInt() ?? 0;
  if (at <= 0) return;
  await p.db.sessionV3SetInitiatorPendingAt(peer.device, at - ageMs);
}

Future<String> _root(_Party p, _Party peer) async =>
    ((await p.db.sessionV3Get(peer.device))?['root_key_b64'] as String?) ?? '';

/// Когда А делает свой сброс относительно разбора ящика.
enum _ResetAt { beforeMailbox, betweenPrekeys, afterMailbox, never }

class _Outcome {
  final unreadAtB = <String>[];
  final unreadAtA = <String>[];
  bool sameSessionAfter = false;
  @override
  String toString() =>
      'B не прочёл: $unreadAtB; A не прочёл: $unreadAtA; '
      'одна сессия: $sameSessionAfter';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorageChannel =
      MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final secureStorageState = <String, String>{};

  setUp(() {
    secureStorageState.clear();
    // Как на проде: `handshake.prekey_until_confirmed_send_percent = 100`.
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

  var seq = 0;
  Future<({_Party a, _Party b})> world() async {
    seq++;
    final aProfile = 'Aprof$seq', aDevice = 'Adev$seq';
    final bProfile = 'Bprof$seq', bDevice = 'Bdev$seq';
    final aDb = await AppDb.openForTesting();
    final bDb = await AppDb.openForTesting();
    final keys = DeviceKeys.create();
    final aBundle = await keys.createOrLoadAndAllocateOtk(
      profileId: aProfile,
      deviceId: aDevice,
      allocateOneTimePrekeys: 4,
    );
    final bBundle = await keys.createOrLoadAndAllocateOtk(
      profileId: bProfile,
      deviceId: bDevice,
      allocateOneTimePrekeys: 4,
    );
    final a = RatchetSessionManagerV3(
      db: aDb,
      deviceKeys: DeviceKeys.create(),
      keysClient: _FixedBundleKeysClient([_deviceMap(bDevice, bBundle)]),
    );
    final b = RatchetSessionManagerV3(
      db: bDb,
      deviceKeys: DeviceKeys.create(),
      keysClient: _FixedBundleKeysClient([_deviceMap(aDevice, aBundle)]),
    );
    return (
      a: _Party('A', aProfile, aDevice, a, aDb),
      b: _Party('B', bProfile, bDevice, b, bDb),
    );
  }

  /// Сценарий жалобы. А — отправитель (797), Б — получатель (765).
  ///
  /// [bAgeMs] — сколько прошло у Б от её последнего сброса до разбора
  /// рукопожатия А (в жалобе 616 с — вне окна 360 с).
  Future<_Outcome> incident({
    required _ResetAt aResetAt,
    required int bAgeMs,
  }) async {
    final w = await world();
    final a = w.a, b = w.b;
    final out = _Outcome();
    try {
      // 0. Давняя переписка: общая сессия, подтверждена с обеих сторон.
      expect(await _recv(b, await _send(a, b, 'привет')), 'привет');
      expect(await _recv(a, await _send(b, a, 'ответ')), 'ответ');

      // 1. 12:06 — А пишет два сообщения, Б их получает.
      expect(await _recv(b, await _send(a, b, 'm1')), 'm1');
      expect(await _recv(b, await _send(a, b, 'm2')), 'm2');

      // 2. 12:08 — Б сбрасывает сессию и пишет; А не в сети, всё в ящике.
      final toA = <_Wire>[];
      toA.add(await _reset(b, a, 'K1'));
      toA.add(await _send(b, a, 'c1'));
      // 3. 12:20 — Б сбрасывает второй раз.
      toA.add(await _reset(b, a, 'K2'));

      // 4. 12:30:29 — А открывает приложение: свой сброс и разбор ящика.
      final toB = <_Wire>[];
      var adoptedPrekeyAtA = false;
      Future<void> aReads(_Wire wire) async {
        final got = await _recv(a, wire);
        if (got == null) out.unreadAtA.add(wire.label);
        if (got != null && wire.isPrekey) adoptedPrekeyAtA = true;
      }

      if (aResetAt == _ResetAt.beforeMailbox) {
        toB.add(await _reset(a, b, 'Z1'));
      }
      await aReads(toA[0]);
      await aReads(toA[1]);
      if (aResetAt == _ResetAt.betweenPrekeys) {
        toB.add(await _reset(a, b, 'Z1'));
      }
      await aReads(toA[2]);
      if (aResetAt == _ResetAt.afterMailbox) {
        toB.add(await _reset(a, b, 'Z1'));
      }
      // Отчёт «доставлено» за c1 и подтверждение принятого рукопожатия.
      toB.add(await _send(a, b, 'отчёт'));
      if (adoptedPrekeyAtA) toB.add(await _send(a, b, 'подтверждение'));
      // 12:30:37, :39 — два сообщения из жалобы.
      toB.add(await _send(a, b, 'x1'));
      toB.add(await _send(a, b, 'x2'));

      // 5. 12:30:59 — Б открывает приложение и разбирает в порядке relay.
      await _agePending(b, a, bAgeMs);
      var adoptedPrekeyAtB = false;
      for (final wire in toB) {
        final got = await _recv(b, wire);
        if (got == null) out.unreadAtB.add(wire.label);
        if (got != null && wire.isPrekey) adoptedPrekeyAtB = true;
      }

      // 6. Б отвечает подтверждением и сообщением; А читает.
      final back = <_Wire>[];
      if (adoptedPrekeyAtB) back.add(await _send(b, a, 'подтверждение Б'));
      back.add(await _send(b, a, 'y1'));
      for (final wire in back) {
        if (await _recv(a, wire) == null) out.unreadAtA.add(wire.label);
      }
      // 7. И ещё круг в обе стороны — сошлись ли на одной сессии.
      if (await _recv(b, await _send(a, b, 'x3')) == null) {
        out.unreadAtB.add('x3');
      }
      if (await _recv(a, await _send(b, a, 'y2')) == null) {
        out.unreadAtA.add('y2');
      }
      out.sameSessionAfter = await _root(a, b) == await _root(b, a);
      return out;
    } finally {
      await a.db.close();
      await b.db.close();
    }
  }

  // Исход встречного сброса зависит от сравнения случайных корневых ключей,
  // поэтому каждый вариант гоняется много раз.
  const runs = 8;

  for (final at in _ResetAt.values) {
    for (final age in const [0, 616 * 1000]) {
      test('стенд жалобы: сброс А = ${at.name}, у Б прошло ${age ~/ 1000} с',
          () async {
        var lostX = 0, lostAny = 0, split = 0;
        final samples = <String>{};
        for (var i = 0; i < runs; i++) {
          final o = await incident(aResetAt: at, bAgeMs: age);
          final x = o.unreadAtB.where((l) => l.startsWith('x')).length;
          if (x > 0) lostX++;
          if (o.unreadAtB.isNotEmpty || o.unreadAtA.isNotEmpty) lostAny++;
          if (!o.sameSessionAfter) split++;
          if (o.unreadAtB.isNotEmpty || o.unreadAtA.isNotEmpty) {
            samples.add(o.toString());
          }
        }
        // ignore: avoid_print
        print('СТЕНД сброс_А=${at.name} возраст_Б=${age ~/ 1000}с: '
            'потеряны сообщения А→Б в $lostX из $runs; '
            'любая нерасшифровка в $lostAny; разные сессии в конце в $split');
        for (final s in samples.take(3)) {
          // ignore: avoid_print
          print('   пример: $s');
        }
        // Итог Э0: сам встречный сброс сообщений не теряет — заменённая
        // сессия лежит в архиве и читается, даже когда основные сессии у
        // сторон разные (`split`). Потеря в жалобе — Р-9
        // (reset_storm_dup_prekey_test.dart).
        expect(lostAny, 0);
      }, timeout: const Timeout(Duration(minutes: 5)));
    }
  }
}
