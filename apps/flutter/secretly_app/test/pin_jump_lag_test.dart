// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/app/chat_pins_logic.dart';
import 'package:secretly_app/crypto/dart_crypto_provider.dart';
import 'package:secretly_app/storage/app_db.dart';

/// Лаги перехода к закреплённому и задержка пузыря после него (29.11.2026,
/// замер на Xiaomi: окно ленты 1400 не сжималось, отправка 1,2–1,35 с против
/// 0,12–0,17 с; переход 3,3 с с кадром 0,67 с).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const convo = 'PEER-AAAA-BBBB-C-DDDDDDD';

  Future<AppDb> seeded() async {
    final db = await AppDb.openForTesting();
    for (var i = 0; i < 50; i++) {
      await db.insertEvent(
        eventId: 'row-$i',
        convoId: convo,
        type: 'msg',
        senderDeviceId: 'peer-device',
        ciphertextB64: 'AA==',
        createdAtMs: 1000 + i * 10,
        payloadEventId: 'msg-$i',
      );
    }
    // Чужая переписка не считается.
    await db.insertEvent(
      eventId: 'other',
      convoId: 'OTHER',
      type: 'msg',
      senderDeviceId: 'x',
      ciphertextB64: 'AA==',
      createdAtMs: 99999,
    );
    return db;
  }

  test('база: сколько событий не старше цели', () async {
    final db = await seeded();
    addTearDown(db.close);
    // msg-10 — 1100 мс; не старше: 10..49 → 40 событий.
    expect(await db.countEventsAtOrAfter(convoId: convo, createdAtMs: 1100), 40);
    expect(await db.countEventsAtOrAfter(convoId: convo, createdAtMs: 1), 50);
    expect(await db.countEventsAtOrAfter(convoId: convo, createdAtMs: 999999), 0);
  });

  test('контроллер: окно ленты, нужное для перехода за один шаг', () async {
    final db = await seeded();
    addTearDown(db.close);
    final c = AppController()
      ..seedRoomRuntimeForTesting(
        db: db,
        profileId: 'MEEE-AAAA-BBBB-C-DDDDDDD',
        deviceId: 'my-device',
        crypto: DartCryptoProvider(
          Uint8List.fromList(List<int>.generate(32, (i) => i)),
        ),
      );
    // По логическому id и по id строки — одно и то же.
    expect(await c.chatEventWindowNeeded(convoId: convo, eventId: 'msg-10'), 40);
    expect(await c.chatEventWindowNeeded(convoId: convo, eventId: 'row-10'), 40);
    // Самое новое — окно в одну строку; нет такого — null.
    expect(await c.chatEventWindowNeeded(convoId: convo, eventId: 'msg-49'), 1);
    expect(await c.chatEventWindowNeeded(convoId: convo, eventId: 'nope'), isNull);
    // Сообщение из другой переписки — не наше.
    expect(await c.chatEventWindowNeeded(convoId: convo, eventId: 'other'), isNull);
  });

  test('переход: не дальше заданного шага за кадр (кадр 0,55 с)', () {
    // Цель далеко: без предела — один прыжок на тысячи пикселей.
    final free = nextPinJumpOffset(
      pixels: 0,
      viewport: 800,
      maxExtent: 100000,
      targetIndex: 600,
      minBuilt: 0,
      maxBuilt: 10,
      averageRowExtent: 80,
    );
    expect(free, greaterThan(20000));
    final capped = nextPinJumpOffset(
      pixels: 0,
      viewport: 800,
      maxExtent: 100000,
      targetIndex: 600,
      minBuilt: 0,
      maxBuilt: 10,
      averageRowExtent: 80,
      maxStep: 2000,
    );
    expect(capped, 2000);
    // Ни одной построенной строки — тоже с пределом.
    expect(
      nextPinJumpOffset(
        pixels: 500,
        viewport: 800,
        maxExtent: 100000,
        targetIndex: 600,
        minBuilt: -1,
        maxBuilt: -1,
        maxStep: 2000,
      ),
      2500,
    );
  });

  test('мгновенный пузырь: своя переписка — строка под id, заведённым экраном',
      () async {
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    const me = 'MEEE-AAAA-BBBB-C-DDDDDDD';
    final c = AppController()
      ..seedRoomRuntimeForTesting(
        db: db,
        profileId: me,
        deviceId: 'my-device',
        crypto: DartCryptoProvider(
          Uint8List.fromList(List<int>.generate(32, (i) => i)),
        ),
      );
    final id = c.newPayloadEventId();
    expect(id, isNot(c.newPayloadEventId()));
    await c.sendMessage(peerProfileId: me, text: 'привет', payloadEventId: id);
    expect(await db.eventExistsForPayload(convoId: me, payloadEventId: id), isTrue);
  });

  test('мгновенный пузырь: проводка', () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(src.contains('_withInstantSends(_memoVisibleTimeline!)'), isTrue);
    // Только обычный текст: без правки, пересылки, отложенной, карточки, ответа.
    final gate = src.substring(
      src.indexOf('final instantId ='),
      src.indexOf('? _addInstantSend(text)'),
    );
    for (final cond in const [
      'editingTarget == null',
      '!hasForward',
      'scheduledAtMs == null',
      'linkPreview == null',
      'replyTarget == null',
    ]) {
      expect(gate.contains(cond), isTrue, reason: cond);
    }
    expect('payloadEventId: instantId,'.allMatches(src).length, 2,
        reason: 'и личный чат, и комната');
    expect(src.contains('_dropInstantSend(instantId);'), isTrue,
        reason: 'не ушло — пузырь убирается, текст возвращается в поле');
    expect(src.contains('maxStepViewports: 2.5,'), isTrue);
  });

  test('лента как у Telegram: окно вокруг давнего сообщения', () async {
    final db = await seeded();
    addTearDown(db.close);
    final c = AppController()
      ..seedRoomRuntimeForTesting(
        db: db,
        profileId: 'MEEE-AAAA-BBBB-C-DDDDDDD',
        deviceId: 'my-device',
        crypto: DartCryptoProvider(
          Uint8List.fromList(List<int>.generate(32, (i) => i)),
        ),
      );
    // msg-10 — 1100 мс; 25-е новее — msg-35 (1350 мс).
    expect(await c.chatEventCreatedAtMs(convoId: convo, eventId: 'msg-10'), 1100);
    expect(
      await c.chatNewerBoundMs(convoId: convo, afterMs: 1100, newer: 25),
      1350,
    );
    expect(
      await c.chatNewerBoundMs(convoId: convo, afterMs: 1100, newer: 40),
      isNull,
      reason: 'новее только 39',
    );
    expect(await c.chatEventsNewerCount(convoId: convo, afterMs: 1100), 39);
    // Окно «не новее 1350»: msg-35 и старше, самое новое — первым.
    final window = await c.loadEvents(
      convo,
      applyRetention: false,
      limit: 30,
      atOrBeforeMs: 1350,
    );
    expect(window.first.payloadEventId, 'msg-35');
    expect(window.length, 30);
    expect(window.map((e) => e.payloadEventId), contains('msg-10'));
    // Без границы — как раньше, от самого нового.
    final live = await c.loadEvents(convo, applyRetention: false, limit: 5);
    expect(live.first.payloadEventId, 'msg-49');
  });

  test('лента как у Telegram: проводка', () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(src.contains('key: ValueKey<int>(_listEpoch),'), isTrue,
        reason: 'новое окно — список с нуля');
    expect(src.contains('atOrBeforeMs: requestedAnchor,'), isTrue);
    final latest = src.substring(
      src.indexOf('Future<void> _scrollToLatest() async {'),
      src.indexOf('if (kTelegramScrollToLatest) {'),
    );
    expect(latest.contains('_goLive();'), isTrue);
    expect(src.contains('if (_anchorUpperMs != null || _splitMs != null) _goLive();'), isTrue,
        reason: 'отправка из окна — сразу к последним');
    expect(src.contains("FrameStats.mark('jump.anchored"), isTrue);
    expect(src.contains('unawaited(_extendAnchoredWindowNewer());'), isTrue);
    final near = src.substring(
      src.indexOf('bool _isNearLatestMessages() {'),
      src.indexOf('void _handleScrollChanged() {'),
    );
    expect(near.contains('if (_anchorUpperMs != null) return false;'), isTrue);
  });

  test('проводка в чате', () {
    final src = File('lib/ui/chat_screen.dart').readAsStringSync();
    // 1. Возврат к последним и отправка сжимают окно.
    expect(src.contains('if (!show) _scheduleShrinkTimelineWindow();'), isTrue);
    expect(src.contains('_scheduleShrinkTimelineWindow(now: true);'), isTrue);
    final shrink = src.substring(
      src.indexOf('void _shrinkTimelineWindow()'),
      src.indexOf('void _maybeGrowTimelineWindow()'),
    );
    expect(shrink.contains('if (!mounted || _jumpInProgress) return;'), isTrue);
    expect(shrink.contains('if (_topicGrowFor != null) return;'), isTrue,
        reason: 'окно, выросшее ради темы комнаты, не трогаем');
    expect(shrink.contains('_timelineLoadLimit = _timelineLoadLimitStep;'), isTrue);
    // 2. Переход: окно растит сам переход, одним шагом.
    final grow = src.substring(
      src.indexOf('void _maybeGrowTimelineWindow()'),
      src.indexOf('/// Memoized `loadMessageReactions` future.'),
    );
    expect(grow.contains('if (_jumpInProgress) return;'), isTrue);
    expect(src.contains('widget.controller.chatEventWindowNeeded('), isTrue);
    // 3. Одна пересборка за раз; неудачи не повторяются на каждом кадре.
    expect(src.contains('_timelineEntriesRebuildAfter = true;'), isTrue);
    expect(src.contains('_unresolvedTimelineRetry[event.eventId] = ('), isTrue);
    expect(src.contains('_olderReplyMissRetryAtMs[id] = replyNowMs + 60000;'), isTrue);
  });
}
