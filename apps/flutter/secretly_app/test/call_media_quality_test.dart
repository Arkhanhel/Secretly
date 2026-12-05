// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/calls/webrtc_call_session.dart';

/// ТЗ звонков п. 2.10 `media_quality` (30.11.2026): потолок видео по сети.
void main() {
  test('чем хуже сеть, тем ниже потолок битрейта и разрешение', () {
    const order = [
      CallVideoQualityPreset.hd,
      CallVideoQualityPreset.sd,
      CallVideoQualityPreset.low,
    ];
    for (var i = 1; i < order.length; i++) {
      expect(
        WebRtcCallSession.videoMaxBitrateFor(order[i]),
        lessThan(WebRtcCallSession.videoMaxBitrateFor(order[i - 1])),
      );
      expect(
        WebRtcCallSession.videoScaleDownFor(order[i]),
        greaterThan(WebRtcCallSession.videoScaleDownFor(order[i - 1])),
      );
    }
    expect(WebRtcCallSession.videoMaxBitrateFor(CallVideoQualityPreset.low),
        250000, reason: 'на слабой сети остаётся место голосу');
    expect(WebRtcCallSession.videoScaleDownFor(CallVideoQualityPreset.hd), 1.0);
  });

  test('флаг не задан — новая логика выключена (поведение 817)', () {
    final s = WebRtcCallSession();
    expect(s.mediaQualityEnabled, isNull);
  });
}
