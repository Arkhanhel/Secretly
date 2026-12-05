// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/calls/webrtc_call_session.dart';

/// Разбор звонка 819 (30.11.2026): Android, включая камеру в ответ на
/// видео-предложение iPhone, переотправлял СТАРОЕ локальное предложение, а
/// iPhone откатывал своё видео. Здесь — разбор `o=` и защита в исходниках.
void main() {
  test('sdpOrigin читает идентификатор сессии и версию', () {
    const sdp =
        'v=0\r\no=- 1849506094310413911 3 IN IP4 127.0.0.1\r\ns=-\r\n';
    expect(WebRtcCallSession.sdpOrigin(sdp), ('1849506094310413911', 3));
  });

  test('sdpOrigin без строки o= — null', () {
    expect(WebRtcCallSession.sdpOrigin('v=0\r\ns=-\r\n'), isNull);
    expect(WebRtcCallSession.sdpOrigin(''), isNull);
  });

  test('в have-remote-offer старое предложение больше не отправляется', () {
    final src = File('lib/calls/webrtc_call_session.dart').readAsStringSync();
    expect(src.contains('reusing current local offer'), isFalse);
    expect(src.contains('_waitForStableSignaling(pc)'), isTrue);
  });

  test('повтор отвеченного предложения не откатывает своё', () {
    final src = File('lib/calls/call_manager.dart').readAsStringSync();
    expect(src.contains('compareWithAppliedRemote(sdp)'), isTrue);
    expect(src.contains("'stale_remote_offer_ignored'"), isTrue);
  });

  test('iOS: CXSetMutedCallAction подтверждается, восстановление выключено', () {
    final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    expect(swift.contains('perform action: CXSetMutedCallAction'), isTrue);
    expect(
      swift.contains('shouldSaveSecureApplicationState coder: NSCoder'),
      isTrue,
    );
    expect(
      swift.contains('shouldRestoreSecureApplicationState coder: NSCoder'),
      isTrue,
    );
  });
}
