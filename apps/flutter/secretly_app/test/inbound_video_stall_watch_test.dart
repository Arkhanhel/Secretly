// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 🔴 Застывшее видео собеседника посреди звонка (13.12.2026): после заминки
// сети картинка должна сама вернуться — рисовальщик переподключается, когда
// кадры снова пошли или когда размер на экране не совпадает с декодированным.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/calls/webrtc_call_session.dart';

void main() {
  InboundVideoStallAction feed(
    InboundVideoStallWatch w,
    int t,
    int frames, {
    bool watching = true,
    int? dw,
    int? dh,
    int? sw,
    int? sh,
  }) => w.sample(
    watching: watching,
    framesDecoded: frames,
    nowMs: t,
    decodedWidth: dw,
    decodedHeight: dh,
    shownWidth: sw,
    shownHeight: sh,
  );

  test('кадры идут ровно — ничего не делаем', () {
    final w = InboundVideoStallWatch();
    for (var i = 0; i < 20; i++) {
      expect(feed(w, i * 2000, i * 50), InboundVideoStallAction.none);
    }
  });

  test('заминка ≥4 с и кадры пошли снова — переподключить рисовальщик', () {
    final w = InboundVideoStallWatch();
    expect(feed(w, 0, 100), InboundVideoStallAction.none);
    expect(feed(w, 2000, 150), InboundVideoStallAction.none);
    // Сеть пропала: кадры стоят 8 с — во время заминки ничего не трогаем.
    expect(feed(w, 4000, 150), InboundVideoStallAction.none);
    expect(feed(w, 6000, 150), InboundVideoStallAction.none);
    expect(feed(w, 8000, 150), InboundVideoStallAction.none);
    expect(feed(w, 10000, 150), InboundVideoStallAction.none);
    // Кадры вернулись.
    expect(feed(w, 12000, 180), InboundVideoStallAction.reattachAfterStall);
    expect(feed(w, 14000, 230), InboundVideoStallAction.none);
  });

  test('короткая заминка (<4 с) не трогает картинку', () {
    final w = InboundVideoStallWatch();
    feed(w, 0, 100);
    feed(w, 2000, 100);
    expect(feed(w, 4000, 140), InboundVideoStallAction.none);
  });

  test('размер на экране застрял на старом — переподключить через 4 с', () {
    final w = InboundVideoStallWatch();
    feed(w, 0, 100, dw: 640, dh: 360, sw: 640, sh: 360);
    // Отправитель сменил разрешение, экран остался на старом.
    expect(feed(w, 2000, 150, dw: 320, dh: 180, sw: 640, sh: 360),
        InboundVideoStallAction.none);
    expect(feed(w, 4000, 200, dw: 320, dh: 180, sw: 640, sh: 360),
        InboundVideoStallAction.none);
    expect(feed(w, 6000, 250, dw: 320, dh: 180, sw: 640, sh: 360),
        InboundVideoStallAction.reattachSizeMismatch);
  });

  test('поворот (720×1280 против 1280×720) — не расхождение', () {
    final w = InboundVideoStallWatch();
    for (var i = 0; i < 6; i++) {
      expect(
        feed(w, i * 2000, i * 50, dw: 720, dh: 1280, sw: 1280, sh: 720),
        InboundVideoStallAction.none,
      );
    }
  });

  test('повтор не чаще раза в 10 с', () {
    final w = InboundVideoStallWatch();
    feed(w, 0, 100);
    feed(w, 2000, 100);
    feed(w, 6000, 100);
    expect(feed(w, 8000, 120), InboundVideoStallAction.reattachAfterStall);
    feed(w, 10000, 120);
    feed(w, 14000, 120);
    expect(feed(w, 16000, 140), InboundVideoStallAction.none);
  });

  test('не смотрим (нет видео, сеть потеряна) — состояние сбрасывается', () {
    final w = InboundVideoStallWatch();
    feed(w, 0, 100);
    feed(w, 2000, 100);
    feed(w, 6000, 100, watching: false);
    expect(feed(w, 8000, 150), InboundVideoStallAction.none);
  });

  // 13.12.2026, проверка 1030: после переговоров при смене сети рисовальщик
  // остался подключён, метка сброшена — таймер «нет кадров» взводится снова.
  group('shouldRearmRendererBoundTimer', () {
    test('подключён и метки нет — взвести', () {
      expect(
        WebRtcCallSession.shouldRearmRendererBoundTimer(
          expectsRemoteVideo: true,
          rendererHasRemoteVideo: true,
          rendererBoundAtMs: null,
        ),
        isTrue,
      );
    });
    test('метка уже есть, видео не ждём или рисовальщик пуст — не трогать', () {
      expect(
        WebRtcCallSession.shouldRearmRendererBoundTimer(
          expectsRemoteVideo: true,
          rendererHasRemoteVideo: true,
          rendererBoundAtMs: 1,
        ),
        isFalse,
      );
      expect(
        WebRtcCallSession.shouldRearmRendererBoundTimer(
          expectsRemoteVideo: false,
          rendererHasRemoteVideo: true,
          rendererBoundAtMs: null,
        ),
        isFalse,
      );
      expect(
        WebRtcCallSession.shouldRearmRendererBoundTimer(
          expectsRemoteVideo: true,
          rendererHasRemoteVideo: false,
          rendererBoundAtMs: null,
        ),
        isFalse,
      );
    });
    test('взведённая метка через 3 с без кадров даёт сбой → восстановление', () {
      final l = RemoteVideoLifecycle.derive(
        expectsRemoteVideo: true,
        mediaEstablished: true,
        hasRemoteVideoTrack: false,
        rendererHasRemoteVideo: true,
        rendererHasVisibleFrame: false,
        hasInboundRemoteVideo: true,
        nowMs: 10000,
        rendererBoundAtMs: 6000,
      );
      expect(l.failureReason, RemoteVideoFailureReason.rendererNoFrames);
    });
  });
}
