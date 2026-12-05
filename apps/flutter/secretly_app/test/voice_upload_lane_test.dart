// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т2.4 (п. 1): голосовое не ждёт загрузки большого видео
// в том же чате — своя очередь под долей; без доли — одна, как раньше.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/app/client2_flags.dart';
import 'package:secretly_app/storage/app_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppController> controllerWith(int share) async {
    final c = AppController();
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    c.seedRoomRuntimeForTesting(db: db, profileId: 'me', deviceId: 'dev-1');
    c.client2FlagsForTesting = Client2Flags({Client2Feature.voiceLane: share});
    return c;
  }

  test('без доли — одна очередь: голосовое ждёт видео', () async {
    final c = await controllerWith(0);
    expect(c.uploadLaneKeyForTesting('C', voice: true), 'C');
    final video = Completer<void>();
    var voiceDone = false;
    c.enqueueUploadJobForTesting('C', () => video.future);
    c.enqueueUploadJobForTesting(
      c.uploadLaneKeyForTesting('C', voice: true),
      () async => voiceDone = true,
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(voiceDone, isFalse);
    video.complete();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(voiceDone, isTrue);
  });

  test('с долей — голосовое уходит, пока видео грузится; два голосовых по порядку',
      () async {
    final c = await controllerWith(100);
    final lane = c.uploadLaneKeyForTesting('C', voice: true);
    expect(lane, isNot('C'));
    expect(c.uploadLaneKeyForTesting('C', voice: false), 'C');
    final video = Completer<void>();
    final order = <String>[];
    c.enqueueUploadJobForTesting('C', () => video.future);
    final first = Completer<void>();
    c.enqueueUploadJobForTesting(lane, () async {
      await first.future;
      order.add('v1');
    });
    c.enqueueUploadJobForTesting(lane, () async => order.add('v2'));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(order, isEmpty, reason: 'второе голосовое ждёт первое');
    first.complete();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(order, ['v1', 'v2'], reason: 'видео ещё грузится');
    video.complete();
  });
}
