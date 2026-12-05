// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Разбор проверочной 820 (30.11.2026) по журналам iPhone и Android.
void main() {
  test('CallKit didActivate перезапускает уже включённый звуковой блок', () {
    final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    final i = swift.indexOf('didActivate audioSession: AVAudioSession');
    expect(i, greaterThan(0));
    final body = swift.substring(i, swift.indexOf('didDeactivate', i));
    expect(body.contains('if rtcSession.isAudioEnabled {'), isTrue);
    expect(body.contains('call_audio.unit_restart_on_activate'), isTrue);
  });

  test('холодный звонок: имя и фото подтягиваются до разбора «Принять»', () {
    final src = File('lib/calls/call_manager.dart').readAsStringSync();
    final start = src.indexOf(
      'Future<void> processStartupCallHint(OneToOneCallWakeHint hint)',
    );
    final end = src.indexOf('void onAppLifecycleStateChanged(', start);
    final body = src.substring(start, end);
    final refresh = body.indexOf('_refreshIncomingPeerDetails(peerProfileId)');
    final consume = body.indexOf(
      'if (_consumePendingNativeActionForCurrentRinging()) return;',
    );
    expect(refresh, greaterThan(0));
    expect(consume, greaterThan(0));
    expect(refresh < consume, isTrue);
  });

  test('821: движок WebRTC ждёт активации CallKit, конец звонка держит время', () {
    final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    final a = swift.indexOf('perform action: CXAnswerCallAction');
    final answer = swift.substring(a, swift.indexOf('perform action: CXEndCallAction', a));
    expect(answer.contains('setWebRtcEngineAvailable(false, reason: "answer")'), isTrue);
    expect(answer.contains('scheduleEngineAvailabilityFallback()'), isTrue);
    expect(swift.contains('setWebRtcEngineAvailable(true, reason: "did_activate")'), isTrue);
    final e = swift.indexOf('perform action: CXEndCallAction');
    final end = swift.substring(e, e + 900);
    expect(end.contains('holdBackgroundTimeForCallEnd()'), isTrue);
    expect(end.contains('setWebRtcEngineAvailable(true, reason: "end")'), isTrue);
  });
}
