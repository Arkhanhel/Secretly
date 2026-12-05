// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/calls/call_signal_codec.dart';
import 'package:secretly_app/calls/call_signal_transport.dart';
import 'package:secretly_app/calls/call_state.dart';

/// ТЗ звонков п. 2.4 («звонит») и задел п. 2.6 (пачка ICE), 30.11.2026.
void main() {
  test('caps: только известные возможности; старые сборки — пусто', () {
    expect(parseCallSignalCaps(null), isEmpty);
    expect(parseCallSignalCaps('ringing'), isEmpty);
    expect(
      parseCallSignalCaps(<Object?>['ringing', ' ice_batch ', 'bogus', 3]),
      const ['ringing', 'ice_batch'],
    );
  });

  test('пачка ICE: порядок сохраняется, мусор пропускается, не больше 64', () {
    final out = parseIceBatchCandidates(<Object?>[
      {'candidate': 'c1', 'sdpMid': '0', 'sdpMLineIndex': 0},
      {'candidate': '  '},
      'junk',
      {'candidate': 'c2', 'sdpMid': '', 'sdpMLineIndex': 1.0},
    ]);
    expect(out.map((c) => c.candidate), const ['c1', 'c2']);
    expect(out[0].sdpMid, '0');
    expect(out[1].sdpMid, isNull);
    expect(out[1].sdpMLineIndex, 1);
    final many = parseIceBatchCandidates([
      for (var i = 0; i < 100; i++) {'candidate': 'c$i'},
    ]);
    expect(many.length, 64);
  });

  test('«звонит» и пачка ICE — обычная политика ICE, не критичная', () {
    expect(
      CallSignalDeliveryPolicy.forAction('ringing'),
      CallSignalDeliveryPolicy.forAction('ice'),
    );
    expect(
      CallSignalDeliveryPolicy.forAction('ice_batch'),
      CallSignalDeliveryPolicy.forAction('ice'),
    );
  });

  test('CallSignalEvent переносит caps через границу изолята', () {
    const ev = CallSignalEvent(
      action: 'invite',
      callId: 'c',
      callAttemptId: 'c',
      signalId: 's',
      fromProfileId: 'p',
      fromDeviceId: 'd',
      media: CallMedia.audio,
      screenShare: false,
      sdp: null,
      candidate: null,
      sdpMid: null,
      sdpMLineIndex: null,
      createdAtMs: 1,
      caps: <String>['ringing'],
    );
    final back = CallSignalEvent.fromJson(ev.toJson());
    expect(back!.caps, const ['ringing']);
    const old = CallSignalEvent(
      action: 'invite',
      callId: 'c',
      callAttemptId: 'c',
      signalId: 's',
      fromProfileId: 'p',
      fromDeviceId: 'd',
      media: CallMedia.audio,
      screenShare: false,
      sdp: null,
      candidate: null,
      sdpMid: null,
      sdpMLineIndex: null,
      createdAtMs: 1,
    );
    expect(old.toJson().containsKey('caps'), isFalse, reason: 'как в 817');
  });

  test('состояние «звонит» по умолчанию выключено и переносится copyWith', () {
    final s = CallState(phase: CallPhase.ringingOutgoing);
    expect(s.remoteRinging, isFalse);
    expect(s.copyWith(remoteRinging: true).remoteRinging, isTrue);
    expect(s.copyWith(remoteRinging: true).copyWith(isMuted: true).remoteRinging,
        isTrue);
  });
}
