// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Н-14 (28.11.2026, журнал Android 781): заблокированный iPhone «молчит» —
/// Android раз в ~4,5 мин сбрасывал сессию и пересылал 5 сообщений, хотя реле
/// отвечало `held=15` (iPhone их просто не забирал).
void main() {
  final ctl = File('lib/app/app_controller.dart').readAsStringSync();

  test('сброс по молчанию — только если реле наших конвертов не держит', () {
    final i = ctl.indexOf('Future<void> _runSilenceRecoveryForPeer(String peerProfileId) async {');
    expect(i, greaterThan(0));
    final body = ctl.substring(i, i + 5000);
    final ask = body.indexOf('await _relayHeldOurUnackedTo(');
    final skip = body.indexOf("'silence_skip_relay_holds'");
    final reset = body.indexOf('_forceSessionResetPing(did, _resetCausePeerSilent);');
    expect(ask, greaterThan(0));
    expect(skip, greaterThan(ask));
    expect(reset, greaterThan(skip), reason: 'сброс — после проверки реле');
    expect(body.contains('if (held != null && held > 0) {'), isTrue,
        reason: 'неизвестно (null) — лечим, как раньше');
  });

  test('проверка спрашивает реле только про конверты этому устройству', () {
    final i = ctl.indexOf('Future<int?> _relayHeldOurUnackedTo({');
    expect(i, greaterThan(0));
    final body = ctl.substring(i, i + 1600);
    expect(body.contains('undeliveredDirectSentEvents('), isTrue);
    expect(body.contains("!= deviceId) continue;"), isTrue);
    expect(body.contains('relay.pendingCheck('), isTrue);
    expect(body.contains('if (ids.isEmpty) return null;'), isTrue);
  });
}
