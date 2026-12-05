// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:secretly_app/security/device_keys.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/transport/relay_client.dart';

/// ТЗ звонков этап 2, п. 2.5 (30.11.2026): дыры ВНУТРИ полного ответа HTTP
/// `/v1/pending` перешагиваются сразу. Прод 30.11: телефон Dima подтверждал
/// seq 3822, 3826, 3827, 3834… — на каждую внутреннюю дыру уходило ~1,1 с
/// («800 мс + WS + HTTP»), сигналы звонка ждали за ними.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(RelayClient, List<String>)> makeRelay({required bool fast}) async {
    // Разные msg_id: тестовая база помнит «уже виденные» письма.
    final tag = fast ? 'f' : 's';
    final db = await AppDb.openForTesting();
    final kp = await Ed25519().newKeyPair();
    final delivered = <String>[];
    final client = MockClient((req) async {
      if (req.method == 'GET' && req.url.path.contains('/v1/pending')) {
        // Курсор 5; на relay есть 5, 6, 9, 10, 14 — 7, 8, 11–13 истекли.
        return http.Response(
          jsonEncode({
            'items': [
              for (final s in const [5, 6, 9, 10, 14])
                {'seq': s, 'msg_id': '${tag}m$s', 'ciphertext_b64': 'AA=='},
            ],
          }),
          200,
        );
      }
      return http.Response('{}', 200);
    });
    final relay = RelayClient(
      db: db,
      deviceId: 'self-device',
      selfProfileId: 'self-profile',
      deviceKeys: DeviceKeys.create(),
      wsUrl: Uri.parse('ws://example.test/ws'),
      httpBaseUrl: Uri.parse('https://example.test'),
      httpClient: client,
      identityKeyPairOverride: kp,
      onDelivered: ({required msgId, required ciphertextB64}) async {
        delivered.add(msgId);
        return true;
      },
      loadNextSeq: () async => 5,
      saveNextSeq: (_) async {},
      webSocketConnector: (uri, {pingInterval, connectTimeout}) =>
          throw StateError('no websocket in this test'),
    );
    relay.fastGapSkipEnabled = () => fast;
    try {
      await relay.connect();
    } catch (_) {}
    return (relay, delivered);
  }

  test('флаг выключен — как в 817: после одного забора стоим на первой внутренней дыре',
      () async {
    final (relay, delivered) = await makeRelay(fast: false);
    await relay.pumpInbox(force: true);
    expect(delivered, const ['sm5', 'sm6']);
    expect(relay.debugNextSeqForTest, 7);
  });

  test('флаг включён — все письма сразу и строго по порядку', () async {
    final (relay, delivered) = await makeRelay(fast: true);
    await relay.pumpInbox(force: true);
    expect(delivered, const ['fm5', 'fm6', 'fm9', 'fm10', 'fm14']);
    expect(relay.debugNextSeqForTest, 15);
    expect(relay.debugReorderBufferLengthForTest, 0);
  });
}
