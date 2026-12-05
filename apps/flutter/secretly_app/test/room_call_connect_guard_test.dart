// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/rooms/room_call_media_controller.dart';

/// ТЗ звонков п. 3.2 `group_connect_backoff` (30.11.2026).
void main() {
  tearDown(() => RoomCallConnectGuard.enabled = () => false);

  test('паузы между неудачными входами: 0, 2, 4, 8 с', () {
    expect(RoomCallConnectGuard.backoffMs(0), 0);
    expect(RoomCallConnectGuard.backoffMs(1), 2000);
    expect(RoomCallConnectGuard.backoffMs(2), 4000);
    expect(RoomCallConnectGuard.backoffMs(7), 8000);
  });

  test('флаг выключен — пауз нет (как в 817)', () {
    final g = RoomCallConnectGuard()..onFailure(nowMs: 1000);
    g.checkBackoff(nowMs: 1001); // не бросает
  });

  test('флаг включён — вход в паузе отклоняется, после паузы и успеха — свободно', () {
    RoomCallConnectGuard.enabled = () => true;
    final g = RoomCallConnectGuard();
    g.checkBackoff(nowMs: 0);
    g.onFailure(nowMs: 1000);
    expect(() => g.checkBackoff(nowMs: 2999), throwsStateError);
    g.checkBackoff(nowMs: 3000);
    g.onFailure(nowMs: 3000);
    expect(() => g.checkBackoff(nowMs: 6999), throwsStateError);
    g.checkBackoff(nowMs: 7000);
    g.onSuccess();
    g.onFailure(nowMs: 8000);
    expect(() => g.checkBackoff(nowMs: 9999), throwsStateError,
        reason: 'после успеха счёт пауз начинается заново');
    g.checkBackoff(nowMs: 10000);
  });
}
